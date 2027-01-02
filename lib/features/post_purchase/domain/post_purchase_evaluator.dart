import '../../transactions/domain/entities/category_entity.dart';
import '../../transactions/domain/entities/transaction_entity.dart';

enum PostPurchaseRating {
  loved('loved', 'Puas Banget', 'Bahagia banget sama pilihan ini!'),
  neutral('neutral', 'Biasa Aja', 'Lumayan kepakai, nggak nyesel.'),
  regret('regret', 'Nyesel', 'Catatan berharga buat belanja berikutnya.');

  const PostPurchaseRating(this.key, this.label, this.feedbackMessage);

  final String key;
  final String label;
  final String feedbackMessage;

  static PostPurchaseRating? fromKey(String? key) {
    if (key == null) return null;
    for (final value in values) {
      if (value.key == key) return value;
    }
    return null;
  }
}

class PostPurchaseEvaluator {
  const PostPurchaseEvaluator._();

  static const int defaultMinAmount = 50000;
  static const int defaultMinDaysAgo = 6;
  static const int defaultMaxDaysAgo = 21;

  /// Picks transactions eligible for the H+7 post-purchase check-in.
  static List<TransactionEntity> findPendingCheckIns(
    List<TransactionEntity> transactions, {
    required DateTime now,
    int minAmount = defaultMinAmount,
    int minDaysAgo = defaultMinDaysAgo,
    int maxDaysAgo = defaultMaxDaysAgo,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final pending = <TransactionEntity>[];

    for (final tx in transactions) {
      if (tx.deletedAt != null) continue;
      if (tx.type != TransactionKind.expense) continue;
      if (!tx.nature.countsAsSpending) continue;
      if (tx.amount < minAmount) continue;
      if (tx.postPurchaseRating != null) continue;
      final tagLower = tx.tag?.toLowerCase() ?? '';
      if (tagLower.contains('rutin') || tagLower.contains('tagihan')) continue;

      final txDay = DateTime(
        tx.occurredAt.year,
        tx.occurredAt.month,
        tx.occurredAt.day,
      );
      final daysAgo = today.difference(txDay).inDays;
      if (daysAgo >= minDaysAgo && daysAgo <= maxDaysAgo) {
        pending.add(tx);
      }
    }

    pending.sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    return pending;
  }
}
