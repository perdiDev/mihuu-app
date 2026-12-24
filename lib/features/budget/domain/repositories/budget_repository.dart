import '../entities/budget_entity.dart';

class BudgetFailure implements Exception {
  const BudgetFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class BudgetRepository {
  Stream<List<BudgetEntity>> watchBudgetsByMonth({
    required int year,
    required int month,
  });

  Future<int> saveBudget({
    required int categoryId,
    required int year,
    required int month,
    required int limitAmount,
  });

  Future<void> deleteBudget(int id);
}
