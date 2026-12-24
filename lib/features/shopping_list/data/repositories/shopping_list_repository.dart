import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/shopping_item_entity.dart';

class ShoppingListRepository {
  const ShoppingListRepository(this._db);

  final AppDatabase _db;

  Stream<List<ShoppingItemEntity>> watchAll() {
    final q = _db.select(_db.shoppingItems)
      ..orderBy([
        (t) => OrderingTerm.asc(t.isChecked),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return q.watch().map((rows) => rows.map(_map).toList());
  }

  Future<int> addItem({
    String listName = 'Belanja',
    required String name,
    required int estimatedPrice,
    int quantity = 1,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Nama barang wajib diisi.');
    }
    if (estimatedPrice < 0) {
      throw ArgumentError('Estimasi harga tidak boleh negatif.');
    }
    return _db.into(_db.shoppingItems).insert(
          ShoppingItemsCompanion.insert(
            listName: Value(listName.trim().isEmpty ? 'Belanja' : listName.trim()),
            name: trimmedName,
            estimatedPrice: Value(estimatedPrice),
            quantity: Value(quantity < 1 ? 1 : quantity),
            isChecked: const Value(false),
            createdAt: Value(DateTime.now().toUtc()),
          ),
        );
  }

  Future<void> toggleChecked(int id, {required bool isChecked}) {
    return (_db.update(_db.shoppingItems)..where((t) => t.id.equals(id))).write(
      ShoppingItemsCompanion(isChecked: Value(isChecked)),
    );
  }

  Future<void> updateQuantity(int id, int quantity) {
    return (_db.update(_db.shoppingItems)..where((t) => t.id.equals(id))).write(
      ShoppingItemsCompanion(quantity: Value(quantity < 1 ? 1 : quantity)),
    );
  }

  Future<void> deleteItem(int id) {
    return (_db.delete(_db.shoppingItems)..where((t) => t.id.equals(id))).go();
  }

  Future<void> clearChecked() {
    return (_db.delete(_db.shoppingItems)
          ..where((t) => t.isChecked.equals(true)))
        .go();
  }

  ShoppingItemEntity _map(ShoppingItem row) {
    return ShoppingItemEntity(
      id: row.id,
      listName: row.listName,
      name: row.name,
      estimatedPrice: row.estimatedPrice,
      quantity: row.quantity,
      isChecked: row.isChecked,
      createdAt: row.createdAt,
    );
  }
}
