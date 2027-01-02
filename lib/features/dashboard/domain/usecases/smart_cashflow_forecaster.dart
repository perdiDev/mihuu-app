import '../../../recurring/domain/entities/recurring_entity.dart';
import '../../../subscriptions/domain/entities/subscription_entity.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

/// A single upcoming scheduled cashflow event (recurring bill, income, or
/// paid subscription) falling inside a forecast window.
class ScheduledCashflowEvent {
  const ScheduledCashflowEvent({
    required this.title,
    required this.date,
    required this.amount,
    required this.isIncome,
    required this.isSubscription,
  });

  final String title;
  final DateTime date;
  final int amount;
  final bool isIncome;
  final bool isSubscription;
}

/// Weekday vs. weekend variable daily spending averages (whole IDR).
class DayTypeSpendProfile {
  const DayTypeSpendProfile({
    required this.weekdayDailyAverage,
    required this.weekendDailyAverage,
    required this.usesWeightedSplit,
  });

  final int weekdayDailyAverage;
  final int weekendDailyAverage;
  final bool usesWeightedSplit;

  int averageForDay(DateTime date) {
    return isWeekend(date) ? weekendDailyAverage : weekdayDailyAverage;
  }

  static bool isWeekend(DateTime date) {
    return date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
  }
}

/// Result of projecting the remaining days of a bounded period.
class SmartPeriodForecast {
  const SmartPeriodForecast({
    required this.variableRemaining,
    required this.upcomingBillsAmount,
    required this.upcomingIncomeAmount,
    required this.billCount,
    required this.usedSmartForecast,
  });

  final int variableRemaining;
  final int upcomingBillsAmount;
  final int upcomingIncomeAmount;
  final int billCount;
  final bool usedSmartForecast;

  int get totalRemainingExpense => variableRemaining + upcomingBillsAmount;
}

/// Result of simulating daily balance forward with scheduled events.
class SmartRunwayForecast {
  const SmartRunwayForecast({
    required this.dailyVariableAverage,
    required this.daysRemaining,
    required this.estimatedEmptyDate,
    required this.upcomingBillsTotal,
    required this.upcomingIncomeTotal,
    required this.billCount,
    required this.usedSmartForecast,
  });

  final int dailyVariableAverage;
  final int daysRemaining;
  final DateTime estimatedEmptyDate;
  final int upcomingBillsTotal;
  final int upcomingIncomeTotal;
  final int billCount;
  final bool usedSmartForecast;
}

/// Pure-Dart offline cashflow forecaster that combines:
/// - Weekday vs. weekend spending pace
/// - Active recurring transactions (income & expense)
/// - Active paid subscriptions (excluding free trials)
///
/// All currency math strictly uses whole-IDR [int].
class SmartCashflowForecaster {
  const SmartCashflowForecaster._();

  static const int _maxSimulationDays = 365;

  /// Expands all active recurring transactions and paid subscriptions occurring
  /// in `[startInclusive, endInclusive]`.
  static List<ScheduledCashflowEvent> expandScheduledEvents({
    required DateTime startInclusive,
    required DateTime endInclusive,
    List<RecurringTransactionEntity> recurring = const [],
    List<SubscriptionEntity> subscriptions = const [],
    int? filterCardId,
  }) {
    final start = DateTime(
      startInclusive.year,
      startInclusive.month,
      startInclusive.day,
    );
    final end = DateTime(
      endInclusive.year,
      endInclusive.month,
      endInclusive.day,
    );
    if (end.isBefore(start)) return const [];

    final events = <ScheduledCashflowEvent>[];

    for (final item in recurring) {
      if (!item.isActive || item.amount <= 0) continue;
      if (filterCardId != null && item.cardId != filterCardId) continue;

      var cursor = DateTime(
        item.nextDueDate.year,
        item.nextDueDate.month,
        item.nextDueDate.day,
      );
      var guard = 0;
      while (cursor.isBefore(start) && guard < 400) {
        cursor = RecurringTransactionEntity.advanceDate(cursor, item.frequency);
        guard++;
      }
      while (!cursor.isAfter(end) && guard < 800) {
        if (!cursor.isBefore(start)) {
          events.add(
            ScheduledCashflowEvent(
              title: item.title,
              date: cursor,
              amount: item.amount,
              isIncome: item.type == TransactionKind.income,
              isSubscription: false,
            ),
          );
        }
        cursor = RecurringTransactionEntity.advanceDate(cursor, item.frequency);
        guard++;
      }
    }

    // Subscriptions are not tied to a specific card entity, so include them
    // only on the global (unfiltered) view.
    if (filterCardId == null) {
      for (final sub in subscriptions) {
        if (!sub.isActive || sub.isFreeTrial || sub.amount <= 0) continue;

        final period = switch (sub.billingCycle) {
          SubscriptionCycle.weekly => RecurringPeriod.weekly,
          SubscriptionCycle.monthly => RecurringPeriod.monthly,
          SubscriptionCycle.yearly => RecurringPeriod.yearly,
        };
        var cursor = DateTime(
          sub.nextBillingDate.year,
          sub.nextBillingDate.month,
          sub.nextBillingDate.day,
        );
        var guard = 0;
        while (cursor.isBefore(start) && guard < 400) {
          cursor = RecurringTransactionEntity.advanceDate(cursor, period);
          guard++;
        }
        while (!cursor.isAfter(end) && guard < 800) {
          if (!cursor.isBefore(start)) {
            events.add(
              ScheduledCashflowEvent(
                title: sub.name,
                date: cursor,
                amount: sub.amount,
                isIncome: false,
                isSubscription: true,
              ),
            );
          }
          cursor = RecurringTransactionEntity.advanceDate(cursor, period);
          guard++;
        }
      }
    }

    events.sort((a, b) => a.date.compareTo(b.date));
    return events;
  }

