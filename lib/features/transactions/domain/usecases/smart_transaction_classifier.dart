import '../../../../core/utils/text_similarity.dart';
import '../entities/category_entity.dart';
import '../entities/transaction_entity.dart';
import 'smart_category_helper.dart';

/// Pure Dart suggestion output from [SmartTransactionClassifier].
class TransactionSuggestion {
  const TransactionSuggestion({
    required this.categoryId,
    required this.confidence,
    required this.reason,
    this.suggestedTags = const [],
    this.suggestedCardId,
    this.canonicalMerchantName,
  });

  final int categoryId;

  /// Integer confidence score in `[0, 100]`.
  final int confidence;

  /// Short Bahasa Indonesia explanation shown to the user.
  final String reason;

  /// Up to 3 frequently paired tags.
  final List<String> suggestedTags;

  /// Most frequently used card/wallet ID for the matched merchant.
  final int? suggestedCardId;

  /// Cleanest/most frequent merchant title seen in history if different.
  final String? canonicalMerchantName;
}

/// Pure Dart offline hybrid classifier combining:
/// 1. Exact/normalized historical match
/// 2. Fuzzy merchant similarity (Levenshtein + Jaccard)
/// 3. Lightweight token-to-category frequency (Naive Bayes style)
/// 4. Indonesian keyword fallback for cold-start users
/// 5. Time-of-day tie-breaker via [SmartCategoryHelper]
abstract final class SmartTransactionClassifier {
  static const double _fuzzyThreshold = 0.75;

  static const Map<String, List<String>> _expenseKeywordMap = {
    'kopi': ['makan', 'minum', 'kopi', 'jajan', 'nongkrong'],
    'cafe': ['makan', 'minum', 'kopi', 'jajan', 'nongkrong'],
    'makan': ['makan', 'kuliner', 'makanan'],
    'nasi': ['makan', 'kuliner', 'makanan'],
    'bakso': ['makan', 'kuliner', 'makanan'],
    'mie': ['makan', 'kuliner', 'makanan'],
    'grabfood': ['makan', 'kuliner', 'makanan'],
    'gofood': ['makan', 'kuliner', 'makanan'],
    'shopeefood': ['makan', 'kuliner', 'makanan'],
    'indomaret': ['belanja', 'groceries', 'kebutuhan', 'minimarket'],
    'alfamart': ['belanja', 'groceries', 'kebutuhan', 'minimarket'],
    'superindo': ['belanja', 'groceries', 'kebutuhan'],
    'shopee': ['belanja', 'online', 'shopping'],
    'tokopedia': ['belanja', 'online', 'shopping'],
    'lazada': ['belanja', 'online', 'shopping'],
    'bensin': ['transport', 'kendaraan', 'bbm', 'bensin'],
    'pertamina': ['transport', 'kendaraan', 'bbm', 'bensin'],
    'shell': ['transport', 'kendaraan', 'bbm', 'bensin'],
    'grab': ['transport', 'ojek', 'perjalanan'],
    'gojek': ['transport', 'ojek', 'perjalanan'],
    'parkir': ['transport', 'parkir', 'kendaraan'],
    'tol': ['transport', 'kendaraan'],
    'pln': ['tagihan', 'listrik', 'utilitas'],
    'listrik': ['tagihan', 'listrik', 'utilitas'],
    'wifi': ['tagihan', 'internet', 'utilitas'],
    'indihome': ['tagihan', 'internet', 'utilitas'],
    'pulsa': ['tagihan', 'internet', 'komunikasi'],
    'kuota': ['tagihan', 'internet', 'komunikasi'],
    'netflix': ['langganan', 'hiburan', 'subscription'],
    'spotify': ['langganan', 'hiburan', 'subscription'],
    'youtube': ['langganan', 'hiburan', 'subscription'],
    'apotek': ['kesehatan', 'obat', 'medis'],
    'dokter': ['kesehatan', 'medis'],
  };

