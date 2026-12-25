import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/repositories/budget_repository.dart';

class BudgetWithCategoriesRow {
  const BudgetWithCategoriesRow({
    required this.budget,
    required this.categories,
  });

  final Budget budget;
  final List<Category> categories;
}

class BudgetLocalDataSource {
  const BudgetLocalDataSource(this._db);

  final AppDatabase _db;

  Stream<List<BudgetWithCategoriesRow>> watchAllBudgets() {
    final query = _db.select(_db.budgets).join([
      innerJoin(
        _db.budgetCategories,
        _db.budgetCategories.budgetId.equalsExp(_db.budgets.id),
      ),
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.budgetCategories.categoryId),
      ),
    ])
      ..orderBy([
        OrderingTerm.asc(_db.budgets.title),
        OrderingTerm.asc(_db.budgets.id),
        OrderingTerm.asc(_db.categories.name),
      ]);

    return query.watch().map(_groupRows);
  }

  Future<List<BudgetWithCategoriesRow>> getAllBudgetsOnce() async {
    final query = _db.select(_db.budgets).join([
      innerJoin(
        _db.budgetCategories,
        _db.budgetCategories.budgetId.equalsExp(_db.budgets.id),
      ),
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.budgetCategories.categoryId),
      ),
    ])
      ..orderBy([
        OrderingTerm.asc(_db.budgets.title),
        OrderingTerm.asc(_db.budgets.id),
        OrderingTerm.asc(_db.categories.name),
      ]);

    final rows = await query.get();
    return _groupRows(rows);
  }

  Stream<BudgetWithCategoriesRow?> watchBudgetById(int id) {
    final query = _db.select(_db.budgets).join([
      innerJoin(
        _db.budgetCategories,
        _db.budgetCategories.budgetId.equalsExp(_db.budgets.id),
      ),
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.budgetCategories.categoryId),
      ),
    ])
      ..where(_db.budgets.id.equals(id))
      ..orderBy([OrderingTerm.asc(_db.categories.name)]);

    return query.watch().map((rows) {
      final grouped = _groupRows(rows);
      return grouped.isEmpty ? null : grouped.first;
    });
  }

  Future<int> createBudget(BudgetDraft draft) async {
    final nowUtc = DateTime.now().toUtc();
    return _db.transaction(() async {
      final budgetId = await _insertBudgetRow(draft, nowUtc);
      await _replaceBudgetCategories(budgetId, draft.categoryIds);
      return budgetId;
    });
  }

  Future<void> updateBudget({
    required int id,
    required BudgetDraft draft,
  }) async {
    final nowUtc = DateTime.now().toUtc();
    await _db.transaction(() async {
      await (_db.update(_db.budgets)..where((t) => t.id.equals(id))).write(
        BudgetsCompanion(
          title: Value(draft.title),
          note: Value(draft.note),
          iconKey: Value(draft.iconKey),
          colorHex: Value(draft.colorHex),
          periodKind: Value(draft.periodKind.key),
          inputAmount: Value(draft.inputAmount),
          customDays: Value(draft.customDays),
          year: Value(draft.year),
          month: Value(draft.month),
          startDate: Value(draft.startDate?.toUtc()),
          endDate: Value(draft.endDate?.toUtc()),
          limitAmount: Value(draft.limitAmount),
          isActive: Value(draft.isActive),
          alertEnabled: Value(draft.alertEnabled),
          alertThresholdPercent: Value(draft.alertThresholdPercent),
          updatedAt: Value(nowUtc),
        ),
      );
      await _replaceBudgetCategories(id, draft.categoryIds);
    });
  }

  Future<void> setBudgetActive({
    required int id,
    required bool isActive,
  }) async {
    final nowUtc = DateTime.now().toUtc();
    await (_db.update(_db.budgets)..where((t) => t.id.equals(id))).write(
      BudgetsCompanion(
        isActive: Value(isActive),
        updatedAt: Value(nowUtc),
      ),
    );
  }

  Future<void> deleteBudget(int id) async {
    await (_db.delete(_db.budgets)..where((t) => t.id.equals(id))).go();
  }

  Future<int> _insertBudgetRow(BudgetDraft draft, DateTime nowUtc) {
    return _db.into(_db.budgets).insert(
          BudgetsCompanion.insert(
            title: draft.title,
            note: Value(draft.note),
            iconKey: Value(draft.iconKey),
            colorHex: Value(draft.colorHex),
            periodKind: Value(draft.periodKind.key),
            inputAmount: draft.inputAmount,
            customDays: Value(draft.customDays),
            year: Value(draft.year),
            month: Value(draft.month),
            startDate: Value(draft.startDate?.toUtc()),
            endDate: Value(draft.endDate?.toUtc()),
            limitAmount: draft.limitAmount,
            isActive: Value(draft.isActive),
            alertEnabled: Value(draft.alertEnabled),
            alertThresholdPercent: Value(draft.alertThresholdPercent),
            createdAt: Value(nowUtc),
            updatedAt: Value(nowUtc),
          ),
        );
  }

  Future<void> _replaceBudgetCategories(
    int budgetId,
    List<int> categoryIds,
  ) async {
    await (_db.delete(_db.budgetCategories)
          ..where((bc) => bc.budgetId.equals(budgetId)))
        .go();
    final uniqueIds = categoryIds.toSet();
    if (uniqueIds.isEmpty) return;
    await _db.batch((batch) {
      batch.insertAll(
        _db.budgetCategories,
        uniqueIds
            .map(
              (catId) => BudgetCategoriesCompanion.insert(
                budgetId: budgetId,
                categoryId: catId,
              ),
            )
            .toList(),
      );
    });
  }

  List<BudgetWithCategoriesRow> _groupRows(List<TypedResult> rows) {
    final budgetsById = <int, Budget>{};
    final categoriesByBudgetId = <int, List<Category>>{};
    final order = <int>[];

    for (final row in rows) {
      final budget = row.readTable(_db.budgets);
      final category = row.readTable(_db.categories);
      if (!budgetsById.containsKey(budget.id)) {
        budgetsById[budget.id] = budget;
        categoriesByBudgetId[budget.id] = [];
        order.add(budget.id);
      }
      categoriesByBudgetId[budget.id]!.add(category);
    }

    return order
        .map(
          (id) => BudgetWithCategoriesRow(
            budget: budgetsById[id]!,
            categories: List.unmodifiable(categoriesByBudgetId[id]!),
          ),
        )
        .toList(growable: false);
  }
}
