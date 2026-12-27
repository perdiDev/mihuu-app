import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../entities/budget_entity.dart';
import 'budget_math.dart';

/// Computes integer-safe budget progress per budget's native period window.
class ComputeBudgetSummaryUseCase {
  const ComputeBudgetSummaryUseCase();

  static int computePercent({required int spent, required int limit}) {
    if (limit <= 0 || spent <= 0) return 0;
    return (spent * 100 + limit ~/ 2) ~/ limit;
  }

  BudgetProgressItem evaluateSingleBudget({
    required BudgetEntity budget,
    required List<TransactionEntity> transactions,
    required DateTime referenceDate,
    int periodOffset = 0,
    DateTime? now,
  }) {
    final effectiveNow = now ?? referenceDate;
    final status = evaluateBudgetStatus(budget, effectiveNow);
    final window = resolveBudgetWindow(
      budget,
      referenceDate: referenceDate,
      periodOffset: periodOffset,
    );
    final catIds = budget.categoryIds;

    var spent = 0;
    if (!window.isEmpty) {
      for (final tx in transactions) {
        if (!isTransactionInWindow(
          tx,
          window.effectiveStart,
          window.effectiveEnd,
        )) {
          continue;
        }
        spent += computeTransactionExpensePortion(tx, catIds);
      }
    }

    final remaining = budget.limitAmount - spent;
    final percent = computePercent(spent: spent, limit: budget.limitAmount);
    final isOver = spent > budget.limitAmount;

    return BudgetProgressItem(
      budget: budget,
      window: window,
      status: status,
      spentAmount: spent,
      remainingAmount: remaining,
      usagePercent: percent,
      isOverBudget: isOver,
    );
  }

  List<BudgetProgressItem> evaluateBudgets({
    required List<BudgetEntity> budgets,
    required List<TransactionEntity> transactions,
    required DateTime now,
  }) {
    if (budgets.isEmpty) return const [];
    final items = <BudgetProgressItem>[];
    for (final budget in budgets) {
      final refDate = resolveReferenceDateForBudget(budget, now);
      items.add(
        evaluateSingleBudget(
          budget: budget,
          transactions: transactions,
          referenceDate: refDate,
          now: now,
        ),
      );
    }
    return items;
  }

  /// Computes analytics summary for a specific calendar month:
  /// - `totalLimit` / `totalSpent` / `totalRemaining` / `overallPercent`:
  ///   ONLY active monthly budgets overlapping that month.
  /// - `overBudgetCount`: ALL currently active budgets (any period kind)
  ///   that are over limit in their active window at [now].
  BudgetSummary computeMonthlyAnalyticsSummary({
    required List<BudgetEntity> budgets,
    required List<TransactionEntity> transactions,
    required int year,
    required int month,
    required DateTime now,
  }) {
    if (budgets.isEmpty) {
      return const BudgetSummary(
        totalLimit: 0,
        totalSpent: 0,
        totalRemaining: 0,
        overallPercent: 0,
        overBudgetCount: 0,
        items: [],
      );
    }

    final evaluatedAll = evaluateBudgets(
      budgets: budgets,
      transactions: transactions,
      now: now,
    );
    final overBudgetCount = evaluatedAll
        .where(
          (item) =>
              item.status == BudgetLifecycleStatus.active && item.isOverBudget,
        )
        .length;

    final monthStart = DateTime(year, month, 1);
    final monthEnd = DateTime(year, month + 1, 1);
    final monthlyItems = <BudgetProgressItem>[];
    final windows = <({Set<int> categoryIds, DateTime start, DateTime end})>[];
    var totalLimit = 0;

    for (final budget in budgets) {
      if (!budget.isActive || budget.periodKind != BudgetPeriodKind.monthly) {
        continue;
      }
      final window = resolveBudgetWindow(budget, referenceDate: monthStart);
      if (window.isEmpty) continue;
      if (!window.effectiveStart.isBefore(monthEnd) ||
          !window.effectiveEnd.isAfter(monthStart)) {
        continue;
      }

      final item = evaluateSingleBudget(
        budget: budget,
        transactions: transactions,
        referenceDate: monthStart,
        now: now,
      );
      monthlyItems.add(item);
      totalLimit += budget.limitAmount;
      windows.add((
        categoryIds: budget.categoryIds,
        start: window.effectiveStart,
        end: window.effectiveEnd,
      ));
    }

    var totalSpent = 0;
    for (final tx in transactions) {
      if (tx.type != TransactionKind.expense || !tx.nature.affectsBudget) {
        continue;
      }
      if (tx.splits.isNotEmpty) {
        for (final split in tx.splits) {
          if (_isCoveredByAny(tx, split.categoryId, windows)) {
            totalSpent += split.amount;
          }
        }
      } else {
        if (_isCoveredByAny(tx, tx.categoryId, windows)) {
          totalSpent += tx.amount;
        }
      }
    }

    return BudgetSummary(
      totalLimit: totalLimit,
      totalSpent: totalSpent,
      totalRemaining: totalLimit - totalSpent,
      overallPercent: computePercent(spent: totalSpent, limit: totalLimit),
      overBudgetCount: overBudgetCount,
      items: monthlyItems,
    );
  }

  bool _isCoveredByAny(
    TransactionEntity tx,
    int categoryId,
    List<({Set<int> categoryIds, DateTime start, DateTime end})> windows,
  ) {
    for (final w in windows) {
      if (w.categoryIds.contains(categoryId) &&
          isTransactionInWindow(tx, w.start, w.end)) {
        return true;
      }
    }
    return false;
  }
}
