import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/entities/analytics_period.dart';
import '../../domain/entities/dashboard_analytics.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/usecases/compute_dashboard_analytics_usecase.dart';
import '../../domain/usecases/compute_dashboard_summary_usecase.dart';

part 'dashboard_providers.g.dart';

@riverpod
ComputeDashboardSummaryUseCase computeDashboardSummaryUseCase(Ref ref) {
  return const ComputeDashboardSummaryUseCase();
}

@riverpod
ComputeDashboardAnalyticsUseCase computeDashboardAnalyticsUseCase(Ref ref) {
  return const ComputeDashboardAnalyticsUseCase();
}

@riverpod
class SelectedDashboardCard extends _$SelectedDashboardCard {
  @override
  int? build() => null;

  void select(int? cardId) {
    if (state == cardId) return;
    state = cardId;
  }

  void clear() {
    state = null;
  }
}

@riverpod
class SelectedAnalyticsCard extends _$SelectedAnalyticsCard {
  @override
  int? build() => null;

  void select(int? cardId) {
    if (state == cardId) return;
    state = cardId;
  }

  void clear() {
    state = null;
  }
}

@riverpod
class AnalyticsPeriodFilter extends _$AnalyticsPeriodFilter {
  @override
  AnalyticsPeriod build() {
    final now = DateTime.now();
    return AnalyticsPeriod.month(DateTime(now.year, now.month));
  }

  void setPeriod(AnalyticsPeriod period) {
    state = period;
  }

  void previous() {
    if (!state.canStep) return;
    state = state.previous();
  }

  void next() {
    if (!state.canStep) return;
    state = state.next();
  }

  void resetToCurrentMonth() {
    final now = DateTime.now();
    state = AnalyticsPeriod.month(DateTime(now.year, now.month));
  }
}

@riverpod
AsyncValue<DashboardSummary> currentMonthDashboardSummary(Ref ref) {
  final now = DateTime.now();
  final transactionsAsync = ref.watch(
    monthlyTransactionsProvider(year: now.year, month: now.month),
  );
  final computeSummary = ref.watch(computeDashboardSummaryUseCaseProvider);

  return transactionsAsync.whenData(computeSummary.call);
}

@riverpod
AsyncValue<DashboardAnalytics> monthlyDashboardAnalytics(
  Ref ref, {
  required int year,
  required int month,
}) {
  final transactionsAsync = ref.watch(
    monthlyTransactionsProvider(year: year, month: month),
  );
  final computeAnalytics = ref.watch(computeDashboardAnalyticsUseCaseProvider);

  return transactionsAsync.whenData(computeAnalytics.call);
}

@riverpod
AsyncValue<List<TransactionEntity>> dashboardFilteredTransactions(Ref ref) {
  final period = ref.watch(analyticsPeriodFilterProvider);
  final selectedCardId = ref.watch(selectedAnalyticsCardProvider);
  final start = period.startDate();
  final end = period.endExclusive();

  final transactionsAsync = ref.watch(
    transactionsInRangeProvider(start: start, end: end),
  );

  return transactionsAsync.whenData((transactions) {
    if (selectedCardId == null) return transactions;
    return transactions
        .where((tx) => tx.cardId == selectedCardId)
        .toList(growable: false);
  });
}

@riverpod
AsyncValue<DashboardAnalytics> dashboardFilteredAnalytics(Ref ref) {
  final transactionsAsync = ref.watch(dashboardFilteredTransactionsProvider);
  final computeAnalytics = ref.watch(computeDashboardAnalyticsUseCaseProvider);

  return transactionsAsync.whenData(computeAnalytics.call);
}
