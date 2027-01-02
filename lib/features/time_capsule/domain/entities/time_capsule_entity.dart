class TimeCapsuleEntity {
  const TimeCapsuleEntity({
    required this.id,
    required this.title,
    required this.message,
    this.targetAmount,
    required this.unlockAt,
    this.openedAt,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String message;
  final int? targetAmount;
  final DateTime unlockAt;
  final DateTime? openedAt;
  final DateTime createdAt;

  bool isUnlocked(DateTime now) {
    return !now.isBefore(unlockAt);
  }

  int daysRemaining(DateTime now) {
    final diff = unlockAt.difference(now);
    if (diff.isNegative || diff.inSeconds == 0) return 0;
    return (diff.inSeconds / 86400).ceil();
  }
}
