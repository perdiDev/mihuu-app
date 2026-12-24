import '../../transactions/domain/entities/category_entity.dart';
import '../../transactions/domain/entities/transaction_entity.dart';

class MerchantSpendingEntry {
  const MerchantSpendingEntry({
    required this.merchantName,
    required this.totalAmount,
    required this.visitCount,
    required this.lastVisitedAt,
  });

  final String merchantName;
  final int totalAmount;
  final int visitCount;
  final DateTime lastVisitedAt;
}

class TopMerchantCalculator {
  const TopMerchantCalculator._();

  /// Groups expense transactions by normalized merchant/title name and sorts
  /// descending by total spending.
  static List<MerchantSpendingEntry> compute(
    List<TransactionEntity> transactions,
  ) {
    final buckets = <String, _MerchantBucket>{};

    for (final tx in transactions) {
      if (tx.type != TransactionKind.expense) continue;
      final cleaned = tx.title.trim();
      if (cleaned.isEmpty) continue;
      final key = _normalizeKey(cleaned);

      final existing = buckets[key];
      if (existing == null) {
        buckets[key] = _MerchantBucket(
          displayName: cleaned,
          totalAmount: tx.amount,
          visitCount: 1,
          lastVisitedAt: tx.occurredAt,
        );
      } else {
        existing.totalAmount += tx.amount;
        existing.visitCount += 1;
        if (tx.occurredAt.isAfter(existing.lastVisitedAt)) {
          existing.lastVisitedAt = tx.occurredAt;
          existing.displayName = cleaned;
        }
      }
    }

    final list = buckets.values
        .map(
          (b) => MerchantSpendingEntry(
            merchantName: b.displayName,
            totalAmount: b.totalAmount,
            visitCount: b.visitCount,
            lastVisitedAt: b.lastVisitedAt,
          ),
        )
        .toList();

    list.sort((a, b) {
      final byAmount = b.totalAmount.compareTo(a.totalAmount);
      if (byAmount != 0) return byAmount;
      return b.visitCount.compareTo(a.visitCount);
    });
    return list;
  }

  static String _normalizeKey(String raw) {
    return raw.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

class _MerchantBucket {
  _MerchantBucket({
    required this.displayName,
    required this.totalAmount,
    required this.visitCount,
    required this.lastVisitedAt,
  });

  String displayName;
  int totalAmount;
  int visitCount;
  DateTime lastVisitedAt;
}
