import '../../transactions/domain/entities/category_entity.dart';
import '../../transactions/domain/entities/transaction_entity.dart';

enum RegretRiskLevel { low, medium, high }

enum RegretTimeBucket { morning, midday, evening, lateNight }

enum RegretAmountTier { small, medium, large }

class RegretBucketStats {
  const RegretBucketStats({
    required this.count,
    required this.regretPercent,
  });

  final int count;
  final int regretPercent;
}

class RegretPatternProfile {
  const RegretPatternProfile({
    required this.totalEvaluated,
    required this.overallRegretPercent,
    required this.byTimeBucket,
    required this.byCategoryId,
    required this.byAmountTier,
  });

  final int totalEvaluated;
  final int overallRegretPercent;
  final Map<RegretTimeBucket, RegretBucketStats> byTimeBucket;
  final Map<int, RegretBucketStats> byCategoryId;
  final Map<RegretAmountTier, RegretBucketStats> byAmountTier;
}

class RegretRiskAssessment {
  const RegretRiskAssessment({
    required this.regretRiskPercent,
    required this.worthItScorePercent,
    required this.level,
    required this.sampleCount,
    required this.summaryId,
    required this.summaryEn,
    this.riskFactorsId = const [],
    this.riskFactorsEn = const [],
  });

  final int regretRiskPercent;
  final int worthItScorePercent;
  final RegretRiskLevel level;
  final int sampleCount;
  final String summaryId;
  final String summaryEn;
  final List<String> riskFactorsId;
  final List<String> riskFactorsEn;

  bool get hasEnoughData => sampleCount >= 3;
}

/// Pure Dart offline predictor that estimates whether a planned purchase is
/// likely to feel worth-it or trigger buyer's remorse using historical
/// `postPurchaseRating` and `isWorthIt` signals.
abstract final class RegretRiskPredictor {
  static const int _minGlobalSamples = 3;
  static const int _minBucketSamples = 2;

  static RegretTimeBucket timeBucketFor(DateTime dateTime) {
    final hour = dateTime.hour;
    if (hour >= 5 && hour <= 10) return RegretTimeBucket.morning;
    if (hour >= 11 && hour <= 16) return RegretTimeBucket.midday;
    if (hour >= 17 && hour <= 20) return RegretTimeBucket.evening;
    return RegretTimeBucket.lateNight;
  }

  static RegretAmountTier amountTierFor(int amount) {
    if (amount < 50000) return RegretAmountTier.small;
    if (amount <= 150000) return RegretAmountTier.medium;
    return RegretAmountTier.large;
  }

  static int? _regretPointsFor(TransactionEntity tx) {
    if (tx.postPurchaseRating == 'regret') return 100;
    if (tx.postPurchaseRating == 'neutral') return 35;
    if (tx.isWorthIt || tx.postPurchaseRating == 'loved') return 0;
    return null;
  }

