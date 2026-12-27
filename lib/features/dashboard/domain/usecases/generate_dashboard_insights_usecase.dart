import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../entities/dashboard_analytics.dart';
import 'compute_period_comparison_usecase.dart';

enum DashboardInsightTone { positive, neutral, warning }

class DashboardInsightItem {
  const DashboardInsightItem({
    required this.title,
    required this.body,
    required this.tone,
  });

  final String title;
  final String body;
  final DashboardInsightTone tone;
}

class WeekdayWeekendSummary {
  const WeekdayWeekendSummary({
    required this.weekdayExpense,
    required this.weekendExpense,
    required this.weekdayCount,
    required this.weekendCount,
  });

  final int weekdayExpense;
  final int weekendExpense;
  final int weekdayCount;
  final int weekendCount;

  int get totalExpense => weekdayExpense + weekendExpense;

  int get weekdaySharePercent =>
      totalExpense <= 0 ? 0 : (weekdayExpense * 100 + totalExpense ~/ 2) ~/ totalExpense;

  int get weekendSharePercent =>
      totalExpense <= 0 ? 0 : 100 - weekdaySharePercent;
}

class MerchantSummary {
  const MerchantSummary({
    required this.name,
    required this.totalAmount,
    required this.count,
  });

  final String name;
  final int totalAmount;
  final int count;
}

/// Pure-Dart rule-based insights, weekday/weekend split, and top merchants.
class GenerateDashboardInsightsUseCase {
  const GenerateDashboardInsightsUseCase();

  WeekdayWeekendSummary computeWeekdayWeekend(
    List<TransactionEntity> transactions,
  ) {
    var weekdayExpense = 0;
    var weekendExpense = 0;
    var weekdayCount = 0;
    var weekendCount = 0;

    for (final tx in transactions) {
      if (!tx.nature.countsAsSpending || tx.type != TransactionKind.expense) {
        continue;
      }
      final isWeekend = tx.occurredAt.weekday == DateTime.saturday ||
          tx.occurredAt.weekday == DateTime.sunday;
      if (isWeekend) {
        weekendExpense += tx.amount;
        weekendCount++;
      } else {
        weekdayExpense += tx.amount;
        weekdayCount++;
      }
    }

    return WeekdayWeekendSummary(
      weekdayExpense: weekdayExpense,
      weekendExpense: weekendExpense,
      weekdayCount: weekdayCount,
      weekendCount: weekendCount,
    );
  }

  List<MerchantSummary> computeTopMerchants(
    List<TransactionEntity> transactions, {
    int limit = 5,
  }) {
    final totals = <String, int>{};
    final counts = <String, int>{};
    final displayNames = <String, String>{};

    for (final tx in transactions) {
      if (!tx.nature.countsAsSpending || tx.type != TransactionKind.expense) {
        continue;
      }
      final rawTitle = tx.title.trim();
      if (rawTitle.isEmpty) continue;
      final key = rawTitle.toLowerCase();
      displayNames.putIfAbsent(key, () => rawTitle);
      totals[key] = (totals[key] ?? 0) + tx.amount;
      counts[key] = (counts[key] ?? 0) + 1;
    }

    final result = [
      for (final entry in totals.entries)
        MerchantSummary(
          name: displayNames[entry.key]!,
          totalAmount: entry.value,
          count: counts[entry.key]!,
        ),
    ]..sort((a, b) {
        final cmp = b.totalAmount.compareTo(a.totalAmount);
        if (cmp != 0) return cmp;
        return b.count.compareTo(a.count);
      });

    if (result.length <= limit) return result;
    return result.sublist(0, limit);
  }

  List<DashboardInsightItem> call({
    required DashboardAnalytics analytics,
    required List<TransactionEntity> transactions,
    PeriodComparisonResult? comparison,
  }) {
    final insights = <DashboardInsightItem>[];

    if (transactions.isEmpty) {
      return insights;
    }

    // 1. Period-over-period expense shift
    if (comparison != null && comparison.hasPreviousData) {
      final expPct = comparison.expensePercentChange;
      if (expPct != null && expPct.abs() >= 10) {
        if (expPct < 0) {
          insights.add(
            DashboardInsightItem(
              title: 'Pengeluaran turun ${expPct.abs()}%',
              body: 'Lebih hemat dibanding periode sebelumnya.',
              tone: DashboardInsightTone.positive,
            ),
          );
        } else {
          insights.add(
            DashboardInsightItem(
              title: 'Pengeluaran naik $expPct%',
              body: 'Cek kategori terbesar untuk melihat pemicunya.',
              tone: DashboardInsightTone.warning,
            ),
          );
        }
      }
    }

    // 2. Savings rate check
    if (analytics.totalIncome > 0) {
      final rate = (((analytics.totalIncome - analytics.totalExpense) * 100) +
              analytics.totalIncome ~/ 2) ~/
          analytics.totalIncome;
      if (rate >= 20) {
        insights.add(
          DashboardInsightItem(
            title: 'Rasio tabungan $rate%',
            body: 'Arus kas sehat — tetap pertahankan ritme ini.',
            tone: DashboardInsightTone.positive,
          ),
        );
      } else if (rate < 0) {
        insights.add(
          const DashboardInsightItem(
            title: 'Pengeluaran melebihi pemasukan',
            body: 'Pertimbangkan menahan belanja non-esensial.',
            tone: DashboardInsightTone.warning,
          ),
        );
      }
    }

    // 3. Dominant category
    final top = analytics.topExpenseCategory;
    if (top != null && top.sharePercent >= 40) {
      insights.add(
        DashboardInsightItem(
          title: '${top.categoryName} mendominasi (${top.sharePercent}%)',
          body: 'Hampir setengah pengeluaran ada di kategori ini.',
          tone: DashboardInsightTone.neutral,
        ),
      );
    }

    // 4. Weekend spike
    final ww = computeWeekdayWeekend(transactions);
    if (ww.totalExpense > 0 && ww.weekendSharePercent >= 45) {
      insights.add(
        DashboardInsightItem(
          title: 'Belanja akhir pekan tinggi (${ww.weekendSharePercent}%)',
          body: 'Sabtu & Minggu menyumbang porsi besar pengeluaran.',
          tone: DashboardInsightTone.neutral,
        ),
      );
    }

    // 5. Most frequent merchant
    final merchants = computeTopMerchants(transactions, limit: 1);
    if (merchants.isNotEmpty && merchants.first.count >= 3) {
      insights.add(
        DashboardInsightItem(
          title: '${merchants.first.name} (${merchants.first.count}x)',
          body: 'Transaksi paling sering berulang pada periode ini.',
          tone: DashboardInsightTone.neutral,
        ),
      );
    }

    return insights.take(4).toList(growable: false);
  }
}
