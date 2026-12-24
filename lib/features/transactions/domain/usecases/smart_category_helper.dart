import '../entities/category_entity.dart';
import '../entities/transaction_entity.dart';

/// Pure Dart helper for smart time-of-day category suggestions and
/// adaptive category sorting (most used in last 30 days).
abstract final class SmartCategoryHelper {
  /// Returns up to [limit] suggested category IDs based on current hour
  /// and local historical transaction frequency.
  static List<CategoryEntity> suggestForHour({
    required List<CategoryEntity> categories,
    required List<TransactionEntity> recentTransactions,
    required int hour,
    int limit = 3,
  }) {
    if (categories.isEmpty) return const [];
    final score = <int, int>{};

    // 1. Historical frequency in the same broad time bucket (+3 per match).
    final bucket = _timeBucket(hour);
    for (final tx in recentTransactions) {
      if (_timeBucket(tx.occurredAt.hour) == bucket) {
        score[tx.categoryId] = (score[tx.categoryId] ?? 0) + 3;
      } else {
        score[tx.categoryId] = (score[tx.categoryId] ?? 0) + 1;
      }
    }

    // 2. Gentle keyword hints based on typical Indonesian daily routines.
    final hints = switch (bucket) {
      _TimeBucket.morning => ['makan', 'sarapan', 'kopi', 'transport', 'bensin'],
      _TimeBucket.midday => ['makan', 'siang', 'kopi', 'minum', 'belanja'],
      _TimeBucket.evening => ['makan', 'malam', 'jajan', 'hiburan', 'belanja'],
      _TimeBucket.night => ['jajan', 'makan', 'hiburan', 'tagihan', 'langganan'],
    };

    for (final cat in categories) {
      final lower = cat.name.toLowerCase();
      for (final h in hints) {
        if (lower.contains(h)) {
          score[cat.id] = (score[cat.id] ?? 0) + 2;
          break;
        }
      }
    }

    final ranked = List<CategoryEntity>.from(categories)
      ..sort((a, b) => (score[b.id] ?? 0).compareTo(score[a.id] ?? 0));
    return ranked.take(limit).toList(growable: false);
  }

  /// Suggests the most frequently used card/wallet ID from recent transactions.
  static int? suggestCardId({
    required List<TransactionEntity> recentTransactions,
    required int hour,
  }) {
    final counts = <int, int>{};
    final bucket = _timeBucket(hour);
    for (final tx in recentTransactions) {
      final cardId = tx.cardId;
      final weight = _timeBucket(tx.occurredAt.hour) == bucket ? 2 : 1;
      counts[cardId] = (counts[cardId] ?? 0) + weight;
    }
    if (counts.isEmpty) return null;
    var bestId = counts.keys.first;
    var bestScore = counts[bestId]!;
    for (final entry in counts.entries) {
      if (entry.value > bestScore) {
        bestId = entry.key;
        bestScore = entry.value;
      }
    }
    return bestId;
  }

  /// Sorts categories either by 30-day usage frequency (when [adaptive] is true)
  /// or by [manualOrder] IDs.
  static List<CategoryEntity> sortCategories({
    required List<CategoryEntity> categories,
    required List<TransactionEntity> last30DaysTransactions,
    required bool adaptive,
    required List<int> manualOrder,
  }) {
    final result = List<CategoryEntity>.from(categories);
    if (adaptive) {
      final freq = <int, int>{};
      for (final tx in last30DaysTransactions) {
        freq[tx.categoryId] = (freq[tx.categoryId] ?? 0) + 1;
      }
      result.sort((a, b) {
        final diff = (freq[b.id] ?? 0).compareTo(freq[a.id] ?? 0);
        if (diff != 0) return diff;
        return a.id.compareTo(b.id);
      });
      return result;
    }

    if (manualOrder.isNotEmpty) {
      final indexMap = <int, int>{
        for (var i = 0; i < manualOrder.length; i++) manualOrder[i]: i,
      };
      result.sort((a, b) {
        final ia = indexMap[a.id] ?? 999999;
        final ib = indexMap[b.id] ?? 999999;
        if (ia != ib) return ia.compareTo(ib);
        return a.id.compareTo(b.id);
      });
    }
    return result;
  }

  static _TimeBucket _timeBucket(int hour) {
    if (hour >= 5 && hour < 11) return _TimeBucket.morning;
    if (hour >= 11 && hour < 17) return _TimeBucket.midday;
    if (hour >= 17 && hour < 22) return _TimeBucket.evening;
    return _TimeBucket.night;
  }
}

enum _TimeBucket { morning, midday, evening, night }
