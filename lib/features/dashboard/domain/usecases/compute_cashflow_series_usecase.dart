import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

/// Integer-safe monthly cashflow summary point for chart rendering.
class MonthlyCashflowPoint {
  const MonthlyCashflowPoint({
    required this.year,
    required this.month,
    required this.income,
    required this.expense,
  });

  final int year;
  final int month;
  final int income;
  final int expense;

  int get net => income - expense;

  /// Integer-rounded savings rate percentage, or `null` when income is 0.
  int? get savingsRatePercent {
    if (income <= 0) return null;
    final rawNet = income - expense;
    if (rawNet >= 0) {
      return (rawNet * 100 + income ~/ 2) ~/ income;
    }
    return -(((-rawNet) * 100 + income ~/ 2) ~/ income);
  }
}

/// Integer-safe day-of-week spending breakdown point (1 = Mon .. 7 = Sun).
class DayOfWeekSpendingPoint {
  const DayOfWeekSpendingPoint({
    required this.weekday,
    required this.totalExpense,
    required this.transactionCount,
    required this.sharePercent,
  });

  final int weekday;
  final int totalExpense;
  final int transactionCount;
  final int sharePercent;
}

/// Pure-Dart aggregator for multi-month cashflow and day-of-week spending charts.
class ComputeCashflowSeriesUseCase {
  const ComputeCashflowSeriesUseCase();

  static int _sharePercent({required int amount, required int total}) {
    if (total <= 0 || amount <= 0) return 0;
    return (amount * 100 + total ~/ 2) ~/ total;
  }

  /// Builds [monthCount] consecutive monthly cashflow points ending at [anchorMonth].
  List<MonthlyCashflowPoint> computeMonthlyCashflow({
    required List<TransactionEntity> transactions,
    required DateTime anchorMonth,
    int monthCount = 6,
    int? cardId,
  }) {
    if (monthCount <= 0) return const [];

    final months = <DateTime>[
      for (var i = 0; i < monthCount; i++)
        DateTime(anchorMonth.year, anchorMonth.month - (monthCount - 1 - i)),
    ];

    final indexByKey = <int, int>{
      for (var i = 0; i < months.length; i++)
        months[i].year * 100 + months[i].month: i,
    };

    final incomes = List<int>.filled(monthCount, 0);
    final expenses = List<int>.filled(monthCount, 0);

    for (final tx in transactions) {
      if (!tx.nature.countsAsSpending && !tx.nature.countsAsIncome) continue;
      if (cardId != null && tx.cardId != cardId) continue;
      final local = tx.occurredAt.toLocal();
      final idx = indexByKey[local.year * 100 + local.month];
      if (idx == null) continue;
      if (tx.type == TransactionKind.income) {
        incomes[idx] += tx.amount;
      } else {
        expenses[idx] += tx.amount;
      }
    }

    return [
      for (var i = 0; i < monthCount; i++)
        MonthlyCashflowPoint(
          year: months[i].year,
          month: months[i].month,
          income: incomes[i],
          expense: expenses[i],
        ),
    ];
  }

  /// Aggregates expense transactions by local weekday (1 = Monday .. 7 = Sunday).
  List<DayOfWeekSpendingPoint> computeDayOfWeekBreakdown(
    List<TransactionEntity> transactions,
  ) {
    final totals = List<int>.filled(7, 0);
    final counts = List<int>.filled(7, 0);
    var grandTotal = 0;

    for (final tx in transactions) {
      if (!tx.nature.countsAsSpending || tx.type != TransactionKind.expense) {
        continue;
      }
      final weekdayIdx = (tx.occurredAt.toLocal().weekday - 1).clamp(0, 6);
      totals[weekdayIdx] += tx.amount;
      counts[weekdayIdx]++;
      grandTotal += tx.amount;
    }

    return [
      for (var i = 0; i < 7; i++)
        DayOfWeekSpendingPoint(
          weekday: i + 1,
          totalExpense: totals[i],
          transactionCount: counts[i],
          sharePercent: _sharePercent(amount: totals[i], total: grandTotal),
        ),
    ];
  }
}
