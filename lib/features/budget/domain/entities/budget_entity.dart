import '../../../transactions/domain/entities/category_entity.dart';

class BudgetEntity {
  const BudgetEntity({
    required this.id,
    required this.categoryId,
    required this.category,
    required this.year,
    required this.month,
    required this.limitAmount,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int categoryId;
  final CategoryEntity category;
  final int year;
  final int month;
  final int limitAmount;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class BudgetProgressItem {
  const BudgetProgressItem({
    required this.budget,
    required this.spentAmount,
    required this.remainingAmount,
    required this.usagePercent,
    required this.isOverBudget,
  });

  final BudgetEntity budget;
  final int spentAmount;
  final int remainingAmount;
  final int usagePercent;
  final bool isOverBudget;
}

class BudgetSummary {
  const BudgetSummary({
    required this.totalLimit,
    required this.totalSpent,
    required this.totalRemaining,
    required this.overallPercent,
    required this.overBudgetCount,
    required this.items,
  });

  final int totalLimit;
  final int totalSpent;
  final int totalRemaining;
  final int overallPercent;
  final int overBudgetCount;
  final List<BudgetProgressItem> items;

  bool get isOverBudget => totalSpent > totalLimit && totalLimit > 0;
}
