import '../entities/streak_badge_summary.dart';

class TransactionActivityPoint {
  const TransactionActivityPoint({
    required this.occurredAt,
    required this.amount,
    required this.isIncome,
    required this.hasReceiptImage,
  });

  final DateTime occurredAt;
  final int amount;
  final bool isIncome;
  final bool hasReceiptImage;
}

/// Pure Dart calculator for logging streaks and cute Indonesian badges.
class ComputeStreakAndBadgesUseCase {
  const ComputeStreakAndBadgesUseCase();

  StreakBadgeSummary call({
    required List<TransactionActivityPoint> activities,
    required int savingsGoalsWithProgress,
    required int completedSavingsGoals,
    DateTime? today,
  }) {
    final now = today ?? DateTime.now();
    final todayDay = DateTime(now.year, now.month, now.day);

    final uniqueDays = <DateTime>{};
    var receiptCount = 0;
    var monthIncome = 0;
    var monthExpense = 0;
    var monthTxCount = 0;

    for (final item in activities) {
      final local = item.occurredAt.toLocal();
      uniqueDays.add(DateTime(local.year, local.month, local.day));
      if (item.hasReceiptImage) receiptCount++;
      if (local.year == now.year && local.month == now.month) {
        monthTxCount++;
        if (item.isIncome) {
          monthIncome += item.amount;
        } else {
          monthExpense += item.amount;
        }
      }
    }

    final currentStreak = _computeCurrentStreak(uniqueDays, todayDay);
    final longestStreak = _computeLongestStreak(uniqueDays);

    final badges = <MihuuBadge>[
      MihuuBadge(
        id: 'first_step',
        title: 'Langkah Pertama',
        description: 'Catat transaksi pertamamu di Mihuu.',
        iconKey: 'sparkles',
        unlocked: activities.isNotEmpty,
      ),
      MihuuBadge(
        id: 'streak_7',
        title: 'Anti Lupa Catat 7 Hari',
        description: 'Rajin mencatat selama 7 hari berturut-turut.',
        iconKey: 'flame',
        unlocked: longestStreak >= 7,
      ),
      MihuuBadge(
        id: 'streak_30',
        title: 'Konsisten 30 Hari',
        description: 'Luar biasa! 30 hari berturut-turut tanpa bolong.',
        iconKey: 'trophy',
        unlocked: longestStreak >= 30,
      ),
      MihuuBadge(
        id: 'receipt_hunter',
        title: 'Pemburu Struk',
        description: 'Lampirkan foto struk pada 5 transaksi.',
        iconKey: 'receipt',
        unlocked: receiptCount >= 5,
      ),
      MihuuBadge(
        id: 'saving_queen',
        title: 'Ratu Hemat',
        description: 'Pengeluaran bulan ini tidak melebihi pemasukan (min. 5 catatan).',
        iconKey: 'award',
        unlocked: monthTxCount >= 5 && monthIncome > 0 && monthExpense <= monthIncome,
      ),
      MihuuBadge(
        id: 'goal_chaser',
        title: 'Pejuang Target',
        description: 'Mulai menabung di celengan atau tuntaskan 1 target.',
        iconKey: 'piggy_bank',
        unlocked: completedSavingsGoals >= 1 || savingsGoalsWithProgress >= 1,
      ),
    ];

    return StreakBadgeSummary(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      totalTransactions: activities.length,
      receiptCount: receiptCount,
      badges: badges,
    );
  }

  int _computeCurrentStreak(Set<DateTime> days, DateTime today) {
    if (days.isEmpty) return 0;
    var cursor = today;
    if (!days.contains(cursor)) {
      final yesterday = DateTime(today.year, today.month, today.day - 1);
      if (!days.contains(yesterday)) return 0;
      cursor = yesterday;
    }
    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  int _computeLongestStreak(Set<DateTime> days) {
    if (days.isEmpty) return 0;
    final sorted = days.toList()..sort();
    var best = 1;
    var current = 1;
    for (var i = 1; i < sorted.length; i++) {
      final prev = sorted[i - 1];
      final expectedNext = DateTime(prev.year, prev.month, prev.day + 1);
      if (sorted[i] == expectedNext) {
        current++;
        if (current > best) best = current;
      } else {
        current = 1;
      }
    }
    return best;
  }
}
