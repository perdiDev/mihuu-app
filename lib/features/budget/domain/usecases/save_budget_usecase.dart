import '../repositories/budget_repository.dart';

class SaveBudgetUseCase {
  const SaveBudgetUseCase(this._repository);

  final BudgetRepository _repository;

  Future<int> call({
    required int categoryId,
    required int year,
    required int month,
    required int limitAmount,
  }) {
    if (limitAmount <= 0) {
      throw const BudgetFailure('Batas budget harus lebih dari Rp0.');
    }
    if (month < 1 || month > 12) {
      throw const BudgetFailure('Bulan tidak valid.');
    }
    return _repository.saveBudget(
      categoryId: categoryId,
      year: year,
      month: month,
      limitAmount: limitAmount,
    );
  }
}
