import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/time_capsule_entity.dart';

class TimeCapsuleRepository {
  const TimeCapsuleRepository(this._db);

  final AppDatabase _db;

  Stream<List<TimeCapsuleEntity>> watchAll() {
    final q = _db.select(_db.timeCapsules)
      ..orderBy([(t) => OrderingTerm.asc(t.unlockAt)]);
    return q.watch().map((rows) => rows.map(_map).toList());
  }

  Future<int> createCapsule({
    required String title,
    required String message,
    int? targetAmount,
    required DateTime unlockAt,
  }) {
    final trimmedTitle = title.trim();
    final trimmedMessage = message.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError('Judul kapsul wajib diisi.');
    }
    if (trimmedMessage.isEmpty) {
      throw ArgumentError('Pesan untuk dirimu wajib diisi.');
    }
    if (targetAmount != null && targetAmount < 0) {
      throw ArgumentError('Target tidak boleh negatif.');
    }
    return _db.into(_db.timeCapsules).insert(
          TimeCapsulesCompanion.insert(
            title: trimmedTitle,
            message: trimmedMessage,
            targetAmount: Value(targetAmount),
            unlockAt: unlockAt.toUtc(),
            createdAt: Value(DateTime.now().toUtc()),
          ),
        );
  }

  Future<void> markOpened(int id) {
    return (_db.update(_db.timeCapsules)..where((t) => t.id.equals(id))).write(
      TimeCapsulesCompanion(openedAt: Value(DateTime.now().toUtc())),
    );
  }

  Future<void> deleteCapsule(int id) {
    return (_db.delete(_db.timeCapsules)..where((t) => t.id.equals(id))).go();
  }

  TimeCapsuleEntity _map(TimeCapsule row) {
    return TimeCapsuleEntity(
      id: row.id,
      title: row.title,
      message: row.message,
      targetAmount: row.targetAmount,
      unlockAt: row.unlockAt,
      openedAt: row.openedAt,
      createdAt: row.createdAt,
    );
  }
}
