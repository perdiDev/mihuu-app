import '../../../recurring/domain/entities/recurring_entity.dart';
import '../../../subscriptions/domain/entities/subscription_entity.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../entities/analytics_period.dart';
import 'smart_cashflow_forecaster.dart';

/// Whole-IDR end-of-period spending projection for an ongoing calendar period.
class SpendProjection {
  const SpendProjection({
    required this.elapsedDays,
    required this.totalDays,
    required this.remainingDays,
    required this.currentExpense,
    required this.currentIncome,
    required this.dailyAverageExpense,
    required this.projectedExpense,
    this.budgetLimit,
    this.projectedBudgetDelta,
    this.upcomingBillsAmount = 0,
    this.upcomingIncomeAmount = 0,
    this.billCount = 0,
    this.usedSmartForecast = false,
  });

  final int elapsedDays;
  final int totalDays;
  final int remainingDays;
  final int currentExpense;
  final int currentIncome;
  final int dailyAverageExpense;
  final int projectedExpense;
  final int? budgetLimit;
  final int? projectedBudgetDelta;
  final int upcomingBillsAmount;
  final int upcomingIncomeAmount;
  final int billCount;
  final bool usedSmartForecast;

  bool get hasBudgetLimit => budgetLimit != null && budgetLimit! > 0;

  bool get isOverBudgetProjected =>
      projectedBudgetDelta != null && projectedBudgetDelta! > 0;

  int get progressPercent {
    if (totalDays <= 0) return 0;
    return ((elapsedDays * 100) / totalDays).round().clamp(0, 100);
  }
}

/// Computes an end-of-period spending projection for ongoing calendar periods,
/// combining weekday/weekend spending pace with upcoming recurring bills and
/// active subscriptions when provided.
class ComputeSpendProjectionUseCase {
  const ComputeSpendProjectionUseCase();

  SpendProjection? call({
    required AnalyticsPeriod period,
    required List<TransactionEntity> transactions,
    required DateTime now,
    int? budgetLimit,
    List<RecurringTransactionEntity> recurring = const [],
    List<SubscriptionEntity> subscriptions = const [],
    int? filterCardId,
  }) {
    final isBoundedCalendar = switch (period.preset) {
      AnalyticsPeriodPreset.month ||
      AnalyticsPeriodPreset.week ||
      AnalyticsPeriodPreset.quarter ||
      AnalyticsPeriodPreset.year =>
        true,
      AnalyticsPeriodPreset.last7Days ||
      AnalyticsPeriodPreset.last30Days ||
      AnalyticsPeriodPreset.allTime ||
      AnalyticsPeriodPreset.custom =>
        false,
    };
    if (!isBoundedCalendar || !period.isCurrentPeriod(now)) {
      return null;
    }

    final start = period.startDate(now);
    final endInclusive = period.endDateInclusive(now);
    final today = DateTime(now.year, now.month, now.day);

    final totalDays = endInclusive.difference(start).inDays + 1;
    final elapsedDays = (today.difference(start).inDays + 1).clamp(1, totalDays);
    final remainingDays = totalDays - elapsedDays;
    if (remainingDays <= 0 || totalDays <= 0) {
      return null;
    }

    var currentExpense = 0;
    var currentIncome = 0;
    for (final tx in transactions) {
      if (!tx.nature.countsAsSpending && !tx.nature.countsAsIncome) continue;
      if (tx.type == TransactionKind.expense) {
        currentExpense += tx.amount;
      } else {
        currentIncome += tx.amount;
      }
    }

    if (currentExpense <= 0 && recurring.isEmpty && subscriptions.isEmpty) {
      return null;
    }

    final dailyAverageExpense =
        currentExpense <= 0 ? 0 : (currentExpense / elapsedDays).round();

    final smart = SmartCashflowForecaster.forecastRemainingPeriod(
      periodStart: start,
      today: today,
      endInclusive: endInclusive,
      transactions: transactions,
      recurring: recurring,
      subscriptions: subscriptions,
      filterCardId: filterCardId,
    );

    final hasSmartInputs = smart.usedSmartForecast;
    final projectedExpense = hasSmartInputs
        ? currentExpense + smart.totalRemainingExpense
        : ((currentExpense * totalDays) / elapsedDays).round();

    if (projectedExpense <= 0) {
      return null;
    }

    final effectiveBudgetLimit =
        (budgetLimit != null && budgetLimit > 0) ? budgetLimit : null;
    final projectedBudgetDelta = effectiveBudgetLimit == null
        ? null
        : projectedExpense - effectiveBudgetLimit;

    return SpendProjection(
      elapsedDays: elapsedDays,
      totalDays: totalDays,
      remainingDays: remainingDays,
      currentExpense: currentExpense,
      currentIncome: currentIncome,
      dailyAverageExpense: dailyAverageExpense,
      projectedExpense: projectedExpense,
      budgetLimit: effectiveBudgetLimit,
      projectedBudgetDelta: projectedBudgetDelta,
      upcomingBillsAmount: smart.upcomingBillsAmount,
      upcomingIncomeAmount: smart.upcomingIncomeAmount,
      billCount: smart.billCount,
      usedSmartForecast: hasSmartInputs,
    );
  }
}
