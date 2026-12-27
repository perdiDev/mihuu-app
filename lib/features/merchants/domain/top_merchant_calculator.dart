import '../../../core/utils/text_similarity.dart';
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

  static const double _fuzzyClusterThreshold = 0.85;

  /// Groups expense transactions by normalized + fuzzy-matched merchant name
  /// and sorts descending by total spending.
  static List<MerchantSpendingEntry> compute(
    List<TransactionEntity> transactions,
  ) {
    final buckets = <String, _MerchantBucket>{};

    for (final tx in transactions) {
      if (!tx.nature.countsAsSpending || tx.type != TransactionKind.expense) {
        continue;
      }
      final cleaned = tx.title.trim();
      if (cleaned.isEmpty) continue;
      final key = TextSimilarity.normalizeMerchantText(cleaned);
      if (key.isEmpty) continue;

      String? matchedKey;
      if (buckets.containsKey(key)) {
        matchedKey = key;
      } else {
        for (final existingKey in buckets.keys) {
          if (TextSimilarity.similarityScore(key, existingKey) >=
              _fuzzyClusterThreshold) {
            matchedKey = existingKey;
            break;
          }
        }
      }

      if (matchedKey == null) {
        buckets[key] = _MerchantBucket(
          displayName: cleaned,
          totalAmount: tx.amount,
          visitCount: 1,
          lastVisitedAt: tx.occurredAt,
        );
      } else {
        final existing = buckets[matchedKey]!;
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
