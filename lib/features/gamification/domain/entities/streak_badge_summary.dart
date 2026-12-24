class MihuuBadge {
  const MihuuBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.iconKey,
    required this.unlocked,
  });

  final String id;
  final String title;
  final String description;
  final String iconKey;
  final bool unlocked;
}

class StreakBadgeSummary {
  const StreakBadgeSummary({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalTransactions,
    required this.receiptCount,
    required this.badges,
  });

  final int currentStreak;
  final int longestStreak;
  final int totalTransactions;
  final int receiptCount;
  final List<MihuuBadge> badges;

  int get unlockedCount => badges.where((b) => b.unlocked).length;
}
