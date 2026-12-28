import '../../transactions/domain/entities/category_entity.dart';
import '../../transactions/domain/entities/transaction_entity.dart';

enum WeeklyStampKind {
  frugalQueen(
    label: 'Predikat Ratu Hemat!',
    subtitle: 'Pengeluaranmu terkendali banget minggu ini. Kucing Mihuu bangga!',
  ),
  tinyLeakWarning(
    label: 'Awas Bocor Halus!',
    subtitle: 'Banyak jajan kecil atau belanja naik tajam. Yuk rem sedikit minggu depan!',
  ),
  stableWeek(
    label: 'Minggu Ini Stabil!',
    subtitle: 'Ritme belanja minggu ini cukup rapi. Pertahankan terus ya!',
  );

  const WeeklyStampKind({
    required this.label,
    required this.subtitle,
  });

  final String label;
  final String subtitle;
}

class WeeklyReportData {
  const WeeklyReportData({
    required this.startDate,
    required this.endDate,
    required this.totalExpense,
    required this.totalIncome,
    required this.previousWeekExpense,
    required this.transactionCount,
    required this.smallExpenseCount,
    required this.dailyAverageExpense,
    required this.topCategoryName,
    required this.stamp,
    this.dailyExpenses = const [0, 0, 0, 0, 0, 0, 0],
    this.peakExpenseDayIndex = -1,
  });

  final DateTime startDate;
  final DateTime endDate;
  final int totalExpense;
  final int totalIncome;
  final int previousWeekExpense;
  final int transactionCount;
  final int smallExpenseCount;
  final int dailyAverageExpense;
  final String topCategoryName;
  final WeeklyStampKind stamp;
  final List<int> dailyExpenses;
  final int peakExpenseDayIndex;

  int get net => totalIncome - totalExpense;
}

class WeeklyReportCalculator {
  const WeeklyReportCalculator._();

  /// Returns true when it is Sunday evening (>= 18:00 local time).
  static bool isSundayEvening(DateTime now) {
    return now.weekday == DateTime.sunday && now.hour >= 18;
  }

  /// Returns true during the weekly report banner window, aligned to the
  /// user's configured start of week (evening of week-end through next afternoon).
  static bool shouldShowBanner(
    DateTime now, {
    required bool weekStartsOnMonday,
  }) {
    final endWeekday =
        weekStartsOnMonday ? DateTime.sunday : DateTime.saturday;
    final startWeekday =
        weekStartsOnMonday ? DateTime.monday : DateTime.sunday;
    return (now.weekday == endWeekday && now.hour >= 18) ||
        (now.weekday == startWeekday && now.hour < 15);
  }

  /// Returns a stable `YYYY-MM-DD` key identifying the active weekly report
  /// window, or `null` when outside the window. Evening of the week-end day
  /// and morning/afternoon of the next day intentionally share the same key.
  static String? reportWindowKey(
    DateTime now, {
    required bool weekStartsOnMonday,
  }) {
    if (!shouldShowBanner(now, weekStartsOnMonday: weekStartsOnMonday)) {
      return null;
    }
    final startWeekday =
        weekStartsOnMonday ? DateTime.monday : DateTime.sunday;
    final today = DateTime(now.year, now.month, now.day);
    final reportEndDay = (now.weekday == startWeekday && now.hour < 15)
        ? today.subtract(const Duration(days: 1))
        : today;
    final mm = reportEndDay.month.toString().padLeft(2, '0');
    final dd = reportEndDay.day.toString().padLeft(2, '0');
    return '${reportEndDay.year}-$mm-$dd';
  }

