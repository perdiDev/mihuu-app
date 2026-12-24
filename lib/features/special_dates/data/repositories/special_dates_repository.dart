import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/special_date_entity.dart';

class SpecialDatesRepository {
  const SpecialDatesRepository(this._db);

  final AppDatabase _db;

  Stream<List<SpecialDateEntity>> watchAll() {
    final q = _db.select(_db.specialDates)
      ..orderBy([
        (t) => OrderingTerm.asc(t.month),
        (t) => OrderingTerm.asc(t.day),
      ]);
    return q.watch().map((rows) => rows.map(_map).toList());
  }

  Future<int> addSpecialDate({
    required String title,
    required SpecialDateKind kind,
    required int month,
    required int day,
    required String message,
  }) {
    final trimmedTitle = title.trim();
    final trimmedMessage = message.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError('Judul tanggal spesial wajib diisi.');
    }
    if (trimmedMessage.isEmpty) {
      throw ArgumentError('Pesan perayaan wajib diisi.');
    }
    return _db.into(_db.specialDates).insert(
          SpecialDatesCompanion.insert(
            title: trimmedTitle,
            kind: Value(kind.key),
            month: month.clamp(1, 12),
            day: day.clamp(1, 31),
            message: trimmedMessage,
            isActive: const Value(true),
            createdAt: Value(DateTime.now().toUtc()),
          ),
        );
  }

  Future<void> toggleActive(int id, {required bool isActive}) {
    return (_db.update(_db.specialDates)..where((t) => t.id.equals(id))).write(
      SpecialDatesCompanion(isActive: Value(isActive)),
    );
  }

  Future<void> deleteSpecialDate(int id) {
    return (_db.delete(_db.specialDates)..where((t) => t.id.equals(id))).go();
  }

  SpecialDateEntity _map(SpecialDate row) {
    return SpecialDateEntity(
      id: row.id,
      title: row.title,
      kind: SpecialDateKind.fromKey(row.kind),
      month: row.month,
      day: row.day,
      message: row.message,
      isActive: row.isActive,
      createdAt: row.createdAt,
    );
  }
}
