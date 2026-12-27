import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../data/repositories/recurring_repository.dart';
import '../../domain/entities/recurring_entity.dart';

final recurringRepositoryProvider = Provider<RecurringRepository>((ref) {
  return RecurringRepository(
    ref.watch(appDatabaseProvider),
    saveTransaction: ref.watch(saveTransactionUseCaseProvider),
  );
});

final recurringListProvider =
    StreamProvider<List<RecurringTransactionEntity>>((ref) {
  return ref.watch(recurringRepositoryProvider).watchAll();
});