  /// Parses a `YYYY-MM-DD` report window key back into a local [DateTime].
  /// Returns `null` if the string is malformed.
  static DateTime? parseReportWindowKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }

  /// Returns the `(startDate, endDate)` 7-day range represented by a report
  /// window key (`YYYY-MM-DD` end day).
  static ({DateTime startDate, DateTime endDate}) weekRangeForEndDate(
    DateTime endDate,
  ) {
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    return (
      startDate: end.subtract(const Duration(days: 6)),
      endDate: end,
    );
  }

  static WeeklyReportData compute({
    required List<TransactionEntity> allTransactions,
    required DateTime now,
    bool? weekStartsOnMonday,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final DateTime startDay;
    final DateTime endDay;
    if (weekStartsOnMonday == null) {
      endDay = today;
      startDay = endDay.subtract(const Duration(days: 6));
    } else {
      final daysFromStart = weekStartsOnMonday
          ? today.weekday - DateTime.monday
          : today.weekday % 7;
      startDay = today.subtract(Duration(days: daysFromStart));
      endDay = startDay.add(const Duration(days: 6));
    }
    final prevStartDay = startDay.subtract(const Duration(days: 7));
    final endExclusive = endDay.add(const Duration(days: 1));

    var totalExpense = 0;
    var totalIncome = 0;
    var prevExpense = 0;
    var txCount = 0;
    var smallExpenseCount = 0;
    final categoryTotals = <String, int>{};
    final dailyExpenses = List<int>.filled(7, 0);

    for (final tx in allTransactions) {
      final localDate = DateTime(
        tx.occurredAt.year,
        tx.occurredAt.month,
        tx.occurredAt.day,
      );
      final inCurrentWeek = !localDate.isBefore(startDay) &&
          localDate.isBefore(endExclusive);
      final inPreviousWeek = !localDate.isBefore(prevStartDay) &&
          localDate.isBefore(startDay);

      if (!tx.nature.countsAsSpending && !tx.nature.countsAsIncome) continue;
      if (inCurrentWeek) {
        txCount++;
        if (tx.type == TransactionKind.income) {
          totalIncome += tx.amount;
        } else {
          totalExpense += tx.amount;
          final dayIndex = localDate.difference(startDay).inDays;
          if (dayIndex >= 0 && dayIndex < 7) {
            dailyExpenses[dayIndex] += tx.amount;
          }
          if (tx.amount <= 50000) {
            smallExpenseCount++;
          }
          if (tx.splits.isNotEmpty) {
            for (final split in tx.splits) {
              final name = split.categoryName ?? 'Lainnya';
              categoryTotals[name] = (categoryTotals[name] ?? 0) + split.amount;
            }
          } else {
            final name = tx.categoryName ?? 'Lainnya';
            categoryTotals[name] = (categoryTotals[name] ?? 0) + tx.amount;
          }
        }
      } else if (inPreviousWeek && tx.type == TransactionKind.expense) {
        prevExpense += tx.amount;
      }
    }

    var topCategory = '-';
    var topAmount = -1;
    for (final entry in categoryTotals.entries) {
      if (entry.value > topAmount) {
        topAmount = entry.value;
        topCategory = entry.key;
      }
    }

    var peakDayIndex = -1;
    var peakDayAmount = 0;
    for (var i = 0; i < dailyExpenses.length; i++) {
      if (dailyExpenses[i] > peakDayAmount) {
        peakDayAmount = dailyExpenses[i];
        peakDayIndex = i;
      }
    }

    final dailyAvg = totalExpense ~/ 7;
    final stamp = _pickStamp(
      totalExpense: totalExpense,
      totalIncome: totalIncome,
      prevExpense: prevExpense,
      smallExpenseCount: smallExpenseCount,
    );

    return WeeklyReportData(
      startDate: startDay,
      endDate: endDay,
      totalExpense: totalExpense,
      totalIncome: totalIncome,
      previousWeekExpense: prevExpense,
      transactionCount: txCount,
      smallExpenseCount: smallExpenseCount,
      dailyAverageExpense: dailyAvg,
      topCategoryName: topCategory,
      stamp: stamp,
      dailyExpenses: dailyExpenses,
      peakExpenseDayIndex: peakDayIndex,
    );
  }

  static WeeklyStampKind _pickStamp({
    required int totalExpense,
    required int totalIncome,
    required int prevExpense,
    required int smallExpenseCount,
  }) {
    final jumpedHigh = prevExpense > 0 && totalExpense * 100 >= prevExpense * 120;
    if (jumpedHigh || smallExpenseCount >= 10) {
      return WeeklyStampKind.tinyLeakWarning;
    }

    final droppedLow = prevExpense > 0 && totalExpense * 100 <= prevExpense * 80;
    final netPositive = totalIncome > totalExpense && totalExpense > 0;
    if (droppedLow || netPositive || totalExpense == 0) {
      return WeeklyStampKind.frugalQueen;
    }

    return WeeklyStampKind.stableWeek;
  }
}
