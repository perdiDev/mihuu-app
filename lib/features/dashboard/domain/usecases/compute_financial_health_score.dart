import 'dart:math' as math;

import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

class FinancialHealthScore {
  const FinancialHealthScore({
    required this.totalScore,
    required this.savingsScore,
    required this.budgetScore,
    required this.stabilityScore,
    required this.label,
    required this.insight,
  });

  /// Overall score clamped in 0..100.
  final int totalScore;

  /// Pillar 1 (0..40): Savings ratio.
  final int savingsScore;

  /// Pillar 2 (0..35): Budget compliance.
  final int budgetScore;

  /// Pillar 3 (0..25): Daily spending stability.
  final int stabilityScore;

  final String label;
  final String insight;
}

class FinancialHealthScoreCalculator {
  const FinancialHealthScoreCalculator._();

  static FinancialHealthScore calculate({
    required int totalIncome,
    required int totalExpense,
    required int totalBudgetLimit,
    required int totalBudgetSpent,
    required int overBudgetCount,
    required List<TransactionEntity> transactions,
  }) {
    final savingsScore = _computeSavingsScore(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
    );
    final budgetScore = _computeBudgetScore(
      totalLimit: totalBudgetLimit,
      totalSpent: totalBudgetSpent,
      overBudgetCount: overBudgetCount,
    );
    final stabilityScore = _computeStabilityScore(transactions);

    final total = (savingsScore + budgetScore + stabilityScore).clamp(0, 100);

    final String label;
    final String insight;
    if (total >= 80) {
      label = 'Sangat Sehat';
      insight = 'Ritme keuanganmu stabil & hemat. Pertahankan ya!';
    } else if (total >= 65) {
      label = 'Sehat';
      insight = 'Sudah bagus! Sedikit lagi bisa makin lega di akhir bulan.';
    } else if (total >= 45) {
      label = 'Cukup Stabil';
      insight = 'Lumayan terjaga. Cek kategori terbesar biar makin ringan.';
    } else {
      label = 'Butuh Pelukan';
      insight = 'Bulan ini agak padat ya. Pelan-pelan rapikan budget minggu depan.';
    }

    return FinancialHealthScore(
      totalScore: total,
      savingsScore: savingsScore,
      budgetScore: budgetScore,
      stabilityScore: stabilityScore,
      label: label,
      insight: insight,
    );
  }

  static int _computeSavingsScore({
    required int totalIncome,
    required int totalExpense,
  }) {
    if (totalIncome <= 0) {
      return totalExpense == 0 ? 20 : 8;
    }
    final savings = totalIncome - totalExpense;
    if (savings <= 0) {
      final deficitRatio = (totalExpense - totalIncome) / totalIncome;
      return (12 - (deficitRatio * 20).round()).clamp(0, 12);
    }
    final savingsRatio = savings / totalIncome;
    // Saving >= 30% earns full 40 points.
    final normalized = (savingsRatio / 0.30).clamp(0.0, 1.0);
    return (14 + (normalized * 26).round()).clamp(0, 40);
  }

  static int _computeBudgetScore({
    required int totalLimit,
    required int totalSpent,
    required int overBudgetCount,
  }) {
    if (totalLimit <= 0) {
      return 22;
    }
    final utilization = totalSpent / totalLimit;
    int score;
    if (utilization <= 0.85) {
      score = 35;
    } else if (utilization <= 1.0) {
      final excess = (utilization - 0.85) / 0.15;
      score = 35 - (excess * 8).round();
    } else {
      final overRatio = (utilization - 1.0).clamp(0.0, 1.0);
      score = 22 - (overRatio * 18).round();
    }
    score -= overBudgetCount * 3;
    return score.clamp(0, 35);
  }

  static int _computeStabilityScore(List<TransactionEntity> transactions) {
    final dailyTotals = <int, int>{};
    for (final tx in transactions) {
      if (!tx.nature.countsAsSpending || tx.type != TransactionKind.expense) {
        continue;
      }
      final dayKey = tx.occurredAt.year * 10000 +
          tx.occurredAt.month * 100 +
          tx.occurredAt.day;
      dailyTotals[dayKey] = (dailyTotals[dayKey] ?? 0) + tx.amount;
    }
    if (dailyTotals.length <= 2) {
      return 18;
    }
    final values = dailyTotals.values.toList();
    final sum = values.fold<int>(0, (a, b) => a + b);
    final mean = sum / values.length;
    if (mean <= 0) return 25;

    var varianceSum = 0.0;
    for (final v in values) {
      final diff = v - mean;
      varianceSum += diff * diff;
    }
    final stdDev = math.sqrt(varianceSum / values.length);
    final cv = stdDev / mean;

    // Lower CV means steadier daily spending.
    if (cv <= 0.5) return 25;
    if (cv <= 1.0) return 20;
    if (cv <= 1.5) return 15;
    if (cv <= 2.2) return 10;
    return 6;
  }
}
