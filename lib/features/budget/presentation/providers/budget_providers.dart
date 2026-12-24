import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/app_database.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../data/datasources/budget_local_datasource.dart';
import '../../data/repositories/budget_repository_impl.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/usecases/compute_budget_summary_usecase.dart';
import '../../domain/usecases/save_budget_usecase.dart';

part 'budget_providers.g.dart';

@riverpod
BudgetRepository budgetRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return BudgetRepositoryImpl(BudgetLocalDataSource(db));
}

@riverpod
SaveBudgetUseCase saveBudgetUseCase(Ref ref) {
  final repository = ref.watch(budgetRepositoryProvider);
  return SaveBudgetUseCase(repository);
}

@riverpod
ComputeBudgetSummaryUseCase computeBudgetSummaryUseCase(Ref ref) {
  return const ComputeBudgetSummaryUseCase();
}

@riverpod
Stream<List<BudgetEntity>> monthlyBudgets(
  Ref ref, {
  required int year,
  required int month,
}) {
  final repository = ref.watch(budgetRepositoryProvider);
  return repository.watchBudgetsByMonth(year: year, month: month);
}

@riverpod
AsyncValue<BudgetSummary> monthlyBudgetSummary(
  Ref ref, {
  required int year,
  required int month,
}) {
  final budgetsAsync = ref.watch(
    monthlyBudgetsProvider(year: year, month: month),
  );
  final transactionsAsync = ref.watch(
    monthlyTransactionsProvider(year: year, month: month),
  );
  final computeSummary = ref.watch(computeBudgetSummaryUseCaseProvider);

  if (budgetsAsync.isLoading || transactionsAsync.isLoading) {
    return const AsyncLoading();
  }
  if (budgetsAsync.hasError) {
    return AsyncError(budgetsAsync.error!, budgetsAsync.stackTrace!);
  }
  if (transactionsAsync.hasError) {
    return AsyncError(
      transactionsAsync.error!,
      transactionsAsync.stackTrace!,
    );
  }

  return AsyncData(
    computeSummary(
      budgets: budgetsAsync.requireValue,
      transactions: transactionsAsync.requireValue,
    ),
  );
}
