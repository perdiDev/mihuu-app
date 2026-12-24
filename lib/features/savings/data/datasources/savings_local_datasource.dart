import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

class SavingsLocalDataSource {
  const SavingsLocalDataSource(this._db);
  final AppDatabase _db;

  Stream<List<SavingsGoal>> watchGoals() {
    final q = _db.select(_db.savingsGoals)
      ..orderBy([
        (g) => OrderingTerm.asc(g.isCompleted),
        (g) => OrderingTerm.desc(g.updatedAt),
      ]);
    return q.watch();
  }

  Future<int> insertGoal({
    required String name,
    required int targetAmount,
    required int currentAmount,
    required String iconKey,
    required int colorHex,
    DateTime? targetDate,
  }) {
    final now = DateTime.now().toUtc();
    return _db.into(_db.savingsGoals).insert(
          SavingsGoalsCompanion.insert(
            name: name,
            targetAmount: targetAmount,
            currentAmount: Value(currentAmount),
            iconKey: iconKey,
            colorHex: colorHex,
            targetDate: Value(targetDate),
            isCompleted: Value(currentAmount >= targetAmount),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  Future<void> updateGoal({
    required int id,
    required String name,
    required int targetAmount,
    required int currentAmount,
    required String iconKey,
    required int colorHex,
    DateTime? targetDate,
  }) async {
    final q = _db.update(_db.savingsGoals)..where((g) => g.id.equals(id));
    await q.write(
      SavingsGoalsCompanion(
        name: Value(name),
        targetAmount: Value(targetAmount),
        currentAmount: Value(currentAmount),
        iconKey: Value(iconKey),
        colorHex: Value(colorHex),
        targetDate: Value(targetDate),
        isCompleted: Value(currentAmount >= targetAmount),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<void> adjustAmount({
    required int id,
    required int deltaAmount,
  }) async {
    await _db.transaction(() async {
      final row = await (_db.select(_db.savingsGoals)
            ..where((g) => g.id.equals(id)))
          .getSingleOrNull();
      if (row == null) return;
      final nextAmount = row.currentAmount + deltaAmount;
      final clamped = nextAmount < 0 ? 0 : nextAmount;
      await (_db.update(_db.savingsGoals)..where((g) => g.id.equals(id))).write(
        SavingsGoalsCompanion(
          currentAmount: Value(clamped),
          isCompleted: Value(clamped >= row.targetAmount),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      );
    });
  }

  Future<void> deleteGoal(int id) async {
    await (_db.delete(_db.savingsGoals)..where((g) => g.id.equals(id))).go();
  }
}
