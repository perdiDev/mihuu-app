import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/app_database.dart';
import '../../data/datasources/transaction_image_datasource.dart';
import '../../data/datasources/transaction_local_datasource.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/transaction_filter.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/usecases/save_transaction_usecase.dart';

part 'transaction_providers.g.dart';

@riverpod
TransactionRepository transactionRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return TransactionRepositoryImpl(TransactionLocalDataSource(db));
}

@riverpod
TransactionImageDataSource transactionImageDataSource(Ref ref) {
  return const TransactionImageDataSource();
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

  void setMonth(DateTime month) {
    state = DateTime(month.year, month.month);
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

@riverpod
Stream<List<TransactionEntity>> trashTransactions(Ref ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.watchTrashTransactions();
}

@riverpod
Stream<List<TransactionEntity>> transactionsInRange(
  Ref ref, {
  required DateTime start,
  required DateTime end,
}) {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.watchTransactionsInRange(start: start, end: end);
}

@Riverpod(keepAlive: true)
class HistoryFilter extends _$HistoryFilter {
  @override
  TransactionFilter build() => TransactionFilter.empty;

  void setFilter(TransactionFilter filter) => state = filter;

  void setQuery(String query) => state = state.copyWith(query: query);

  void filterByCard(int cardId) {
    state = TransactionFilter(cardId: cardId);
  }

  void filterByTag(String tag) {
    final normalized = tag.trim().startsWith('#') ? tag.trim() : '#${tag.trim()}';
    state = TransactionFilter(query: normalized);
  }

  void clear() => state = TransactionFilter.empty;
}

@Riverpod(keepAlive: true)
class HistoryScrollOffset extends _$HistoryScrollOffset {
  @override
  double build() => 0;

  void update(double offset) {
    if (offset >= 0 && (offset - state).abs() > 1) {
      state = offset;
    }
  }
}
