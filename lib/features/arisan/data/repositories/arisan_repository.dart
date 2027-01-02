import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/arisan_group_entity.dart';

class ArisanRepository {
  const ArisanRepository(this._db);

  final AppDatabase _db;

  Stream<List<ArisanGroupEntity>> watchGroups() {
    final query = _db.select(_db.arisanGroups)
      ..orderBy([
        (g) => OrderingTerm.asc(g.dueDay),
        (g) => OrderingTerm.desc(g.createdAt),
      ]);
    return query.watch().map((rows) => rows.map(_map).toList());
  }

  Future<int> addGroup({
    required String name,
    required int contributionAmount,
    required int memberCount,
    required int totalCycles,
    required int dueDay,
    int paidCycles = 0,
    bool hasReceivedTurn = false,
    String? notes,
  }) {
    return _db.into(_db.arisanGroups).insert(
          ArisanGroupsCompanion.insert(
            name: name.trim(),
            contributionAmount: contributionAmount,
            memberCount: Value(memberCount),
            paidCycles: Value(paidCycles.clamp(0, totalCycles)),
            totalCycles: Value(totalCycles),
            dueDay: Value(dueDay.clamp(1, 31)),
            hasReceivedTurn: Value(hasReceivedTurn),
            receivedAt: Value(hasReceivedTurn ? DateTime.now().toUtc() : null),
            notes: Value(notes?.trim().isEmpty ?? true ? null : notes!.trim()),
          ),
        );
  }

  Future<void> recordCyclePayment(ArisanGroupEntity group) {
    return _db.transaction(() async {
      final row = await (_db.select(_db.arisanGroups)
            ..where((g) => g.id.equals(group.id)))
          .getSingleOrNull();
      if (row == null) return;
      final nextPaid = (row.paidCycles + 1).clamp(0, row.totalCycles);
      await (_db.update(_db.arisanGroups)..where((g) => g.id.equals(group.id)))
          .write(ArisanGroupsCompanion(paidCycles: Value(nextPaid)));
    });
  }

  Future<void> toggleReceivedTurn(ArisanGroupEntity group) async {
    final next = !group.hasReceivedTurn;
    await (_db.update(_db.arisanGroups)..where((g) => g.id.equals(group.id)))
        .write(
      ArisanGroupsCompanion(
        hasReceivedTurn: Value(next),
        receivedAt: Value(next ? DateTime.now().toUtc() : null),
      ),
    );
  }

  Future<void> deleteGroup(int id) async {
    await (_db.delete(_db.arisanGroups)..where((g) => g.id.equals(id))).go();
  }

  ArisanGroupEntity _map(ArisanGroup row) {
    return ArisanGroupEntity(
      id: row.id,
      name: row.name,
      contributionAmount: row.contributionAmount,
      memberCount: row.memberCount,
      paidCycles: row.paidCycles,
      totalCycles: row.totalCycles,
      dueDay: row.dueDay,
      hasReceivedTurn: row.hasReceivedTurn,
      receivedAt: row.receivedAt,
      notes: row.notes,
      createdAt: row.createdAt,
    );
  }
}
