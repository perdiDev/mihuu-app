import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../entities/budget_entity.dart';

class AdaptiveBudgetRecommendation {
  const AdaptiveBudgetRecommendation({
    required this.category,
    required this.recommendedLimit,
    required this.threeMonthAverage,
    required this.activeMonthsCount,
    required this.reasonId,
    required this.reasonEn,
    this.existingBudgetId,
    this.currentLimit,
  });

  final CategoryEntity category;
  final int recommendedLimit;
  final int threeMonthAverage;
  final int activeMonthsCount;
  final int? existingBudgetId;
  final int? currentLimit;
  final String reasonId;
  final String reasonEn;

  bool get isUpdate => existingBudgetId != null;
}

/// Pure Dart integer-safe use case that recommends realistic monthly category
/// budgets from the last 3 completed months (with fallback to current month).
class ComputeAdaptiveBudgetRecommendationsUseCase {
  const ComputeAdaptiveBudgetRecommendationsUseCase();

  List<AdaptiveBudgetRecommendation> call({
    required List<TransactionEntity> transactions,
    required List<CategoryEntity> expenseCategories,
    required List<BudgetEntity> existingBudgets,
    required DateTime now,
    int headroomPercent = 10,
    int maxResults = 6,
  }) {
    if (expenseCategories.isEmpty || transactions.isEmpty) return const [];

    final currentMonthStart = DateTime(now.year, now.month, 1);
    final priorMonthKeys = <int>{
      _monthKey(DateTime(currentMonthStart.year, currentMonthStart.month - 3, 1)),
      _monthKey(DateTime(currentMonthStart.year, currentMonthStart.month - 2, 1)),
      _monthKey(DateTime(currentMonthStart.year, currentMonthStart.month - 1, 1)),
    };
    final currentMonthKey = _monthKey(currentMonthStart);

    // Map categoryId -> monthKey -> summed expense (whole IDR).
    final monthlyTotalsByCategory = <int, Map<int, int>>{};
    for (final tx in transactions) {
      if (tx.type != TransactionKind.expense) continue;
      if (!tx.nature.affectsBudget) continue;
      if (tx.deletedAt != null) continue;
      if (tx.amount <= 0) continue;

      final key = _monthKey(tx.occurredAt);
      if (!priorMonthKeys.contains(key) && key != currentMonthKey) continue;

      if (tx.splits.isNotEmpty) {
        for (final split in tx.splits) {
          if (split.amount <= 0) continue;
          final perMonth = monthlyTotalsByCategory.putIfAbsent(
            split.categoryId,
            () => <int, int>{},
          );
          perMonth[key] = (perMonth[key] ?? 0) + split.amount;
        }
      } else {
        final perMonth = monthlyTotalsByCategory.putIfAbsent(
          tx.categoryId,
          () => <int, int>{},
        );
        perMonth[key] = (perMonth[key] ?? 0) + tx.amount;
      }
    }

    final recommendations = <AdaptiveBudgetRecommendation>[];

    for (final cat in expenseCategories) {
      final perMonth = monthlyTotalsByCategory[cat.id];
      if (perMonth == null || perMonth.isEmpty) continue;

      final priorActive = <int>[];
      for (final key in priorMonthKeys) {
        final total = perMonth[key] ?? 0;
        if (total > 0) priorActive.add(total);
      }

      int baseline;
      int activeMonthsCount;
      var usedCurrentMonthFallback = false;

      if (priorActive.isNotEmpty) {
        activeMonthsCount = priorActive.length;
        if (priorActive.length == 3) {
          priorActive.sort();
          final mean =
              (priorActive[0] + priorActive[1] + priorActive[2]) ~/ 3;
          final median = priorActive[1];
          // Blend median (2x) and mean (1x) to dampen one-off spikes.
          baseline = (median * 2 + mean) ~/ 3;
        } else {
          final sum = priorActive.fold<int>(0, (acc, v) => acc + v);
          baseline = sum ~/ activeMonthsCount;
        }
      } else {
        final currentTotal = perMonth[currentMonthKey] ?? 0;
        if (currentTotal <= 0) continue;
        baseline = currentTotal;
        activeMonthsCount = 1;
        usedCurrentMonthFallback = true;
      }

      final rawLimit = (baseline * (100 + headroomPercent)) ~/ 100;
      final recommendedLimit = _roundRupiah(rawLimit);

      final existingBudget = _findSingleCategoryMonthlyBudget(
        existingBudgets,
        cat.id,
      );
      if (existingBudget != null) {
        final diff = (recommendedLimit - existingBudget.limitAmount).abs();
        if (diff * 100 <= existingBudget.limitAmount * 10) {
          // Already calibrated within +/-10%.
          continue;
        }
      }

      final (reasonId, reasonEn) = _buildReason(
        baseline: baseline,
        activeMonthsCount: activeMonthsCount,
        headroomPercent: headroomPercent,
        usedCurrentMonthFallback: usedCurrentMonthFallback,
        existingLimit: existingBudget?.limitAmount,
        recommendedLimit: recommendedLimit,
      );

      recommendations.add(
        AdaptiveBudgetRecommendation(
          category: cat,
          recommendedLimit: recommendedLimit,
          threeMonthAverage: baseline,
          activeMonthsCount: activeMonthsCount,
          existingBudgetId: existingBudget?.id,
          currentLimit: existingBudget?.limitAmount,
          reasonId: reasonId,
          reasonEn: reasonEn,
        ),
      );
    }

    recommendations
        .sort((a, b) => b.threeMonthAverage.compareTo(a.threeMonthAverage));
    return recommendations.take(maxResults).toList(growable: false);
  }

