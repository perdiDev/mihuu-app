class CategoryExpenseBreakdown {
  const CategoryExpenseBreakdown({
    required this.categoryId,
    required this.categoryName,
    required this.categoryIconKey,
    required this.categoryColorHex,
    required this.totalAmount,
    required this.transactionCount,
    required this.sharePercent,
  });

  final int categoryId;
  final String categoryName;
  final String? categoryIconKey;
  final int? categoryColorHex;
  final int totalAmount;
  final int transactionCount;
  final int sharePercent;
}

class DashboardAnalytics {
  const DashboardAnalytics({
    required this.totalIncome,
    required this.totalExpense,
    required this.netBalance,
    required this.incomeCount,
    required this.expenseCount,
    required this.expenseBreakdown,
    this.incomeBreakdown = const [],
  });

  final int totalIncome;
  final int totalExpense;
  final int netBalance;
  final int incomeCount;
  final int expenseCount;
  final List<CategoryExpenseBreakdown> expenseBreakdown;
  final List<CategoryExpenseBreakdown> incomeBreakdown;

  int get totalCount => incomeCount + expenseCount;

  CategoryExpenseBreakdown? get topExpenseCategory =>
      expenseBreakdown.isEmpty ? null : expenseBreakdown.first;

  CategoryExpenseBreakdown? get topIncomeCategory =>
      incomeBreakdown.isEmpty ? null : incomeBreakdown.first;
}
