import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../entities/budget_entity.dart';

/// Computes integer-safe monthly budget progress and overall utilization.
class ComputeBudgetSummaryUseCase {
  const ComputeBudgetSummaryUseCase();

  static int computePercent({required int spent, required int limit}) {
    if (limit <= 0 || spent <= 0) return 0;
    return (spent * 100 + limit ~/ 2) ~/ limit;
  }

  BudgetSummary call({
    required List<BudgetEntity> budgets,
    required List<TransactionEntity> transactions,
  }) {
    final spentByCategory = <int, int>{};
    for (final tx in transactions) {
      if (tx.type != TransactionKind.expense) continue;
      spentByCategory[tx.categoryId] =
          (spentByCategory[tx.categoryId] ?? 0) + tx.amount;
    }

    var totalLimit = 0;
    var totalSpent = 0;
    var overBudgetCount = 0;
    final items = <BudgetProgressItem>[];

    for (final budget in budgets) {
      final spent = spentByCategory[budget.categoryId] ?? 0;
      final remaining = budget.limitAmount - spent;
      final percent = computePercent(spent: spent, limit: budget.limitAmount);
      final isOver = spent > budget.limitAmount;

      totalLimit += budget.limitAmount;
      totalSpent += spent;
      if (isOver) overBudgetCount++;

      items.add(
        BudgetProgressItem(
          budget: budget,
          spentAmount: spent,
          remainingAmount: remaining,
          usagePercent: percent,
          isOverBudget: isOver,
        ),
      );
    }

    items.sort((a, b) {
      final percentCompare = b.usagePercent.compareTo(a.usagePercent);
      if (percentCompare != 0) return percentCompare;
      return a.budget.category.name.compareTo(b.budget.category.name);
    });

    return BudgetSummary(
      totalLimit: totalLimit,
      totalSpent: totalSpent,
      totalRemaining: totalLimit - totalSpent,
      overallPercent: computePercent(spent: totalSpent, limit: totalLimit),
      overBudgetCount: overBudgetCount,
      items: items,
    );
  }
}
