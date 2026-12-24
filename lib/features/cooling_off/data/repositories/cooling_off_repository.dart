import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/cooling_off_item.dart';

class CoolingOffRepository {
  const CoolingOffRepository(this._db);

  final AppDatabase _db;

  Stream<List<CoolingOffItemEntity>> watchAll() {
    final query = _db.select(_db.coolingOffItems)
      ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]);
    return query.watch().map((rows) => rows.map(_mapRow).toList());
  }

  Future<int> addItem({
    required String name,
    required int price,
    required int durationHours,
    String? note,
  }) async {
    if (name.trim().isEmpty) {
      throw ArgumentError('Nama barang wajib diisi.');
    }
    if (price <= 0) {
      throw ArgumentError('Harga harus lebih dari 0.');
    }
    if (durationHours != 24 && durationHours != 72) {
      throw ArgumentError('Durasi hanya 24 atau 72 jam.');
    }
    final now = DateTime.now().toUtc();
    final endsAt = now.add(Duration(hours: durationHours));
    return _db.into(_db.coolingOffItems).insert(
          CoolingOffItemsCompanion.insert(
            name: name.trim(),
            price: price,
            note: Value(note?.trim().isEmpty == true ? null : note?.trim()),
            durationHours: durationHours,
            startedAt: now,
            endsAt: endsAt,
          ),
        );
  }

  Future<void> markStatus(int id, CoolingOffStatus status) {
    final now = DateTime.now().toUtc();
    return (_db.update(_db.coolingOffItems)..where((t) => t.id.equals(id)))
        .write(
      CoolingOffItemsCompanion(
        status: Value(status.storageKey),
        resolvedAt: Value(now),
      ),
    );
  }

  Future<void> deleteItem(int id) {
    return (_db.delete(_db.coolingOffItems)..where((t) => t.id.equals(id)))
        .go();
  }

  CoolingOffItemEntity _mapRow(CoolingOffItem row) {
    return CoolingOffItemEntity(
      id: row.id,
      name: row.name,
      price: row.price,
      note: row.note,
      durationHours: row.durationHours,
      status: CoolingOffStatus.fromKey(row.status),
      startedAt: row.startedAt,
      endsAt: row.endsAt,
      resolvedAt: row.resolvedAt,
    );
  }
}
