import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../transactions/presentation/providers/transaction_providers.dart';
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
