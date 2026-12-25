import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

class CategoryLocalDataSource {
  const CategoryLocalDataSource(this._db);

  final AppDatabase _db;

  Stream<List<Category>> watchByType(TransactionType type) {
    final query = _db.select(_db.categories)
      ..where((c) => c.type.equalsValue(type))
      ..orderBy([
        (c) => OrderingTerm.asc(c.isDefault),
        (c) => OrderingTerm.asc(c.name),
      ]);
    return query.watch();
  }

  Future<Category?> getById(int id) {
    return (_db.select(_db.categories)..where((c) => c.id.equals(id)))
        .getSingleOrNull();
  }

  Future<bool> existsWithName({
    required TransactionType type,
    required String name,
    int? excludeId,
  }) async {
    final rows = await (_db.select(_db.categories)
          ..where((c) => c.type.equalsValue(type)))
        .get();
    final target = name.trim().toLowerCase();
    return rows.any(
      (c) => c.id != excludeId && c.name.trim().toLowerCase() == target,
    );
  }

  Future<int> insertCategory({
    required String name,
    String? description,
    required TransactionType type,
    required String iconKey,
    required int colorHex,
  }) {
    return _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            name: name,
            description: Value(description),
            type: type,
            iconKey: iconKey,
            colorHex: colorHex,
            isDefault: const Value(false),
          ),
        );
  }

  Future<int> updateCategory({
    required int id,
    required String name,
    String? description,
    required TransactionType type,
    required String iconKey,
    required int colorHex,
  }) {
    return (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
      CategoriesCompanion(
        name: Value(name),
        description: Value(description),
        type: Value(type),
        iconKey: Value(iconKey),
        colorHex: Value(colorHex),
      ),
    );
  }

  Future<int> countReferences(int categoryId) async {
    final txCount = await (_db.select(_db.transactions)
          ..where((t) => t.categoryId.equals(categoryId)))
        .get()
        .then((rows) => rows.length);
    final splitCount = await (_db.select(_db.transactionSplits)
          ..where((s) => s.categoryId.equals(categoryId)))
        .get()
        .then((rows) => rows.length);
    final budgetCount = await (_db.select(_db.budgetCategories)
          ..where((bc) => bc.categoryId.equals(categoryId)))
        .get()
        .then((rows) => rows.length);
    final recurringCount = await (_db.select(_db.recurringTransactions)
          ..where((r) => r.categoryId.equals(categoryId)))
        .get()
        .then((rows) => rows.length);
    final templateCount = await (_db.select(_db.transactionTemplates)
          ..where((t) => t.categoryId.equals(categoryId)))
        .get()
        .then((rows) => rows.length);

    return txCount + splitCount + budgetCount + recurringCount + templateCount;
  }

  Future<int> deleteCategory(int id) {
    return (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
  }
}
