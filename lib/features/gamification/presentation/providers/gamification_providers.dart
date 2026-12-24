import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/streak_badge_summary.dart';
import '../../domain/usecases/compute_streak_and_badges_usecase.dart';

final _streakUseCase = const ComputeStreakAndBadgesUseCase();

final streakBadgeSummaryProvider = StreamProvider<StreakBadgeSummary>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.transactions)..where((t) => t.deletedAt.isNull()))
      .watch()
      .asyncMap((txRows) async {
    final goals = await db.select(db.savingsGoals).get();
    final activities = txRows
        .map(
          (t) => TransactionActivityPoint(
            occurredAt: t.occurredAt,
            amount: t.amount,
            isIncome: t.type == TransactionType.income,
            hasReceiptImage: t.imagePath != null && t.imagePath!.isNotEmpty,
          ),
        )
        .toList();
    final withProgress = goals.where((g) => g.currentAmount > 0).length;
    final completed = goals.where((g) => g.isCompleted).length;
    return _streakUseCase(
      activities: activities,
      savingsGoalsWithProgress: withProgress,
      completedSavingsGoals: completed,
    );
  });
});
