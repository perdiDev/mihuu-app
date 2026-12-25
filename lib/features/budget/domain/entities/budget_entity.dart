import '../../../transactions/domain/entities/category_entity.dart';

enum BudgetPeriodKind {
  daily('daily'),
  weekly('weekly'),
  monthly('monthly'),
  yearly('yearly'),
  customDays('custom_days'),
  range('range');

  const BudgetPeriodKind(this.key);

  final String key;

  static BudgetPeriodKind fromKey(String? key) {
    for (final value in values) {
      if (value.key == key) return value;
    }
    return BudgetPeriodKind.monthly;
  }
}

enum BudgetLifecycleStatus {
  active,
  upcoming,
  ended,
  paused,
}

class BudgetWindow {
  const BudgetWindow({
    required this.start,
    required this.end,
    required this.effectiveStart,
    required this.effectiveEnd,
    required this.periodKey,
  });

  /// Natural cycle boundaries in local midnight, half-open `[start, end)`.
  final DateTime start;
  final DateTime end;

  /// Cycle boundaries clamped to the budget's optional validity window.
  final DateTime effectiveStart;
  final DateTime effectiveEnd;

  /// Stable period identifier used for alert deduplication.
  final String periodKey;

  DateTime get inclusiveEnd =>
      DateTime(effectiveEnd.year, effectiveEnd.month, effectiveEnd.day - 1);

  bool get isEmpty => !effectiveEnd.isAfter(effectiveStart);
}

class BudgetEntity {
  const BudgetEntity({
    required this.id,
    required this.title,
    this.note,
    required this.iconKey,
    this.colorHex,
    required this.periodKind,
    required this.inputAmount,
    this.customDays,
    this.year,
    this.month,
    this.startDate,
    this.endDate,
    required this.limitAmount,
    this.isActive = true,
    this.alertEnabled = true,
    this.alertThresholdPercent = 80,
    required this.categories,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String title;
  final String? note;
  final String iconKey;
  final int? colorHex;
  final BudgetPeriodKind periodKind;
  final int inputAmount;
  final int? customDays;
  final int? year;
  final int? month;
  final DateTime? startDate;
  final DateTime? endDate;
  final int limitAmount;
  final bool isActive;
  final bool alertEnabled;
  final int alertThresholdPercent;
  final List<CategoryEntity> categories;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isRange => periodKind == BudgetPeriodKind.range;

  Set<int> get categoryIds => categories.map((c) => c.id).toSet();

  DateTime? get inclusiveEndDate {
    final end = endDate;
    if (end == null) return null;
    return DateTime(end.year, end.month, end.day - 1);
  }
}

class BudgetProgressItem {
  const BudgetProgressItem({
    required this.budget,
    required this.window,
    required this.status,
    required this.spentAmount,
    required this.remainingAmount,
    required this.usagePercent,
    required this.isOverBudget,
  });

  final BudgetEntity budget;
  final BudgetWindow window;
  final BudgetLifecycleStatus status;
  final int spentAmount;
  final int remainingAmount;
  final int usagePercent;
  final bool isOverBudget;

  bool get isNearLimit =>
      !isOverBudget &&
      budget.alertEnabled &&
      usagePercent >= budget.alertThresholdPercent;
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