  static int _monthKey(DateTime dt) => dt.year * 12 + dt.month;

  static int _roundRupiah(int amount) {
    if (amount <= 0) return 10000;
    if (amount < 100000) {
      final rounded = ((amount + 2500) ~/ 5000) * 5000;
      return rounded < 10000 ? 10000 : rounded;
    }
    if (amount < 500000) {
      return ((amount + 12500) ~/ 25000) * 25000;
    }
    if (amount < 2000000) {
      return ((amount + 25000) ~/ 50000) * 50000;
    }
    return ((amount + 50000) ~/ 100000) * 100000;
  }

  static BudgetEntity? _findSingleCategoryMonthlyBudget(
    List<BudgetEntity> budgets,
    int categoryId,
  ) {
    for (final b in budgets) {
      if (!b.isActive) continue;
      if (b.periodKind != BudgetPeriodKind.monthly) continue;
      if (b.categories.length == 1 && b.categories.first.id == categoryId) {
        return b;
      }
    }
    return null;
  }

  static (String, String) _buildReason({
    required int baseline,
    required int activeMonthsCount,
    required int headroomPercent,
    required bool usedCurrentMonthFallback,
    required int? existingLimit,
    required int recommendedLimit,
  }) {
    final avgText = _formatSimpleRp(baseline);
    if (existingLimit != null) {
      final directionId =
          recommendedLimit > existingLimit ? 'naikkan' : 'turunkan';
      final directionEn =
          recommendedLimit > existingLimit ? 'raise' : 'lower';
      return (
        'Rata-rata $avgText ($activeMonthsCount bln), saran $directionId +$headroomPercent%',
        'Avg $avgText ($activeMonthsCount mo), suggest $directionEn +$headroomPercent%',
      );
    }
    if (usedCurrentMonthFallback) {
      return (
        'Bulan ini $avgText + ruang aman $headroomPercent%',
        'This month $avgText + $headroomPercent% buffer',
      );
    }
    return (
      'Rata-rata $activeMonthsCount bln: $avgText (+$headroomPercent%)',
      '$activeMonthsCount mo avg: $avgText (+$headroomPercent%)',
    );
  }

  static String _formatSimpleRp(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return 'Rp${buffer.toString()}';
  }
}
