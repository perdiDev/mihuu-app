import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/tracked_item_entity.dart';

class TrackedItemsRepository {
  const TrackedItemsRepository(this._db);

  final AppDatabase _db;

  Stream<List<TrackedItemEntity>> watchAll() {
    final q = _db.select(_db.trackedItems)
      ..orderBy([
        (t) => OrderingTerm.asc(t.isArchived),
        (t) => OrderingTerm.asc(t.expiryDate),
      ]);
    return q.watch().map((rows) => rows.map(_map).toList());
  }

  Future<int> addItem({
    int? transactionId,
    required String name,
    required TrackedItemKind kind,
    required DateTime purchaseDate,
    required DateTime expiryDate,
    String? imagePath,
    String? note,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Nama barang wajib diisi.');
    }
    return _db.into(_db.trackedItems).insert(
          TrackedItemsCompanion.insert(
            transactionId: Value(transactionId),
            name: trimmed,
            itemKind: Value(kind.storageKey),
            purchaseDate: purchaseDate.toUtc(),
            expiryDate: expiryDate.toUtc(),
            imagePath: Value(imagePath?.trim().isEmpty == true ? null : imagePath?.trim()),
            note: Value(note?.trim().isEmpty == true ? null : note?.trim()),
            createdAt: Value(DateTime.now().toUtc()),
          ),
        );
  }

  Future<void> setArchived(int id, {required bool archived}) {
    return (_db.update(_db.trackedItems)..where((t) => t.id.equals(id))).write(
      TrackedItemsCompanion(isArchived: Value(archived)),
    );
  }

  Future<void> deleteItem(int id) {
    return (_db.delete(_db.trackedItems)..where((t) => t.id.equals(id))).go();
  }

  TrackedItemEntity _map(TrackedItem row) {
    return TrackedItemEntity(
      id: row.id,
      transactionId: row.transactionId,
      name: row.name,
      kind: TrackedItemKind.fromKey(row.itemKind),
      purchaseDate: row.purchaseDate,
      expiryDate: row.expiryDate,
      imagePath: row.imagePath,
      note: row.note,
      isArchived: row.isArchived,
      createdAt: row.createdAt,
    );
  }
}
