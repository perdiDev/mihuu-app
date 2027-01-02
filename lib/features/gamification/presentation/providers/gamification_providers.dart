import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/streak_badge_summary.dart';
import '../../domain/usecases/compute_streak_and_badges_usecase.dart';

final _streakUseCase = const ComputeStreakAndBadgesUseCase();

final streakBadgeSummaryProvider =
    StreamProvider<StreakBadgeSummary>((ref) async* {
  final db = ref.watch(appDatabaseProvider);

  Future<StreakBadgeSummary> compute() async {
    final txRows = await (db.select(db.transactions)
          ..where((t) => t.deletedAt.isNull()))
        .get();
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
  }

  yield await compute();
  await for (final _ in db.tableUpdates(
    TableUpdateQuery.onAllTables([db.transactions, db.savingsGoals]),
  )) {
    yield await compute();
  }
});
