import '../entities/budget_entity.dart';

class BudgetFailure implements Exception {
  const BudgetFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class BudgetDraft {
  const BudgetDraft({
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
    required this.categoryIds,
  });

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
  final List<int> categoryIds;
}

abstract interface class BudgetRepository {
  Stream<List<BudgetEntity>> watchAllBudgets();

  Future<List<BudgetEntity>> getAllBudgetsOnce();

  Stream<BudgetEntity?> watchBudgetById(int id);

  Future<int> createBudget(BudgetDraft draft);

  Future<void> updateBudget({
    required int id,
    required BudgetDraft draft,
  });

  Future<void> setBudgetActive({
    required int id,
    required bool isActive,
  });

  Future<void> deleteBudget(int id);
}