  static RegretPatternProfile buildProfile(
    List<TransactionEntity> transactions,
  ) {
    var totalCount = 0;
    var totalPoints = 0;

    final timeCount = <RegretTimeBucket, int>{};
    final timePoints = <RegretTimeBucket, int>{};
    final categoryCount = <int, int>{};
    final categoryPoints = <int, int>{};
    final tierCount = <RegretAmountTier, int>{};
    final tierPoints = <RegretAmountTier, int>{};

    for (final tx in transactions) {
      if (tx.type != TransactionKind.expense) continue;
      if (tx.deletedAt != null) continue;
      final points = _regretPointsFor(tx);
      if (points == null) continue;

      totalCount++;
      totalPoints += points;

      final bucket = timeBucketFor(tx.occurredAt);
      timeCount[bucket] = (timeCount[bucket] ?? 0) + 1;
      timePoints[bucket] = (timePoints[bucket] ?? 0) + points;

      categoryCount[tx.categoryId] = (categoryCount[tx.categoryId] ?? 0) + 1;
      categoryPoints[tx.categoryId] =
          (categoryPoints[tx.categoryId] ?? 0) + points;

      final tier = amountTierFor(tx.amount);
      tierCount[tier] = (tierCount[tier] ?? 0) + 1;
      tierPoints[tier] = (tierPoints[tier] ?? 0) + points;
    }

    RegretBucketStats stats(int count, int points) => RegretBucketStats(
          count: count,
          regretPercent: count <= 0 ? 0 : (points / count).round().clamp(0, 100),
        );

    return RegretPatternProfile(
      totalEvaluated: totalCount,
      overallRegretPercent:
          totalCount <= 0 ? 0 : (totalPoints / totalCount).round().clamp(0, 100),
      byTimeBucket: {
        for (final entry in timeCount.entries)
          entry.key: stats(entry.value, timePoints[entry.key] ?? 0),
      },
      byCategoryId: {
        for (final entry in categoryCount.entries)
          entry.key: stats(entry.value, categoryPoints[entry.key] ?? 0),
      },
      byAmountTier: {
        for (final entry in tierCount.entries)
          entry.key: stats(entry.value, tierPoints[entry.key] ?? 0),
      },
    );
  }

  static RegretRiskAssessment assess({
    required List<TransactionEntity> transactions,
    required int amount,
    required DateTime atTime,
    int? categoryId,
    String? categoryName,
  }) {
    final profile = buildProfile(transactions);

    if (profile.totalEvaluated < _minGlobalSamples) {
      return RegretRiskAssessment(
        regretRiskPercent: 0,
        worthItScorePercent: 100,
        level: RegretRiskLevel.low,
        sampleCount: profile.totalEvaluated,
        summaryId:
            'Beri rating check-in H+7 atau bintang Worth-It minimal 3 kali agar Mihuu bisa membaca polamu.',
        summaryEn:
            'Rate at least 3 H+7 check-ins or Worth-It stars so Mihuu can learn your spending pattern.',
      );
    }

    var weightedSum = 0;
    var activeWeight = 0;
    final factorsId = <String>[];
    final factorsEn = <String>[];

    if (categoryId != null) {
      final catStats = profile.byCategoryId[categoryId];
      if (catStats != null && catStats.count >= _minBucketSamples) {
        weightedSum += catStats.regretPercent * 45;
        activeWeight += 45;
        if (catStats.regretPercent >= 50) {
          final label = (categoryName != null && categoryName.trim().isNotEmpty)
              ? 'Kategori ${categoryName.trim()} sering nyesel'
              : 'Kategori sering nyesel';
          final labelEn =
              (categoryName != null && categoryName.trim().isNotEmpty)
                  ? '${categoryName.trim()} often regretted'
                  : 'Category often regretted';
          factorsId.add(label);
          factorsEn.add(labelEn);
        }
      }
    }

    if (amount > 0) {
      final tier = amountTierFor(amount);
      final tierStats = profile.byAmountTier[tier];
      if (tierStats != null && tierStats.count >= _minBucketSamples) {
        weightedSum += tierStats.regretPercent * 30;
        activeWeight += 30;
        if (tierStats.regretPercent >= 50) {
          factorsId.add(_tierLabelId(tier));
          factorsEn.add(_tierLabelEn(tier));
        }
      }
    }

    final bucket = timeBucketFor(atTime);
    final timeStats = profile.byTimeBucket[bucket];
    if (timeStats != null && timeStats.count >= _minBucketSamples) {
      weightedSum += timeStats.regretPercent * 25;
      activeWeight += 25;
      if (timeStats.regretPercent >= 50) {
        factorsId.add(_timeLabelId(bucket));
        factorsEn.add(_timeLabelEn(bucket));
      }
    }

    if (activeWeight < 100) {
      final remaining = 100 - activeWeight;
      weightedSum += profile.overallRegretPercent * remaining;
      activeWeight = 100;
    }

    final regretPercent = (weightedSum / activeWeight).round().clamp(0, 100);
    final worthItScore = (100 - regretPercent).clamp(0, 100);
    final level = regretPercent >= 65
        ? RegretRiskLevel.high
        : regretPercent >= 35
            ? RegretRiskLevel.medium
            : RegretRiskLevel.low;

    final (summaryId, summaryEn) = _buildSummary(
      level: level,
      worthItScore: worthItScore,
      factorsId: factorsId,
      factorsEn: factorsEn,
      sampleCount: profile.totalEvaluated,
    );

    return RegretRiskAssessment(
      regretRiskPercent: regretPercent,
      worthItScorePercent: worthItScore,
      level: level,
      sampleCount: profile.totalEvaluated,
      summaryId: summaryId,
      summaryEn: summaryEn,
      riskFactorsId: factorsId,
      riskFactorsEn: factorsEn,
    );
  }