  /// Estimates weekday and weekend daily variable expense averages from
  /// historical transactions within `[windowStart, windowEnd]`.
  ///
  /// Falls back to a flat daily average when there aren't enough weekday or
  /// weekend days in the window (prevents overfitting on small samples).
  static DayTypeSpendProfile computeDayTypeProfile({
    required List<TransactionEntity> transactions,
    required DateTime windowStart,
    required DateTime windowEnd,
  }) {
    final start = DateTime(
      windowStart.year,
      windowStart.month,
      windowStart.day,
    );
    final end = DateTime(windowEnd.year, windowEnd.month, windowEnd.day);
    if (end.isBefore(start)) {
      return const DayTypeSpendProfile(
        weekdayDailyAverage: 0,
        weekendDailyAverage: 0,
        usesWeightedSplit: false,
      );
    }

    var weekdayDays = 0;
    var weekendDays = 0;
    var cursor = start;
    while (!cursor.isAfter(end)) {
      if (DayTypeSpendProfile.isWeekend(cursor)) {
        weekendDays++;
      } else {
        weekdayDays++;
      }
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }

    var totalExpense = 0;
    var weekdayExpense = 0;
    var weekendExpense = 0;
    final activeWeekdayDays = <DateTime>{};
    final activeWeekendDays = <DateTime>{};
    for (final tx in transactions) {
      if (!tx.nature.countsAsSpending || tx.type != TransactionKind.expense) {
        continue;
      }
      final local = tx.occurredAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      if (day.isBefore(start) || day.isAfter(end)) continue;
      totalExpense += tx.amount;
      if (DayTypeSpendProfile.isWeekend(day)) {
        weekendExpense += tx.amount;
        activeWeekendDays.add(day);
      } else {
        weekdayExpense += tx.amount;
        activeWeekdayDays.add(day);
      }
    }

    final totalDays = weekdayDays + weekendDays;
    final flatAvg =
        totalDays <= 0 ? 0 : (totalExpense + totalDays ~/ 2) ~/ totalDays;

    // Require enough calendar days AND observed spending on both weekdays and
    // weekends before splitting pace so sparse samples don't predict Rp 0 days.
    final canSplit = weekdayDays >= 5 &&
        weekendDays >= 2 &&
        activeWeekdayDays.length >= 2 &&
        activeWeekendDays.isNotEmpty &&
        totalExpense > 0;
    if (!canSplit) {
      return DayTypeSpendProfile(
        weekdayDailyAverage: flatAvg,
        weekendDailyAverage: flatAvg,
        usesWeightedSplit: false,
      );
    }

    final wdAvg = (weekdayExpense + weekdayDays ~/ 2) ~/ weekdayDays;
    final weAvg = (weekendExpense + weekendDays ~/ 2) ~/ weekendDays;

    // Only mark as weighted when there is a meaningful difference (>= 15%).
    final maxAvg = wdAvg > weAvg ? wdAvg : weAvg;
    final minAvg = wdAvg < weAvg ? wdAvg : weAvg;
    final isMeaningfulDiff = maxAvg > 0 && (maxAvg - minAvg) * 100 >= maxAvg * 15;

    return DayTypeSpendProfile(
      weekdayDailyAverage: wdAvg,
      weekendDailyAverage: weAvg,
      usesWeightedSplit: isMeaningfulDiff,
    );
  }

