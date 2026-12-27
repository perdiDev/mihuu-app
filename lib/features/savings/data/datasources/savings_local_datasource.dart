import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../transactions/domain/entities/transaction_nature.dart';
import '../../domain/entities/savings_entry_type.dart';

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

  Stream<List<SavingsEntry>> watchEntries(int goalId) {
    final q = _db.select(_db.savingsEntries)
      ..where((e) => e.goalId.equals(goalId))
      ..orderBy([
        (e) => OrderingTerm.desc(e.occurredAt),
        (e) => OrderingTerm.desc(e.id),
      ]);
    return q.watch();
  }

  Future<int> insertGoal({
    required String name,
    required int targetAmount,
    required int currentAmount,
    required String iconKey,
    required int colorHex,
    int? defaultCardId,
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
            defaultCardId: Value(defaultCardId),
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
    int? defaultCardId,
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
        defaultCardId: Value(defaultCardId),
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
    String? note,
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

      final now = DateTime.now().toUtc();
      final isDeposit = deltaAmount > 0;
      final absAmount = deltaAmount.abs();
      final trimmedNote =
          note != null && note.trim().isNotEmpty ? note.trim() : null;
      int? linkedTransactionId;

      if (cardId != null) {
        final card = await (_db.select(_db.cards)
              ..where((c) => c.id.equals(cardId)))
            .getSingleOrNull();
        if (card == null) {
          throw StateError('card_not_found');
        }
        if (card.kind == CardKind.paylater) {
          throw StateError('paylater_wallet_not_allowed');
        }

        if (isDeposit) {
          final currentBalance = await _computeCardBalance(card);
          if (currentBalance < absAmount) {
            throw StateError('insufficient_wallet_balance');
          }
        }

        final txType =
            isDeposit ? TransactionType.expense : TransactionType.income;
        final categoryId = await _resolveSavingsCategoryId(txType);

        // Recorded as savingsTransfer so wallet balance updates accurately
        // without polluting spending/income analytics or mutating initialBalance.
        linkedTransactionId = await _db.into(_db.transactions).insert(
              TransactionsCompanion.insert(
                title: isDeposit
                    ? 'Setor ke ${row.name}'
                    : 'Tarik dari ${row.name}',
                amount: absAmount,
                type: txType,
                nature: const Value(TransactionNature.savingsTransfer),
                categoryId: categoryId,
                cardId: cardId,
                occurredAt: now,
                note: Value(trimmedNote),
              ),
            );
      }

      await _db.into(_db.savingsEntries).insert(
            SavingsEntriesCompanion.insert(
              goalId: id,
              amount: absAmount,
              type: isDeposit
                  ? SavingsEntryType.deposit
                  : SavingsEntryType.withdraw,
              cardId: Value(cardId),
              transactionId: Value(linkedTransactionId),
              occurredAt: now,
              note: Value(trimmedNote),
              createdAt: Value(now),
            ),
          );

      await (_db.update(_db.savingsGoals)..where((g) => g.id.equals(id))).write(
        SavingsGoalsCompanion(
          currentAmount: Value(nextAmount),
          isCompleted: Value(nextAmount >= row.targetAmount),
          updatedAt: Value(now),
        ),
      );
      return (_db.select(_db.savingsGoals)..where((g) => g.id.equals(id)))
          .getSingle();
    });
  }

  Future<int> _computeCardBalance(Card card) async {
    final row = await _db.customSelect(
      '''
      SELECT
        COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END), 0) AS total_income,
        COALESCE(SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END), 0) AS total_expense
      FROM transactions
      WHERE card_id = ? AND deleted_at IS NULL
      ''',
      variables: [Variable.withInt(card.id)],
      readsFrom: {_db.transactions},
    ).getSingle();
    final totalIncome = row.read<int>('total_income');
    final totalExpense = row.read<int>('total_expense');
    return card.initialBalance + totalIncome - totalExpense;
  }

  Future<int> _resolveSavingsCategoryId(TransactionType type) async {
    final rows = await (_db.select(_db.categories)
          ..where((c) => c.type.equalsValue(type)))
        .get();
    for (final c in rows) {
      final lower = c.name.toLowerCase();
      if (lower.contains('tabungan') || lower.contains('transfer')) {
        return c.id;
      }
    }
    if (rows.isNotEmpty) return rows.first.id;
    return _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            name: 'Tabungan',
            type: type,
            iconKey: 'piggy_bank',
            colorHex: 0xFF4CAF50,
          ),
        );
  }

  Future<void> deleteGoal(int id) async {
    await (_db.delete(_db.savingsGoals)..where((g) => g.id.equals(id))).go();
  }
}
