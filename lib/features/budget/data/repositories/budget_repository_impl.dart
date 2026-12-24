import '../../../../core/database/app_database.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_local_datasource.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  const BudgetRepositoryImpl(this._localDataSource);

  final BudgetLocalDataSource _localDataSource;

  @override
  Stream<List<BudgetEntity>> watchBudgetsByMonth({
    required int year,
    required int month,
  }) {
    return _localDataSource
        .watchBudgetsByMonth(year: year, month: month)
        .map((rows) => rows.map(_mapToEntity).toList(growable: false));
  }

  @override
  Future<int> saveBudget({
    required int categoryId,
    required int year,
    required int month,
    required int limitAmount,
  }) async {
    try {
      return await _localDataSource.upsertBudget(
        categoryId: categoryId,
        year: year,
        month: month,
        limitAmount: limitAmount,
      );
    } on Exception {
      throw const BudgetFailure('Gagal menyimpan budget. Coba lagi ya.');
    }
  }

  @override
  Future<void> deleteBudget(int id) async {
    try {
      await _localDataSource.deleteBudget(id);
    } on Exception {
      throw const BudgetFailure('Gagal menghapus budget. Coba lagi ya.');
    }
  }

  BudgetEntity _mapToEntity(BudgetWithCategoryRow row) {
    final category = row.category;
    final budget = row.budget;
    return BudgetEntity(
      id: budget.id,
      categoryId: budget.categoryId,
      category: CategoryEntity(
        id: category.id,
        name: category.name,
        type: category.type == TransactionType.income
            ? TransactionKind.income
            : TransactionKind.expense,
        iconKey: category.iconKey,
        colorHex: category.colorHex,
        isDefault: category.isDefault,
      ),
      year: budget.year,
      month: budget.month,
      limitAmount: budget.limitAmount,
      createdAt: budget.createdAt.toLocal(),
      updatedAt: budget.updatedAt.toLocal(),
    );
  }
}