  static String _timeLabelId(RegretTimeBucket bucket) => switch (bucket) {
        RegretTimeBucket.morning => 'Jam rawan (pagi)',
        RegretTimeBucket.midday => 'Jam rawan (siang)',
        RegretTimeBucket.evening => 'Jam rawan (sore)',
        RegretTimeBucket.lateNight => 'Jam rawan (malam)',
      };

  static String _timeLabelEn(RegretTimeBucket bucket) => switch (bucket) {
        RegretTimeBucket.morning => 'Risky hour (morning)',
        RegretTimeBucket.midday => 'Risky hour (midday)',
        RegretTimeBucket.evening => 'Risky hour (evening)',
        RegretTimeBucket.lateNight => 'Risky hour (late night)',
      };

  static String _tierLabelId(RegretAmountTier tier) => switch (tier) {
        RegretAmountTier.small => 'Nominal kecil sering impulsif',
        RegretAmountTier.medium => 'Nominal Rp50rb–Rp150rb',
        RegretAmountTier.large => 'Nominal > Rp150rb',
      };

  static String _tierLabelEn(RegretAmountTier tier) => switch (tier) {
        RegretAmountTier.small => 'Small impulsive spend',
        RegretAmountTier.medium => 'Amount Rp50k–Rp150k',
        RegretAmountTier.large => 'Amount > Rp150k',
      };

  static (String, String) _buildSummary({
    required RegretRiskLevel level,
    required int worthItScore,
    required List<String> factorsId,
    required List<String> factorsEn,
    required int sampleCount,
  }) {
    if (level == RegretRiskLevel.high) {
      if (factorsId.isNotEmpty) {
        return (
          'Pola belanjamu ($sampleCount data) menunjukkan risiko nyesel tinggi karena: ${factorsId.join(', ')}. Coba tahan dulu ya.',
          'Your past pattern ($sampleCount items) shows high regret risk: ${factorsEn.join(', ')}. Consider holding off.',
        );
      }
      return (
        'Dari $sampleCount evaluasi terakhirmu, pembelian dengan pola ini cukup sering terasa kurang worth-it.',
        'Based on your last $sampleCount reviews, purchases like this often feel less worth it.',
      );
    }
    if (level == RegretRiskLevel.medium) {
      if (factorsId.isNotEmpty) {
        return (
          'Cukup perlu pertimbangan (${factorsId.join(', ')}). Skor worth-it sekitar $worthItScore%.',
          'Worth a second thought (${factorsEn.join(', ')}). Estimated worth-it score is $worthItScore%.',
        );
      }
      return (
        'Risiko nyesel sedang berdasarkan $sampleCount evaluasi terakhirmu. Pastikan memang benar-benar butuh.',
        'Moderate regret risk based on your last $sampleCount reviews. Double-check if you truly need it.',
      );
    }
    return (
      'Pola ini biasanya terasa worth-it ($worthItScore%) dari $sampleCount evaluasi terakhirmu.',
      'This pattern usually feels worth it ($worthItScore%) based on your last $sampleCount reviews.',
    );
  }
}
