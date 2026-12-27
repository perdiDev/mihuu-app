class SavingsGoalEntity {
  const SavingsGoalEntity({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.iconKey,
    required this.colorHex,
    this.defaultCardId,
    this.targetDate,
    required this.isCompleted,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final int targetAmount;
  final int currentAmount;
  final String iconKey;
  final int colorHex;
  final int? defaultCardId;
  final DateTime? targetDate;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Integer-safe percentage (0..100). Never reports 100% until target is reached.
  int get progressPercent {
    if (targetAmount <= 0) return 0;
    if (currentAmount >= targetAmount) return 100;
    if (currentAmount <= 0) return 0;
    final pct = (currentAmount * 100) ~/ targetAmount;
    return pct.clamp(0, 99);
  }

  int get remainingAmount {
    final diff = targetAmount - currentAmount;
    return diff > 0 ? diff : 0;
  }

  /// Calendar days left until [targetDate] from [now] (local date comparison).
  /// Returns `null` when no target date is set.
  int? daysRemaining([DateTime? now]) {
    final deadline = targetDate;
    if (deadline == null) return null;
    final ref = (now ?? DateTime.now()).toLocal();
    final localDeadline = deadline.toLocal();
    final startDay = DateTime(ref.year, ref.month, ref.day);
    final endDay = DateTime(
      localDeadline.year,
      localDeadline.month,
      localDeadline.day,
    );
    return endDay.difference(startDay).inDays;
  }

  /// Ceiling integer Rupiah needed per day to finish by [targetDate].
  int? dailyTargetAmount([DateTime? now]) {
    final days = daysRemaining(now);
    if (days == null || remainingAmount <= 0 || isCompleted) return null;
    final effectiveDays = days <= 0 ? 1 : days;
    return (remainingAmount + effectiveDays - 1) ~/ effectiveDays;
  }

  /// Ceiling integer Rupiah needed per week to finish by [targetDate].
  int? weeklyTargetAmount([DateTime? now]) {
    final days = daysRemaining(now);
    if (days == null || remainingAmount <= 0 || isCompleted) return null;
    final effectiveWeeks = days <= 0 ? 1 : (days + 6) ~/ 7;
    return (remainingAmount + effectiveWeeks - 1) ~/ effectiveWeeks;
  }
}
