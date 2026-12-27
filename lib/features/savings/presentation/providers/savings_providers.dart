import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../data/datasources/savings_local_datasource.dart';
import '../../data/repositories/savings_repository_impl.dart';
import '../../domain/entities/savings_entry_entity.dart';
import '../../domain/entities/savings_goal_entity.dart';
import '../../domain/repositories/savings_repository.dart';

final savingsLocalDataSourceProvider = Provider<SavingsLocalDataSource>((ref) {
  return SavingsLocalDataSource(ref.watch(appDatabaseProvider));
});

final savingsRepositoryProvider = Provider<SavingsRepository>((ref) {
  return SavingsRepositoryImpl(ref.watch(savingsLocalDataSourceProvider));
});

final savingsGoalsProvider = StreamProvider<List<SavingsGoalEntity>>((ref) {
  return ref.watch(savingsRepositoryProvider).watchGoals();
});

final savingsEntriesProvider =
    StreamProvider.family<List<SavingsEntryEntity>, int>((ref, goalId) {
  return ref.watch(savingsRepositoryProvider).watchEntries(goalId);
});
