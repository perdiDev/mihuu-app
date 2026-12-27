import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../entities/dashboard_summary.dart';

class ComputeDashboardSummaryUseCase {
  const ComputeDashboardSummaryUseCase({this.maxRecentCount = 5});

  final int maxRecentCount;

  DashboardSummary call(List<TransactionEntity> transactions) {
    var totalIncome = 0;
    var totalExpense = 0;

    for (final transaction in transactions) {
      if (!transaction.nature.countsAsSpending &&
          !transaction.nature.countsAsIncome) {
        continue;
      }
      if (transaction.type == TransactionKind.income) {
        totalIncome += transaction.amount;
      } else {
        totalExpense += transaction.amount;
      }
    }

    final sorted = List<TransactionEntity>.of(transactions)
      ..sort((a, b) {
        final dateCompare = b.occurredAt.compareTo(a.occurredAt);
        if (dateCompare != 0) return dateCompare;
        return b.createdAt.compareTo(a.createdAt);
      });

    return DashboardSummary(
      balance: totalIncome - totalExpense,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      recentTransactions: sorted.take(maxRecentCount).toList(growable: false),
    );
  }
}
