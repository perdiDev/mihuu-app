import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/core/database/demo_mode_seeder.dart';

void main() {
  test('seedDemoDatabase populates rich multi-feature data across 6 months',
      () async {
    final anchor = DateTime(2026, 12, 26, 10, 0);
    final db = AppDatabase(
      NativeDatabase.memory(),
      (database) => seedDemoDatabase(database, referenceNow: anchor),
    );
    addTearDown(db.close);

    final cards = await db.select(db.cards).get();
    final nonDefaultCards = cards.where((c) => !c.isDefault).toList();
    expect(cards.length, greaterThanOrEqualTo(7));
    expect(nonDefaultCards.length, greaterThanOrEqualTo(5));

    final txs = await db.select(db.transactions).get();
    expect(txs.length, greaterThan(80));

    // Verify 6 distinct months of transactions exist (Jul–Dec 2026).
    final monthKeys = txs
        .map((t) => '${t.occurredAt.toLocal().year}-${t.occurredAt.toLocal().month}')
        .toSet();
    expect(monthKeys.length, equals(6));

    // Verify today and previous recent days have data.
    final dayKeys = txs
        .map(
          (t) =>
              '${t.occurredAt.toLocal().year}-${t.occurredAt.toLocal().month}-${t.occurredAt.toLocal().day}',
        )
        .toSet();
    for (var d = 0; d < 14; d++) {
      final dt = DateTime(anchor.year, anchor.month, anchor.day - d);
      expect(dayKeys.contains('${dt.year}-${dt.month}-${dt.day}'), isTrue);
    }

    // Verify transfers exist with paired transferGroupId.
    final transferTxs = txs.where((t) => t.transferGroupId != null).toList();
    expect(transferTxs.length, greaterThanOrEqualTo(4));

    // Verify other showcase tables are populated.
    expect((await db.select(db.budgets).get()).length, greaterThanOrEqualTo(5));
    expect(
      (await db.select(db.budgetCategories).get()).length,
      greaterThanOrEqualTo(5),
    );
    expect(
      (await db.select(db.savingsGoals).get()).length,
      greaterThanOrEqualTo(4),
    );
    expect(
      (await db.select(db.subscriptions).get()).length,
      greaterThanOrEqualTo(4),
    );
    expect(
      (await db.select(db.recurringTransactions).get()).length,
      greaterThanOrEqualTo(3),
    );
    expect(
      (await db.select(db.transactionTemplates).get()).length,
      greaterThanOrEqualTo(4),
    );
    expect((await db.select(db.coolingOffItems).get()).length, equals(2));
    expect((await db.select(db.shoppingItems).get()).length, equals(4));
    expect((await db.select(db.trackedItems).get()).length, equals(2));
    expect((await db.select(db.arisanGroups).get()).length, equals(1));
    expect((await db.select(db.favoriteAccounts).get()).length, equals(3));
    expect((await db.select(db.priceBookEntries).get()).length, equals(3));
    expect((await db.select(db.timeCapsules).get()).length, equals(2));
    expect((await db.select(db.specialDates).get()).length, equals(1));
  });

  test('writes in demo sandbox DB stay isolated and disappear on recreation',
      () async {
    final anchor = DateTime(2026, 12, 26, 10, 0);
    final demoDb1 = AppDatabase(
      NativeDatabase.memory(),
      (database) => seedDemoDatabase(database, referenceNow: anchor),
    );
    final demoCard = (await demoDb1.select(demoDb1.cards).get()).first;
    final expCat = (await demoDb1.select(demoDb1.categories).get())
        .firstWhere((c) => c.type.name == 'expense');

    await demoDb1.into(demoDb1.transactions).insert(
          TransactionsCompanion.insert(
            title: 'Input Sementara Mode Pamer',
            amount: 99000,
            type: expCat.type,
            categoryId: expCat.id,
            cardId: demoCard.id,
            occurredAt: anchor.toUtc(),
          ),
        );

    final afterInsert = await demoDb1.select(demoDb1.transactions).get();
    expect(
      afterInsert.any((t) => t.title == 'Input Sementara Mode Pamer'),
      isTrue,
    );
    await demoDb1.close();

    // Opening a fresh DB (simulating exiting/re-entering demo or returning to real DB)
    final realDb = AppDatabase(NativeDatabase.memory());
    addTearDown(realDb.close);
    final realTxs = await realDb.select(realDb.transactions).get();
    expect(
      realTxs.any((t) => t.title == 'Input Sementara Mode Pamer'),
      isFalse,
    );
  });
}
