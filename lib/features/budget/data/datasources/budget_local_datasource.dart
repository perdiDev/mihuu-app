import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

class BudgetWithCategoryRow {
  const BudgetWithCategoryRow({
    required this.budget,
    required this.category,
  });

  final Budget budget;
  final Category category;
}

class BudgetLocalDataSource {
  const BudgetLocalDataSource(this._db);

  final AppDatabase _db;

  Stream<List<BudgetWithCategoryRow>> watchBudgetsByMonth({
    required int year,
    required int month,
  }) {
    final query = _db.select(_db.budgets).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.budgets.categoryId),
      ),
    ])
      ..where(
        _db.budgets.year.equals(year) & _db.budgets.month.equals(month),
      )
      ..orderBy([OrderingTerm.asc(_db.categories.name)]);

    return query.watch().map((rows) {
      return rows
          .map(
            (row) => BudgetWithCategoryRow(
              budget: row.readTable(_db.budgets),
              category: row.readTable(_db.categories),
            ),
          )
          .toList(growable: false);
    });
  }

  Future<int> upsertBudget({
    required int categoryId,
    required int year,
    required int month,
    required int limitAmount,
  }) async {
    final nowUtc = DateTime.now().toUtc();
    return _db.transaction(() async {
      final existing = await (_db.select(_db.budgets)
            ..where(
              (t) =>
                  t.categoryId.equals(categoryId) &
                  t.year.equals(year) &
                  t.month.equals(month),
            ))
          .getSingleOrNull();

      if (existing != null) {
        await (_db.update(_db.budgets)..where((t) => t.id.equals(existing.id)))
            .write(
          BudgetsCompanion(
            limitAmount: Value(limitAmount),
            updatedAt: Value(nowUtc),
          ),
        );
        return existing.id;
      }

      return _db.into(_db.budgets).insert(
            BudgetsCompanion.insert(
              categoryId: categoryId,
              year: year,
              month: month,
              limitAmount: limitAmount,
              createdAt: Value(nowUtc),
              updatedAt: Value(nowUtc),
            ),
          );
    });
  }

  Future<void> deleteBudget(int id) async {
    await (_db.delete(_db.budgets)..where((t) => t.id.equals(id))).go();
  }
}
