import '../entities/category_entity.dart';
import '../entities/transaction_entity.dart';

/// Identifies expense transactions significantly above their category average.
class OutlierDetector {
  const OutlierDetector._();

  static const int defaultMultiplier = 3;
  static const int minCategorySamples = 3;

  /// Returns transaction IDs whose expense amount is at least [multiplier]x
  /// the average of other expenses in the same category (whole-Rupiah safe).
  static Set<int> findOutlierIds(
    List<TransactionEntity> transactions, {
    int multiplier = defaultMultiplier,
  }) {
    final byCategory = <int, List<TransactionEntity>>{};
    for (final tx in transactions) {
      if (tx.type != TransactionKind.expense) continue;
      if (!tx.nature.countsAsSpending) continue;
      if (tx.amount <= 0) continue;
      byCategory.putIfAbsent(tx.categoryId, () => []).add(tx);
    }

    final outliers = <int>{};
    for (final items in byCategory.values) {
      if (items.length < minCategorySamples) continue;
      var total = 0;
      for (final item in items) {
        total += item.amount;
      }
      final otherCount = items.length - 1;
      for (final item in items) {
        final otherTotal = total - item.amount;
        if (otherTotal <= 0) continue;
        // Compare using integer cross-multiplication:
        // item.amount >= multiplier * (otherTotal / otherCount)
        if (item.amount * otherCount >= multiplier * otherTotal) {
          outliers.add(item.id);
        }
      }
    }
    return outliers;
  }
}