  /// Forecasts remaining variable expense plus upcoming scheduled bills and
  /// recurring income for `(today, endInclusive]`.
  static SmartPeriodForecast forecastRemainingPeriod({
    required DateTime periodStart,
    required DateTime today,
    required DateTime endInclusive,
    required List<TransactionEntity> transactions,
    List<RecurringTransactionEntity> recurring = const [],
    List<SubscriptionEntity> subscriptions = const [],
    int? filterCardId,
  }) {
    final todayDay = DateTime(today.year, today.month, today.day);
    final tomorrow = DateTime(todayDay.year, todayDay.month, todayDay.day + 1);
    final endDay = DateTime(
      endInclusive.year,
      endInclusive.month,
      endInclusive.day,
    );

    if (endDay.isBefore(tomorrow)) {
      return const SmartPeriodForecast(
        variableRemaining: 0,
        upcomingBillsAmount: 0,
        upcomingIncomeAmount: 0,
        billCount: 0,
        usedSmartForecast: false,
      );
    }

    final profile = computeDayTypeProfile(
      transactions: transactions,
      windowStart: periodStart,
      windowEnd: todayDay,
    );

    var variableRemaining = 0;
    var cursor = tomorrow;
    while (!cursor.isAfter(endDay)) {
      variableRemaining += profile.averageForDay(cursor);
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }

    final events = expandScheduledEvents(
      startInclusive: tomorrow,
      endInclusive: endDay,
      recurring: recurring,
      subscriptions: subscriptions,
      filterCardId: filterCardId,
    );

    var upcomingBills = 0;
    var upcomingIncome = 0;
    var billCount = 0;
    for (final event in events) {
      if (event.isIncome) {
        upcomingIncome += event.amount;
      } else {
        upcomingBills += event.amount;
        billCount++;
      }
    }

    return SmartPeriodForecast(
      variableRemaining: variableRemaining,
      upcomingBillsAmount: upcomingBills,
      upcomingIncomeAmount: upcomingIncome,
      billCount: billCount,
      usedSmartForecast:
          profile.usesWeightedSplit || upcomingBills > 0 || upcomingIncome > 0,
    );
  }

  /// Simulates day-by-day balance forward starting from tomorrow up to
  /// 365 days, factoring in weekday/weekend variable spend and scheduled
  /// recurring transactions & paid subscriptions.
  static SmartRunwayForecast simulateRunway({
    required int currentBalance,
    required DateTime today,
    required DateTime windowStart,
    required List<TransactionEntity> recentTransactions,
    List<RecurringTransactionEntity> recurring = const [],
    List<SubscriptionEntity> subscriptions = const [],
  }) {
    final todayDay = DateTime(today.year, today.month, today.day);
    final tomorrow = DateTime(todayDay.year, todayDay.month, todayDay.day + 1);
    final horizonEnd = DateTime(
      todayDay.year,
      todayDay.month,
      todayDay.day + _maxSimulationDays,
    );

    final profile = computeDayTypeProfile(
      transactions: recentTransactions,
      windowStart: windowStart,
      windowEnd: todayDay,
    );

    final events = expandScheduledEvents(
      startInclusive: tomorrow,
      endInclusive: horizonEnd,
      recurring: recurring,
      subscriptions: subscriptions,
    );

    final eventsByDay = <DateTime, List<ScheduledCashflowEvent>>{};
    for (final e in events) {
      eventsByDay.putIfAbsent(e.date, () => []).add(e);
    }

    var balance = currentBalance;
    var billsIn30Days = 0;
    var incomeIn30Days = 0;
    var billCountIn30Days = 0;
    final day30Limit = DateTime(
      todayDay.year,
      todayDay.month,
      todayDay.day + 30,
    );

    for (final e in events) {
      if (e.date.isAfter(day30Limit)) break;
      if (e.isIncome) {
        incomeIn30Days += e.amount;
      } else {
        billsIn30Days += e.amount;
        billCountIn30Days++;
      }
    }

    final avgDailyVariable =
        ((profile.weekdayDailyAverage * 5) + (profile.weekendDailyAverage * 2)) ~/
            7;

    var daysSurvived = 0;
    for (var i = 1; i <= _maxSimulationDays; i++) {
      final day = DateTime(todayDay.year, todayDay.month, todayDay.day + i);
      final dayEvents = eventsByDay[day];
      if (dayEvents != null) {
        for (final e in dayEvents) {
          if (e.isIncome) {
            balance += e.amount;
          } else {
            balance -= e.amount;
          }
        }
      }
      balance -= profile.averageForDay(day);
      if (balance < 0) {
        return SmartRunwayForecast(
          dailyVariableAverage: avgDailyVariable,
          daysRemaining: daysSurvived,
          estimatedEmptyDate: day,
          upcomingBillsTotal: billsIn30Days,
          upcomingIncomeTotal: incomeIn30Days,
          billCount: billCountIn30Days,
          usedSmartForecast:
              profile.usesWeightedSplit || billsIn30Days > 0 || incomeIn30Days > 0,
        );
      }
      daysSurvived = i;
    }

    return SmartRunwayForecast(
      dailyVariableAverage: avgDailyVariable,
      daysRemaining: _maxSimulationDays + 1,
      estimatedEmptyDate: horizonEnd,
      upcomingBillsTotal: billsIn30Days,
      upcomingIncomeTotal: incomeIn30Days,
      billCount: billCountIn30Days,
      usedSmartForecast:
          profile.usesWeightedSplit || billsIn30Days > 0 || incomeIn30Days > 0,
    );
  }
}
