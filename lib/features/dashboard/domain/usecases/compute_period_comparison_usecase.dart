import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

/// Integer-safe delta between the active period and the immediately preceding period.
class PeriodComparisonResult {
  const PeriodComparisonResult({
    required this.currentIncome,
    required this.previousIncome,
    required this.currentExpense,
    required this.previousExpense,
  });

  final int currentIncome;
  final int previousIncome;
  final int currentExpense;
  final int previousExpense;

  int get currentNet => currentIncome - currentExpense;
  int get previousNet => previousIncome - previousExpense;

  int get incomeDelta => currentIncome - previousIncome;
  int get expenseDelta => currentExpense - previousExpense;
  int get netDelta => currentNet - previousNet;

  /// Integer percent change rounded to the nearest whole percent, or null when
  /// [previous] is 0 (avoiding division by zero / misleading infinity).
  static int? percentChange({required int current, required int previous}) {
    if (previous == 0) return null;
    final diff = current - previous;
    final absBase = previous.abs();
    if (diff >= 0) {
      return (diff * 100 + absBase ~/ 2) ~/ absBase;
    }
    return -((-diff * 100 + absBase ~/ 2) ~/ absBase);
  }

  int? get incomePercentChange =>
      percentChange(current: currentIncome, previous: previousIncome);

  int? get expensePercentChange =>
      percentChange(current: currentExpense, previous: previousExpense);

  int? get netPercentChange =>
      percentChange(current: currentNet, previous: previousNet);

  bool get hasPreviousData => previousIncome > 0 || previousExpense > 0;
}

/// Computes period-over-period income, expense, and net balance deltas using whole IDR integers.
class ComputePeriodComparisonUseCase {
  const ComputePeriodComparisonUseCase();

  PeriodComparisonResult call({
    required List<TransactionEntity> currentTransactions,
    required List<TransactionEntity> previousTransactions,
  }) {
    var currentIncome = 0;
    var currentExpense = 0;
    for (final tx in currentTransactions) {
      if (!tx.nature.countsAsSpending && !tx.nature.countsAsIncome) continue;
      if (tx.type == TransactionKind.income) {
        currentIncome += tx.amount;
      } else {
        currentExpense += tx.amount;
      }
    }

    var previousIncome = 0;
    var previousExpense = 0;
    for (final tx in previousTransactions) {
      if (!tx.nature.countsAsSpending && !tx.nature.countsAsIncome) continue;
      if (tx.type == TransactionKind.income) {
        previousIncome += tx.amount;
      } else {
        previousExpense += tx.amount;
      }
    }

    return PeriodComparisonResult(
      currentIncome: currentIncome,
      previousIncome: previousIncome,
      currentExpense: currentExpense,
      previousExpense: previousExpense,
    );
  }
}
