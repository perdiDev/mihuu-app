import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/app_database.dart';
import '../../data/datasources/transaction_local_datasource.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/usecases/save_transaction_usecase.dart';

part 'transaction_providers.g.dart';

@riverpod
TransactionRepository transactionRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return TransactionRepositoryImpl(TransactionLocalDataSource(db));
}

@riverpod
SaveTransactionUseCase saveTransactionUseCase(Ref ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return SaveTransactionUseCase(repository);
}

@riverpod
class SelectedMonth extends _$SelectedMonth {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void previousMonth() {
    state = DateTime(state.year, state.month - 1);
  }

  void nextMonth() {
    state = DateTime(state.year, state.month + 1);
  }
}

@riverpod
Stream<List<TransactionEntity>> monthlyTransactions(
  Ref ref, {
  required int year,
  required int month,
}) {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.watchTransactionsByMonth(year: year, month: month);
}

@riverpod
Stream<List<CategoryEntity>> categoriesByType(Ref ref, TransactionKind type) {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.watchCategoriesByType(type);
}
