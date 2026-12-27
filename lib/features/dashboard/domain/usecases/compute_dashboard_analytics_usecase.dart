import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../entities/dashboard_analytics.dart';

/// Computes integer-safe monthly cashflow and category spending analytics.
class ComputeDashboardAnalyticsUseCase {
  const ComputeDashboardAnalyticsUseCase();

  static int computeSharePercent({required int amount, required int total}) {
    if (total <= 0 || amount <= 0) return 0;
    return (amount * 100 + total ~/ 2) ~/ total;
  }

  DashboardAnalytics call(List<TransactionEntity> transactions) {
    var totalIncome = 0;
    var totalExpense = 0;
    var incomeCount = 0;
    var expenseCount = 0;

    final categoryTotals = <int, int>{};
    final categoryCounts = <int, int>{};
    final categoryMeta = <int, (String, String?, int?)>{};

    final incomeCategoryTotals = <int, int>{};
    final incomeCategoryCounts = <int, int>{};
    final incomeCategoryMeta = <int, (String, String?, int?)>{};

    for (final tx in transactions) {
      if (!tx.nature.countsAsSpending && !tx.nature.countsAsIncome) continue;
      if (tx.type == TransactionKind.income) {
        totalIncome += tx.amount;
        incomeCount++;
        incomeCategoryMeta.putIfAbsent(
          tx.categoryId,
          () => (
            tx.categoryName ?? 'Lainnya',
            tx.categoryIconKey,
            tx.categoryColorHex,
          ),
        );
        incomeCategoryTotals[tx.categoryId] =
            (incomeCategoryTotals[tx.categoryId] ?? 0) + tx.amount;
        incomeCategoryCounts[tx.categoryId] =
            (incomeCategoryCounts[tx.categoryId] ?? 0) + 1;
      } else {
        totalExpense += tx.amount;
        expenseCount++;
        if (tx.splits.isNotEmpty) {
          for (final split in tx.splits) {
            categoryMeta.putIfAbsent(
              split.categoryId,
              () => (
                split.categoryName ?? 'Lainnya',
                split.categoryIconKey,
                split.categoryColorHex,
              ),
            );
            categoryTotals[split.categoryId] =
                (categoryTotals[split.categoryId] ?? 0) + split.amount;
            categoryCounts[split.categoryId] =
                (categoryCounts[split.categoryId] ?? 0) + 1;
          }
        } else {
          categoryMeta.putIfAbsent(
            tx.categoryId,
            () => (
              tx.categoryName ?? 'Lainnya',
              tx.categoryIconKey,
              tx.categoryColorHex,
            ),
          );
          categoryTotals[tx.categoryId] =
              (categoryTotals[tx.categoryId] ?? 0) + tx.amount;
          categoryCounts[tx.categoryId] =
              (categoryCounts[tx.categoryId] ?? 0) + 1;
        }
      }
    }

    final breakdown = <CategoryExpenseBreakdown>[
      for (final entry in categoryTotals.entries)
        CategoryExpenseBreakdown(
          categoryId: entry.key,
          categoryName: categoryMeta[entry.key]!.$1,
          categoryIconKey: categoryMeta[entry.key]!.$2,
          categoryColorHex: categoryMeta[entry.key]!.$3,
          totalAmount: entry.value,
          transactionCount: categoryCounts[entry.key]!,
          sharePercent: computeSharePercent(
            amount: entry.value,
            total: totalExpense,
          ),
        ),
    ]..sort((a, b) {
        final amountCompare = b.totalAmount.compareTo(a.totalAmount);
        if (amountCompare != 0) return amountCompare;
        return a.categoryName.compareTo(b.categoryName);
      });

    final incomeBreakdown = <CategoryExpenseBreakdown>[
      for (final entry in incomeCategoryTotals.entries)
        CategoryExpenseBreakdown(
          categoryId: entry.key,
          categoryName: incomeCategoryMeta[entry.key]!.$1,
          categoryIconKey: incomeCategoryMeta[entry.key]!.$2,
          categoryColorHex: incomeCategoryMeta[entry.key]!.$3,
          totalAmount: entry.value,
          transactionCount: incomeCategoryCounts[entry.key]!,
          sharePercent: computeSharePercent(
            amount: entry.value,
            total: totalIncome,
          ),
        ),
    ]..sort((a, b) {
        final amountCompare = b.totalAmount.compareTo(a.totalAmount);
        if (amountCompare != 0) return amountCompare;
        return a.categoryName.compareTo(b.categoryName);
      });

    return DashboardAnalytics(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      netBalance: totalIncome - totalExpense,
      incomeCount: incomeCount,
      expenseCount: expenseCount,
      expenseBreakdown: breakdown,
      incomeBreakdown: incomeBreakdown,
    );
  }
}
