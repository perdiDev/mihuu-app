import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../data/datasources/budget_local_datasource.dart';
import '../../data/datasources/legacy_budget_prefs_migrator.dart';
import '../../data/repositories/budget_repository_impl.dart';
import '../../data/services/budget_alert_service.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/usecases/budget_math.dart';
import '../../domain/usecases/compute_adaptive_budget_recommendations_usecase.dart';
import '../../domain/usecases/compute_budget_summary_usecase.dart';
import '../../domain/usecases/save_budget_usecase.dart';

part 'budget_providers.g.dart';

@riverpod
BudgetRepository budgetRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return BudgetRepositoryImpl(BudgetLocalDataSource(db));
}

@riverpod
LegacyBudgetPrefsMigrator legacyBudgetPrefsMigrator(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  return LegacyBudgetPrefsMigrator(db: db, prefs: prefs);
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
ComputeAdaptiveBudgetRecommendationsUseCase
    computeAdaptiveBudgetRecommendationsUseCase(Ref ref) {
  return const ComputeAdaptiveBudgetRecommendationsUseCase();
}

@riverpod
AsyncValue<List<AdaptiveBudgetRecommendation>> adaptiveBudgetRecommendations(
  Ref ref,
) {
  final budgetsAsync = ref.watch(allBudgetsProvider);
  final categoriesAsync = ref.watch(
    categoriesByTypeProvider(TransactionKind.expense),
  );
  final now = localMidnight(DateTime.now());
  final start = DateTime(now.year, now.month - 3, 1);
  final end = DateTime(now.year, now.month + 1, 1);
  final txAsync = ref.watch(
    transactionsInRangeProvider(start: start, end: end),
  );

  if (budgetsAsync.isLoading ||
      categoriesAsync.isLoading ||
      txAsync.isLoading) {
    return const AsyncLoading();
  }
  if (budgetsAsync.hasError) {
    return AsyncError(budgetsAsync.error!, budgetsAsync.stackTrace!);
  }
  if (categoriesAsync.hasError) {
    return AsyncError(categoriesAsync.error!, categoriesAsync.stackTrace!);
  }
  if (txAsync.hasError) {
    return AsyncError(txAsync.error!, txAsync.stackTrace!);
  }

  final useCase = ref.watch(computeAdaptiveBudgetRecommendationsUseCaseProvider);
  return AsyncData(
    useCase(
      transactions: txAsync.requireValue,
      expenseCategories: categoriesAsync.requireValue,
      existingBudgets: budgetsAsync.requireValue,
      now: now,
    ),
  );
}

@riverpod
BudgetAlertService budgetAlertService(Ref ref) {
  return BudgetAlertService(
    budgetRepository: ref.watch(budgetRepositoryProvider),
    transactionRepository: ref.watch(transactionRepositoryProvider),
    notificationService: ref.watch(notificationServiceProvider),
    prefs: ref.watch(sharedPreferencesProvider),
    computeSummary: ref.watch(computeBudgetSummaryUseCaseProvider),
  );
}

@riverpod
Stream<List<BudgetEntity>> allBudgets(Ref ref) {
  final migrator = ref.watch(legacyBudgetPrefsMigratorProvider);
  final repository = ref.watch(budgetRepositoryProvider);
  return Stream.fromFuture(migrator.migrateIfNeeded()).asyncExpand(
    (_) => repository.watchAllBudgets(),
  );
}

@riverpod
Stream<BudgetEntity?> budgetById(Ref ref, int budgetId) {
  final migrator = ref.watch(legacyBudgetPrefsMigratorProvider);
  final repository = ref.watch(budgetRepositoryProvider);
  return Stream.fromFuture(migrator.migrateIfNeeded()).asyncExpand(
    (_) => repository.watchBudgetById(budgetId),
  );
}

@riverpod
AsyncValue<List<BudgetProgressItem>> evaluatedBudgets(Ref ref) {
  final budgetsAsync = ref.watch(allBudgetsProvider);
  final computeSummary = ref.watch(computeBudgetSummaryUseCaseProvider);

  if (budgetsAsync.isLoading) return const AsyncLoading();
  if (budgetsAsync.hasError) {
    return AsyncError(budgetsAsync.error!, budgetsAsync.stackTrace!);
  }

  final budgets = budgetsAsync.requireValue;
  if (budgets.isEmpty) return const AsyncData([]);

  final now = localMidnight(DateTime.now());
  DateTime? unionStart;
  DateTime? unionEnd;

  for (final budget in budgets) {
    final refDate = resolveReferenceDateForBudget(budget, now);
    final window = resolveBudgetWindow(budget, referenceDate: refDate);
    if (window.isEmpty) continue;
    if (unionStart == null || window.effectiveStart.isBefore(unionStart)) {
      unionStart = window.effectiveStart;
    }
    if (unionEnd == null || window.effectiveEnd.isAfter(unionEnd)) {
      unionEnd = window.effectiveEnd;
    }
  }

  if (unionStart == null || unionEnd == null || !unionEnd.isAfter(unionStart)) {
    return AsyncData(
      computeSummary.evaluateBudgets(
        budgets: budgets,
        transactions: const [],
        now: now,
      ),
    );
  }

  final transactionsAsync = ref.watch(
    transactionsInRangeProvider(start: unionStart, end: unionEnd),
  );

  if (transactionsAsync.isLoading) return const AsyncLoading();
  if (transactionsAsync.hasError) {
    return AsyncError(
      transactionsAsync.error!,
      transactionsAsync.stackTrace!,
    );
  }

  return AsyncData(
    computeSummary.evaluateBudgets(
      budgets: budgets,
      transactions: transactionsAsync.requireValue,
      now: now,
    ),
  );
}

@riverpod
AsyncValue<BudgetProgressItem?> budgetDetailProgress(
  Ref ref, {
  required int budgetId,
  required int periodOffset,
}) {
  final budgetAsync = ref.watch(budgetByIdProvider(budgetId));
  final computeSummary = ref.watch(computeBudgetSummaryUseCaseProvider);

  if (budgetAsync.isLoading) return const AsyncLoading();
  if (budgetAsync.hasError) {
    return AsyncError(budgetAsync.error!, budgetAsync.stackTrace!);
  }

  final budget = budgetAsync.requireValue;
  if (budget == null) return const AsyncData(null);

  final now = localMidnight(DateTime.now());
  final refDate = resolveReferenceDateForBudget(budget, now);
  final window = resolveBudgetWindow(
    budget,
    referenceDate: refDate,
    periodOffset: periodOffset,
  );

  if (window.isEmpty) {
    return AsyncData(
      computeSummary.evaluateSingleBudget(
        budget: budget,
        transactions: const [],
        referenceDate: refDate,
        periodOffset: periodOffset,
        now: now,
      ),
    );
  }

  final transactionsAsync = ref.watch(
    transactionsInRangeProvider(
      start: window.effectiveStart,
      end: window.effectiveEnd,
    ),
  );

  if (transactionsAsync.isLoading) return const AsyncLoading();
  if (transactionsAsync.hasError) {
    return AsyncError(
      transactionsAsync.error!,
      transactionsAsync.stackTrace!,
    );
  }

  return AsyncData(
    computeSummary.evaluateSingleBudget(
      budget: budget,
      transactions: transactionsAsync.requireValue,
      referenceDate: refDate,
      periodOffset: periodOffset,
      now: now,
    ),
  );
}

@riverpod
AsyncValue<BudgetSummary> analyticsBudgetSummary(
  Ref ref, {
  required int year,
  required int month,
}) {
  final budgetsAsync = ref.watch(allBudgetsProvider);
  final computeSummary = ref.watch(computeBudgetSummaryUseCaseProvider);

  if (budgetsAsync.isLoading) return const AsyncLoading();
  if (budgetsAsync.hasError) {
    return AsyncError(budgetsAsync.error!, budgetsAsync.stackTrace!);
  }

  final budgets = budgetsAsync.requireValue;
  final now = localMidnight(DateTime.now());
  var unionStart = DateTime(year, month, 1);
  var unionEnd = DateTime(year, month + 1, 1);

  for (final budget in budgets) {
    final refDate = resolveReferenceDateForBudget(budget, now);
    final window = resolveBudgetWindow(budget, referenceDate: refDate);
    if (window.isEmpty) continue;
    if (window.effectiveStart.isBefore(unionStart)) {
      unionStart = window.effectiveStart;
    }
    if (window.effectiveEnd.isAfter(unionEnd)) {
      unionEnd = window.effectiveEnd;
    }
  }

  final transactionsAsync = ref.watch(
    transactionsInRangeProvider(start: unionStart, end: unionEnd),
  );

  if (transactionsAsync.isLoading) return const AsyncLoading();
  if (transactionsAsync.hasError) {
    return AsyncError(
      transactionsAsync.error!,
      transactionsAsync.stackTrace!,
    );
  }

  return AsyncData(
    computeSummary.computeMonthlyAnalyticsSummary(
      budgets: budgets,
      transactions: transactionsAsync.requireValue,
      year: year,
      month: month,
      now: now,
    ),
  );
}
