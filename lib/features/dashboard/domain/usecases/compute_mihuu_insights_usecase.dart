import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

class WorthItSummary {
  const WorthItSummary({
    required this.worthItCount,
    required this.worthItAmount,
    required this.totalExpenseCount,
    required this.totalExpenseAmount,
    required this.ratingCounts,
  });

  final int worthItCount;
  final int worthItAmount;
  final int totalExpenseCount;
  final int totalExpenseAmount;
  final Map<String, int> ratingCounts;

  bool get hasData => worthItCount > 0 || ratingCounts.isNotEmpty;

  int get worthItPercent => totalExpenseAmount <= 0
      ? 0
      : ((worthItAmount * 100) / totalExpenseAmount).round();
}

class TagExpenseBreakdown {
  const TagExpenseBreakdown({
    required this.tag,
    required this.totalAmount,
    required this.count,
    required this.sharePercent,
  });

  final String tag;
  final int totalAmount;
  final int count;
  final int sharePercent;
}

class CardExpenseDistribution {
  const CardExpenseDistribution({
    required this.cardId,
    required this.cardName,
    required this.colorHex,
    required this.totalExpense,
    required this.totalIncome,
    required this.count,
    required this.sharePercent,
  });

  final int cardId;
  final String cardName;
  final int? colorHex;
  final int totalExpense;
  final int totalIncome;
  final int count;
  final int sharePercent;
}

/// Computes Mihuu-specific analytics using worth-it flags, post-purchase
/// ratings, custom tags, and per-card spending distribution.
class ComputeMihuuInsightsUseCase {
  const ComputeMihuuInsightsUseCase();

  WorthItSummary computeWorthIt(List<TransactionEntity> transactions) {
    var worthItCount = 0;
    var worthItAmount = 0;
    var totalExpenseCount = 0;
    var totalExpenseAmount = 0;
    final ratingCounts = <String, int>{};

    for (final tx in transactions) {
      if (!tx.nature.countsAsSpending || tx.type != TransactionKind.expense) {
        continue;
      }
      totalExpenseCount++;
      totalExpenseAmount += tx.amount;

      if (tx.isWorthIt) {
        worthItCount++;
        worthItAmount += tx.amount;
      }

      final rating = tx.postPurchaseRating?.trim();
      if (rating != null && rating.isNotEmpty) {
        ratingCounts[rating] = (ratingCounts[rating] ?? 0) + 1;
      }
    }

    return WorthItSummary(
      worthItCount: worthItCount,
      worthItAmount: worthItAmount,
      totalExpenseCount: totalExpenseCount,
      totalExpenseAmount: totalExpenseAmount,
      ratingCounts: ratingCounts,
    );
  }

  List<TagExpenseBreakdown> computeTagBreakdown(
    List<TransactionEntity> transactions, {
    int limit = 6,
  }) {
    final labels = <String, String>{};
    final totals = <String, int>{};
    final counts = <String, int>{};
    var taggedTotal = 0;

    for (final tx in transactions) {
      if (!tx.nature.countsAsSpending || tx.type != TransactionKind.expense) {
        continue;
      }
      final rawTag = tx.tag?.trim();
      if (rawTag == null || rawTag.isEmpty) continue;

      final key = rawTag.toLowerCase();
      labels.putIfAbsent(key, () => rawTag);
      totals[key] = (totals[key] ?? 0) + tx.amount;
      counts[key] = (counts[key] ?? 0) + 1;
      taggedTotal += tx.amount;
    }

    final entries = totals.entries.toList(growable: false)
      ..sort((a, b) => b.value.compareTo(a.value));

    return entries.take(limit).map((entry) {
      final share = taggedTotal <= 0
          ? 0
          : ((entry.value * 100) / taggedTotal).round();
      return TagExpenseBreakdown(
        tag: labels[entry.key] ?? entry.key,
        totalAmount: entry.value,
        count: counts[entry.key] ?? 0,
        sharePercent: share,
      );
    }).toList(growable: false);
  }

  List<CardExpenseDistribution> computeCardDistribution(
    List<TransactionEntity> transactions,
  ) {
    final names = <int, String>{};
    final colors = <int, int?>{};
    final expenses = <int, int>{};
    final incomes = <int, int>{};
    final counts = <int, int>{};
    var totalExpenseAll = 0;

    for (final tx in transactions) {
      if (!tx.nature.countsAsSpending && !tx.nature.countsAsIncome) continue;
      final cid = tx.cardId;
      names.putIfAbsent(cid, () => tx.cardName ?? 'Kartu #$cid');
      colors.putIfAbsent(cid, () => tx.cardColorHex);
      counts[cid] = (counts[cid] ?? 0) + 1;

      if (tx.type == TransactionKind.expense) {
        expenses[cid] = (expenses[cid] ?? 0) + tx.amount;
        totalExpenseAll += tx.amount;
      } else {
        incomes[cid] = (incomes[cid] ?? 0) + tx.amount;
      }
    }

    final items = counts.keys.map((cid) {
      final exp = expenses[cid] ?? 0;
      final inc = incomes[cid] ?? 0;
      final share =
          totalExpenseAll <= 0 ? 0 : ((exp * 100) / totalExpenseAll).round();
      return CardExpenseDistribution(
        cardId: cid,
        cardName: names[cid] ?? 'Kartu #$cid',
        colorHex: colors[cid],
        totalExpense: exp,
        totalIncome: inc,
        count: counts[cid] ?? 0,
        sharePercent: share,
      );
    }).toList(growable: false)
      ..sort((a, b) {
        final expCompare = b.totalExpense.compareTo(a.totalExpense);
        if (expCompare != 0) return expCompare;
        return b.totalIncome.compareTo(a.totalIncome);
      });

    return items;
  }
}
