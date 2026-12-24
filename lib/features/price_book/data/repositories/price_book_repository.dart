import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/price_book_entry_entity.dart';

class PriceBookRepository {
  const PriceBookRepository(this._db);

  final AppDatabase _db;

  Stream<List<PriceBookEntryEntity>> watchAll() {
    final q = _db.select(_db.priceBookEntries)
      ..orderBy([(t) => OrderingTerm.desc(t.recordedAt)]);
    return q.watch().map((rows) => rows.map(_map).toList());
  }

  Future<int> addEntry({
    required String itemName,
    required String storeName,
    required int price,
    String? unitLabel,
    DateTime? recordedAt,
    String? note,
  }) {
    final trimmedItem = itemName.trim();
    final trimmedStore = storeName.trim();
    if (trimmedItem.isEmpty) {
      throw ArgumentError('Nama barang wajib diisi.');
    }
    if (trimmedStore.isEmpty) {
      throw ArgumentError('Nama toko wajib diisi.');
    }
    if (price <= 0) {
      throw ArgumentError('Harga harus lebih dari Rp0.');
    }
    return _db.into(_db.priceBookEntries).insert(
          PriceBookEntriesCompanion.insert(
            itemName: trimmedItem,
            storeName: trimmedStore,
            price: price,
            unitLabel:
                Value(unitLabel?.trim().isEmpty == true ? null : unitLabel?.trim()),
            recordedAt: (recordedAt ?? DateTime.now()).toUtc(),
            note: Value(note?.trim().isEmpty == true ? null : note?.trim()),
          ),
        );
  }

  Future<void> deleteEntry(int id) {
    return (_db.delete(_db.priceBookEntries)..where((t) => t.id.equals(id)))
        .go();
  }

  PriceBookEntryEntity _map(PriceBookEntry row) {
    return PriceBookEntryEntity(
      id: row.id,
      itemName: row.itemName,
      storeName: row.storeName,
      price: row.price,
      unitLabel: row.unitLabel,
      recordedAt: row.recordedAt,
      note: row.note,
    );
  }
}
