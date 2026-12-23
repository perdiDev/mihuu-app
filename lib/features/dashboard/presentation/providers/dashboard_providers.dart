import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/usecases/compute_dashboard_summary_usecase.dart';

part 'dashboard_providers.g.dart';

@riverpod
ComputeDashboardSummaryUseCase computeDashboardSummaryUseCase(Ref ref) {
  return const ComputeDashboardSummaryUseCase();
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