  static const Map<String, List<String>> _incomeKeywordMap = {
    'gaji': ['gaji', 'salary', 'penghasilan', 'pendapatan'],
    'bonus': ['bonus', 'insentif', 'gaji'],
    'thr': ['bonus', 'thr', 'gaji'],
    'freelance': ['freelance', 'sampingan', 'proyek'],
    'transfer': ['transfer', 'pemasukan', 'pendapatan'],
    'refund': ['refund', 'cashback', 'pengembalian'],
    'cashback': ['cashback', 'refund', 'bonus'],
    'dividen': ['investasi', 'dividen', 'bunga'],
    'bunga': ['investasi', 'bunga', 'tabungan'],
  };

  /// Suggests category, tags, card, and canonical merchant name for [title].
  /// Returns `null` when [categories] is empty or no matching category exists.
  static TransactionSuggestion? suggest({
    required String title,
    required TransactionKind type,
    required List<CategoryEntity> categories,
    required List<TransactionEntity> history,
    DateTime? now,
    int tagLimit = 3,
  }) {
    final validCategories = categories
        .where((c) => c.type == type)
        .toList(growable: false);
    if (validCategories.isEmpty) return null;

    final validCategoryIds = {for (final c in validCategories) c.id};
    final relevantHistory = history
        .where((tx) => tx.type == type && validCategoryIds.contains(tx.categoryId))
        .toList(growable: false);

    final normalizedInput = TextSimilarity.normalizeMerchantText(title);
    final inputTokens = TextSimilarity.tokenize(title);
    final currentTime = now ?? DateTime.now();

    final categoryScores = <int, int>{};
    final tagScores = <String, int>{};
    final cardScores = <int, int>{};
    final merchantCounts = <String, int>{};
    final categoryReasons = <int, String>{};

    var hasExactMatch = false;
    var hasFuzzyMatch = false;

    if (normalizedInput.isNotEmpty) {
      // 1 & 2. Exact / normalized match & fuzzy merchant similarity.
      for (final tx in relevantHistory) {
        final txNorm = TextSimilarity.normalizeMerchantText(tx.title);
        if (txNorm.isEmpty) continue;

        final daysAgo = currentTime.difference(tx.occurredAt).inDays;
        final recencyBonus = daysAgo <= 30 ? 4 : (daysAgo <= 90 ? 2 : 1);

        if (txNorm == normalizedInput) {
          hasExactMatch = true;
          categoryScores[tx.categoryId] =
              (categoryScores[tx.categoryId] ?? 0) + 30 + recencyBonus;
          categoryReasons[tx.categoryId] = 'Sesuai riwayat sebelumnya';
          _accumulateMeta(tx, 10 + recencyBonus, tagScores, cardScores, merchantCounts);
          continue;
        }

        final sim = TextSimilarity.similarityScore(normalizedInput, txNorm);
        if (sim >= _fuzzyThreshold) {
          hasFuzzyMatch = true;
          final weight = (sim * 20).round() + recencyBonus;
          categoryScores[tx.categoryId] =
              (categoryScores[tx.categoryId] ?? 0) + weight;
          categoryReasons.putIfAbsent(
            tx.categoryId,
            () => 'Mirip transaksi sebelumnya',
          );
          _accumulateMeta(tx, weight, tagScores, cardScores, merchantCounts);
        }
      }

      // 3. Lightweight token-to-category frequency (Naive Bayes style).
      if (inputTokens.isNotEmpty) {
        final tokenSet = inputTokens.toSet();
        for (final tx in relevantHistory) {
          final txTokens = TextSimilarity.tokenize(tx.title);
          if (txTokens.isEmpty) continue;
          var overlap = 0;
          for (final t in txTokens) {
            if (tokenSet.contains(t)) overlap++;
          }
          if (overlap > 0) {
            final weight = overlap * 5;
            categoryScores[tx.categoryId] =
                (categoryScores[tx.categoryId] ?? 0) + weight;
            categoryReasons.putIfAbsent(
              tx.categoryId,
              () => 'Berdasarkan pola kata',
            );
            final tag = tx.tag?.trim();
            if (tag != null && tag.isNotEmpty) {
              final cleanTag = tag.toLowerCase();
              tagScores[cleanTag] = (tagScores[cleanTag] ?? 0) + weight;
            }
          }
        }
      }

      // 4. Cold-start Indonesian keyword fallback.
      final keywordMap =
          type == TransactionKind.income ? _incomeKeywordMap : _expenseKeywordMap;
      for (final entry in keywordMap.entries) {
        if (!normalizedInput.contains(entry.key)) continue;
        for (final cat in validCategories) {
          final catName = cat.name.toLowerCase();
          if (entry.value.any(catName.contains)) {
            categoryScores[cat.id] = (categoryScores[cat.id] ?? 0) + 12;
            categoryReasons.putIfAbsent(cat.id, () => 'Kata kunci terdeteksi');
          }
        }
      }
    }

    // 5. Time-of-day tie-breaker from existing SmartCategoryHelper.
    final timeSuggestions = SmartCategoryHelper.suggestForHour(
      categories: validCategories,
      recentTransactions: relevantHistory,
      hour: currentTime.hour,
      limit: 3,
    );
    for (var i = 0; i < timeSuggestions.length; i++) {
      final cat = timeSuggestions[i];
      categoryScores[cat.id] = (categoryScores[cat.id] ?? 0) + (3 - i);
      categoryReasons.putIfAbsent(cat.id, () => 'Sering dipakai jam ini');
    }

    if (categoryScores.isEmpty) return null;

    var bestCategoryId = categoryScores.keys.first;
    var bestScore = categoryScores[bestCategoryId]!;
    for (final entry in categoryScores.entries) {
      if (entry.value > bestScore) {
        bestCategoryId = entry.key;
        bestScore = entry.value;
      }
    }

    final confidence = _computeConfidence(
      bestScore: bestScore,
      hasExactMatch: hasExactMatch,
      hasFuzzyMatch: hasFuzzyMatch,
      hasInput: normalizedInput.isNotEmpty,
    );

    final sortedTags = tagScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final suggestedTags = sortedTags
        .take(tagLimit)
        .map((e) => e.key)
        .toList(growable: false);

    int? suggestedCardId;
    if (cardScores.isNotEmpty) {
      suggestedCardId = cardScores.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;
    }

    String? canonicalName;
    if (merchantCounts.isNotEmpty) {
      final bestMerchant = merchantCounts.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;
      if (bestMerchant.trim().toLowerCase() != title.trim().toLowerCase()) {
        canonicalName = bestMerchant;
      }
    }

    return TransactionSuggestion(
      categoryId: bestCategoryId,
      confidence: confidence,
      reason: categoryReasons[bestCategoryId] ?? 'Berdasarkan riwayat',
      suggestedTags: suggestedTags,
      suggestedCardId: suggestedCardId,
      canonicalMerchantName: canonicalName,
    );
  }

  static void _accumulateMeta(
    TransactionEntity tx,
    int weight,
    Map<String, int> tagScores,
    Map<int, int> cardScores,
    Map<String, int> merchantCounts,
  ) {
    final tag = tx.tag?.trim();
    if (tag != null && tag.isNotEmpty) {
      final cleanTag = tag.toLowerCase();
      tagScores[cleanTag] = (tagScores[cleanTag] ?? 0) + weight;
    }
    cardScores[tx.cardId] = (cardScores[tx.cardId] ?? 0) + weight;
    final cleanTitle = tx.title.trim();
    if (cleanTitle.isNotEmpty) {
      merchantCounts[cleanTitle] = (merchantCounts[cleanTitle] ?? 0) + 1;
    }
  }

  static int _computeConfidence({
    required int bestScore,
    required bool hasExactMatch,
    required bool hasFuzzyMatch,
    required bool hasInput,
  }) {
    if (!hasInput) return 35;
    if (hasExactMatch) return bestScore >= 60 ? 96 : 88;
    if (hasFuzzyMatch) return bestScore >= 35 ? 82 : 70;
    if (bestScore >= 12) return 60;
    if (bestScore >= 5) return 45;
    return 30;
  }
}
