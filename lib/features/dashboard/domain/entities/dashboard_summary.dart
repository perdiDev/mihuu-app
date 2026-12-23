import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../transactions/domain/entities/transaction_entity.dart';

part 'dashboard_summary.freezed.dart';

@freezed
abstract class DashboardSummary with _$DashboardSummary {
  const factory DashboardSummary({
    required int balance,
    required int totalIncome,
    required int totalExpense,
    required List<TransactionEntity> recentTransactions,
  }) = _DashboardSummary;
}
