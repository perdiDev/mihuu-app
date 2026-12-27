import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

class CategoryMonthDelta {
  const CategoryMonthDelta({
    required this.categoryId,
    required this.categoryName,
    required this.baseAmount,
    required this.compareAmount,
  });

  final int categoryId;
  final String categoryName;
  final int baseAmount;
  final int compareAmount;

  /// Positive means spending increased in [compareAmount] vs [baseAmount].
  int get diff => compareAmount - baseAmount;

  /// Integer percentage change relative to [baseAmount], or null when base is 0.
  int? get percentChange {
    if (baseAmount == 0) return null;
    final scaled = diff * 100;
    return scaled >= 0
        ? (scaled + (baseAmount ~/ 2)) ~/ baseAmount
        : (scaled - (baseAmount ~/ 2)) ~/ baseAmount;
  }
}

class MonthComparisonResult {
  const MonthComparisonResult({
    required this.baseIncome,
    required this.baseExpense,
    required this.compareIncome,
    required this.compareExpense,
    required this.categoryDeltas,
  });

  final int baseIncome;
  final int baseExpense;
  final int compareIncome;
  final int compareExpense;
  final List<CategoryMonthDelta> categoryDeltas;

  int get expenseDiff => compareExpense - baseExpense;
  int get incomeDiff => compareIncome - baseIncome;
}

class ComputeMonthComparison {
  const ComputeMonthComparison._();

  static MonthComparisonResult compare({
    required List<TransactionEntity> baseTransactions,
    required List<TransactionEntity> compareTransactions,
  }) {
    var baseIncome = 0;
    var baseExpense = 0;
    var compareIncome = 0;
    var compareExpense = 0;

    final baseByCat = <int, int>{};
    final compareByCat = <int, int>{};
    final catNames = <int, String>{};

    for (final tx in baseTransactions) {
      if (!tx.nature.countsAsSpending && !tx.nature.countsAsIncome) continue;
      if (tx.type == TransactionKind.income) {
        baseIncome += tx.amount;
      } else {
        baseExpense += tx.amount;
        baseByCat[tx.categoryId] = (baseByCat[tx.categoryId] ?? 0) + tx.amount;
        catNames.putIfAbsent(
          tx.categoryId,
          () => tx.categoryName ?? 'Lainnya',
        );
      }
    }

    for (final tx in compareTransactions) {
      if (!tx.nature.countsAsSpending && !tx.nature.countsAsIncome) continue;
      if (tx.type == TransactionKind.income) {
        compareIncome += tx.amount;
      } else {
        compareExpense += tx.amount;
        compareByCat[tx.categoryId] =
            (compareByCat[tx.categoryId] ?? 0) + tx.amount;
        catNames.putIfAbsent(
          tx.categoryId,
          () => tx.categoryName ?? 'Lainnya',
        );
      }
    }

    final deltas = <CategoryMonthDelta>[
      for (final entry in catNames.entries)
        CategoryMonthDelta(
          categoryId: entry.key,
          categoryName: entry.value,
          baseAmount: baseByCat[entry.key] ?? 0,
          compareAmount: compareByCat[entry.key] ?? 0,
        ),
    ]..sort((a, b) => b.diff.abs().compareTo(a.diff.abs()));

    return MonthComparisonResult(
      baseIncome: baseIncome,
      baseExpense: baseExpense,
      compareIncome: compareIncome,
      compareExpense: compareExpense,
      categoryDeltas: deltas,
    );
  }
}
