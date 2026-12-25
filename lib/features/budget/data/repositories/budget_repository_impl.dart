import '../../../../core/database/app_database.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_local_datasource.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  const BudgetRepositoryImpl(this._localDataSource);

  final BudgetLocalDataSource _localDataSource;

  @override
  Stream<List<BudgetEntity>> watchAllBudgets() {
    return _localDataSource
        .watchAllBudgets()
        .map((rows) => rows.map(_mapToEntity).toList(growable: false));
  }

  @override
  Future<List<BudgetEntity>> getAllBudgetsOnce() async {
    final rows = await _localDataSource.getAllBudgetsOnce();
    return rows.map(_mapToEntity).toList(growable: false);
  }

  @override
  Stream<BudgetEntity?> watchBudgetById(int id) {
    return _localDataSource
        .watchBudgetById(id)
        .map((row) => row == null ? null : _mapToEntity(row));
  }

  @override
  Future<int> createBudget(BudgetDraft draft) async {
    try {
      return await _localDataSource.createBudget(draft);
    } on Exception {
      throw const BudgetFailure('Gagal menyimpan budget. Coba lagi ya.');
    }
  }

  @override
  Future<void> updateBudget({
    required int id,
    required BudgetDraft draft,
  }) async {
    try {
      await _localDataSource.updateBudget(id: id, draft: draft);
    } on Exception {
      throw const BudgetFailure('Gagal memperbarui budget. Coba lagi ya.');
    }
  }

  @override
  Future<void> setBudgetActive({
    required int id,
    required bool isActive,
  }) async {
    try {
      await _localDataSource.setBudgetActive(id: id, isActive: isActive);
    } on Exception {
      throw const BudgetFailure('Gagal mengubah status budget. Coba lagi ya.');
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

  BudgetEntity _mapToEntity(BudgetWithCategoriesRow row) {
    final budget = row.budget;
    final categories = row.categories
        .map(
          (category) => CategoryEntity(
            id: category.id,
            name: category.name,
            type: category.type == TransactionType.income
                ? TransactionKind.income
                : TransactionKind.expense,
            iconKey: category.iconKey,
            colorHex: category.colorHex,
            isDefault: category.isDefault,
          ),
        )
        .toList(growable: false);

    return BudgetEntity(
      id: budget.id,
      title: budget.title,
      note: budget.note,
      iconKey: budget.iconKey,
      colorHex: budget.colorHex,
      periodKind: BudgetPeriodKind.fromKey(budget.periodKind),
      inputAmount: budget.inputAmount,
      customDays: budget.customDays,
      year: budget.year,
      month: budget.month,
      startDate: budget.startDate?.toLocal(),
      endDate: budget.endDate?.toLocal(),
      limitAmount: budget.limitAmount,
      isActive: budget.isActive,
      alertEnabled: budget.alertEnabled,
      alertThresholdPercent: budget.alertThresholdPercent,
      categories: categories,
      createdAt: budget.createdAt.toLocal(),
      updatedAt: budget.updatedAt.toLocal(),
    );
  }
}
