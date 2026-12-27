import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/savings/domain/entities/savings_entry_type.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_nature.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('saves savings goal with defaultCardId and clears it when card deleted',
      () async {
    final cardId = await db.into(db.cards).insert(
          CardsCompanion.insert(
            name: 'BCA Utama',
            kind: CardKind.bank,
            initialBalance: const Value(1000000),
            colorHex: 0xFF3B6EA5,
            iconKey: 'account_balance',
          ),
        );

    final goalId = await db.into(db.savingsGoals).insert(
          SavingsGoalsCompanion.insert(
            name: 'Dana Darurat',
            targetAmount: 10000000,
            currentAmount: const Value(500000),
            iconKey: 'shield',
            colorHex: 0xFF4CAF50,
            defaultCardId: Value(cardId),
          ),
        );

    final saved = await (db.select(db.savingsGoals)
          ..where((g) => g.id.equals(goalId)))
        .getSingle();
    expect(saved.defaultCardId, cardId);
    expect(saved.targetAmount, 10000000);
    expect(saved.currentAmount, 500000);

    await (db.delete(db.cards)..where((c) => c.id.equals(cardId))).go();

    final afterDelete = await (db.select(db.savingsGoals)
          ..where((g) => g.id.equals(goalId)))
        .getSingle();
    expect(afterDelete.defaultCardId, isNull);
  });

  test('savings entries CRUD, FK cascade on goal delete, and set null on refs',
      () async {
    final cardId = await db.into(db.cards).insert(
          CardsCompanion.insert(
            name: 'Dompet Tunai',
            kind: CardKind.cash,
            initialBalance: const Value(500000),
            colorHex: 0xFF607D8B,
            iconKey: 'wallet',
          ),
        );
    final categoryId = await db.into(db.categories).insert(
          CategoriesCompanion.insert(
            name: 'Tabungan',
            type: TransactionType.expense,
            iconKey: 'piggy_bank',
            colorHex: 0xFF4CAF50,
          ),
        );
    final nowUtc = DateTime.utc(2026, 12, 28, 1, 0, 0);
    final txId = await db.into(db.transactions).insert(
          TransactionsCompanion.insert(
            title: 'Setor Dana Darurat',
            amount: 250000,
            type: TransactionType.expense,
            nature: const Value(TransactionNature.savingsTransfer),
            categoryId: categoryId,
            cardId: cardId,
            occurredAt: nowUtc,
          ),
        );
    final goalId = await db.into(db.savingsGoals).insert(
          SavingsGoalsCompanion.insert(
            name: 'Liburan Bali',
            targetAmount: 5000000,
            iconKey: 'plane',
            colorHex: 0xFF2196F3,
            defaultCardId: Value(cardId),
          ),
        );

    final entryId = await db.into(db.savingsEntries).insert(
          SavingsEntriesCompanion.insert(
            goalId: goalId,
            amount: 250000,
            type: SavingsEntryType.deposit,
            cardId: Value(cardId),
            transactionId: Value(txId),
            occurredAt: nowUtc,
            note: const Value('Setoran awal'),
          ),
        );

    final entry = await (db.select(db.savingsEntries)
          ..where((e) => e.id.equals(entryId)))
        .getSingle();
    expect(entry.goalId, goalId);
    expect(entry.amount, 250000);
    expect(entry.type, SavingsEntryType.deposit);
    expect(entry.cardId, cardId);
    expect(entry.transactionId, txId);
    expect(entry.note, 'Setoran awal');

    // Deleting transaction keeps the savings entry with transactionId set to null.
    await (db.delete(db.transactions)..where((t) => t.id.equals(txId))).go();
    final afterTxDelete = await (db.select(db.savingsEntries)
          ..where((e) => e.id.equals(entryId)))
        .getSingle();
    expect(afterTxDelete.transactionId, isNull);

    // Deleting goal cascades to its savings entries.
    await (db.delete(db.savingsGoals)..where((g) => g.id.equals(goalId))).go();
    final remaining = await db.select(db.savingsEntries).get();
    expect(remaining, isEmpty);
  });

  test('savings_entries enforces positive amount CHECK constraint', () async {
    final goalId = await db.into(db.savingsGoals).insert(
          SavingsGoalsCompanion.insert(
            name: 'Gadget Baru',
            targetAmount: 8000000,
            iconKey: 'smartphone',
            colorHex: 0xFF9C27B0,
          ),
        );

    expect(
      () => db.into(db.savingsEntries).insert(
            SavingsEntriesCompanion.insert(
              goalId: goalId,
              amount: 0,
              type: SavingsEntryType.deposit,
              occurredAt: DateTime.utc(2026, 12, 28),
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('onUpgrade to v26 adds default_card_id and creates savings_entries',
      () async {
    final goalId = await db.into(db.savingsGoals).insert(
          SavingsGoalsCompanion.insert(
            name: 'Existing Goal',
            targetAmount: 1000000,
            currentAmount: const Value(200000),
            iconKey: 'star',
            colorHex: 0xFFFF9800,
          ),
        );

    // Drop the v26 table and re-run onUpgrade(25 -> 26) to verify idempotency.
    await db.customStatement('DROP TABLE IF EXISTS savings_entries');
    final migrator = db.createMigrator();
    await db.migration.onUpgrade(migrator, 25, 26);

    final goal = await (db.select(db.savingsGoals)
          ..where((g) => g.id.equals(goalId)))
        .getSingle();
    expect(goal.currentAmount, 200000);
    expect(goal.defaultCardId, isNull);

    final entries = await db.select(db.savingsEntries).get();
    expect(entries, isEmpty);
  });
}
