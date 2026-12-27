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

  Future<SavingsGoal> adjustAmount({
    required int id,
    required int deltaAmount,
    int? cardId,
  }) async {
    return _db.transaction(() async {
      final row = await (_db.select(_db.savingsGoals)
            ..where((g) => g.id.equals(id)))
          .getSingleOrNull();
      if (row == null) {
        throw StateError('goal_not_found');
      }
      final nextAmount = row.currentAmount + deltaAmount;
      if (nextAmount < 0) {
        throw StateError('insufficient_savings_balance');
      }

      if (cardId != null) {
        final card = await (_db.select(_db.cards)
              ..where((c) => c.id.equals(cardId)))
            .getSingleOrNull();
        if (card == null) {
          throw StateError('card_not_found');
        }
        // Deposit (+delta) deducts from wallet; withdraw (-delta) returns to wallet.
        // Updating initialBalance keeps internal savings transfers out of expense/income analytics.
        await (_db.update(_db.cards)..where((c) => c.id.equals(cardId))).write(
          CardsCompanion(
            initialBalance: Value(card.initialBalance - deltaAmount),
          ),
        );
      }

      await (_db.update(_db.savingsGoals)..where((g) => g.id.equals(id))).write(
        SavingsGoalsCompanion(
          currentAmount: Value(nextAmount),
          isCompleted: Value(nextAmount >= row.targetAmount),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      );
      return (_db.select(_db.savingsGoals)..where((g) => g.id.equals(id)))
          .getSingle();
    });
  }

  Future<void> deleteGoal(int id) async {
    await (_db.delete(_db.savingsGoals)..where((g) => g.id.equals(id))).go();
  }
}
