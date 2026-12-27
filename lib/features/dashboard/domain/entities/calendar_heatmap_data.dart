import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

enum DaySpendLevel { future, noSpend, normal, high }

class CalendarHeatmapDay {
  const CalendarHeatmapDay({
    required this.day,
    required this.expense,
    required this.income,
    required this.level,
  });

  final int day;
  final int expense;
  final int income;
  final DaySpendLevel level;
}

class CalendarHeatmapMonth {
  const CalendarHeatmapMonth({
    required this.year,
    required this.month,
    required this.firstWeekdayOffset,
    required this.days,
    required this.noSpendDayCount,
    required this.highThreshold,
  });

  final int year;
  final int month;

  /// 0 for the first column of the week (Monday or Sunday based on config).
  final int firstWeekdayOffset;
  final List<CalendarHeatmapDay> days;
  final int noSpendDayCount;
  final int highThreshold;
}

CalendarHeatmapMonth buildCalendarHeatmap({
  required int year,
  required int month,
  required List<TransactionEntity> transactions,
  DateTime? today,
  bool weekStartsOnMonday = true,
}) {
  final refToday = today ?? DateTime.now();
  final todayDate = DateTime(refToday.year, refToday.month, refToday.day);
  final daysInMonth = DateTime(year, month + 1, 0).day;
  final rawWeekday = DateTime(year, month, 1).weekday; // 1 = Mon .. 7 = Sun
  final firstWeekdayOffset =
      weekStartsOnMonday ? rawWeekday - 1 : rawWeekday % 7;

  final dailyExpense = <int, int>{};
  final dailyIncome = <int, int>{};

  for (final tx in transactions) {
    if (!tx.nature.countsAsSpending && !tx.nature.countsAsIncome) continue;
    if (tx.occurredAt.year != year || tx.occurredAt.month != month) continue;
    final day = tx.occurredAt.day;
    if (tx.type == TransactionKind.expense) {
      dailyExpense[day] = (dailyExpense[day] ?? 0) + tx.amount;
    } else {
      dailyIncome[day] = (dailyIncome[day] ?? 0) + tx.amount;
    }
  }

  // Integer-safe average daily expense across active spend days to classify "high".
  final activeExpenses = dailyExpense.values.where((v) => v > 0).toList();
  final totalActive = activeExpenses.fold<int>(0, (sum, v) => sum + v);
  final avgActive =
      activeExpenses.isEmpty ? 0 : totalActive ~/ activeExpenses.length;
  final highThreshold = avgActive > 100000 ? avgActive : 100000;

  final days = <CalendarHeatmapDay>[];
  var noSpendCount = 0;

  for (var d = 1; d <= daysInMonth; d++) {
    final date = DateTime(year, month, d);
    final expense = dailyExpense[d] ?? 0;
    final income = dailyIncome[d] ?? 0;
    final DaySpendLevel level;

    if (date.isAfter(todayDate)) {
      level = DaySpendLevel.future;
    } else if (expense == 0) {
      level = DaySpendLevel.noSpend;
      noSpendCount++;
    } else if (expense >= highThreshold) {
      level = DaySpendLevel.high;
    } else {
      level = DaySpendLevel.normal;
    }

    days.add(
      CalendarHeatmapDay(
        day: d,
        expense: expense,
        income: income,
        level: level,
      ),
    );
  }

  return CalendarHeatmapMonth(
    year: year,
    month: month,
    firstWeekdayOffset: firstWeekdayOffset,
    days: days,
    noSpendDayCount: noSpendCount,
    highThreshold: highThreshold,
  );
}
