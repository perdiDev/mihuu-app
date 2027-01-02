import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/backup/data/backup_repository.dart';
import 'package:mihuu/features/savings/domain/entities/savings_entry_type.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_nature.dart';

void main() {
  late AppDatabase db;
  late BackupRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = BackupRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('full 23-table JSON backup and restore round-trips all feature tables',
      () async {
    final now = DateTime.utc(2026, 4, 1, 10, 0);
    final cards = await db.select(db.cards).get();
    final cardId = cards.first.id;
    final expenseCat = await (db.select(db.categories)
          ..where((c) => c.type.equalsValue(TransactionType.expense))
          ..limit(1))
        .getSingle();

    final txId = await db.into(db.transactions).insert(
          TransactionsCompanion.insert(
            title: 'Beli Laptop',
            amount: 5000000,
            type: TransactionType.expense,
            nature: const Value(TransactionNature.regular),
            categoryId: expenseCat.id,
            cardId: cardId,
            occurredAt: now,
          ),
        );

    final goalId = await db.into(db.savingsGoals).insert(
          SavingsGoalsCompanion.insert(
            name: 'Dana Darurat',
            targetAmount: 10000000,
            currentAmount: const Value(1000000),
            iconKey: 'shield',
            colorHex: 0xFF2E6F4E,
            defaultCardId: Value(cardId),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    await db.into(db.savingsEntries).insert(
          SavingsEntriesCompanion.insert(
            goalId: goalId,
            amount: 1000000,
            type: SavingsEntryType.deposit,
            cardId: Value(cardId),
            transactionId: Value(txId),
            occurredAt: now,
            note: const Value('Setoran awal'),
          ),
        );
    await db.into(db.coolingOffItems).insert(
          CoolingOffItemsCompanion.insert(
            name: 'Headphone',
            price: 850000,
            durationHours: 24,
            startedAt: now,
            endsAt: now.add(const Duration(hours: 24)),
          ),
        );
    await db.into(db.trackedItems).insert(
          TrackedItemsCompanion.insert(
            transactionId: Value(txId),
            name: 'Garansi Laptop',
            purchaseDate: now,
            expiryDate: now.add(const Duration(days: 365)),
          ),
        );
    await db.into(db.specialDates).insert(
          SpecialDatesCompanion.insert(
            title: 'Ulang Tahun Ibu',
            month: 8,
            day: 17,
            message: 'Selamat ulang tahun!',
          ),
        );
    await db.into(db.timeCapsules).insert(
          TimeCapsulesCompanion.insert(
            title: 'Target 2027',
            message: 'Semoga tabungan tercapai',
            unlockAt: now.add(const Duration(days: 180)),
          ),
        );
    await db.into(db.subscriptions).insert(
          SubscriptionsCompanion.insert(
            name: 'Cloud Storage',
            amount: 45000,
            nextBillingDate: now.add(const Duration(days: 30)),
          ),
        );
    await db.into(db.priceBookEntries).insert(
          PriceBookEntriesCompanion.insert(
            itemName: 'Susu Oat',
            storeName: 'Minimarket A',
            price: 35000,
            recordedAt: now,
          ),
        );
    await db.into(db.shoppingItems).insert(
          ShoppingItemsCompanion.insert(
            name: 'Beras 5kg',
            estimatedPrice: const Value(75000),
          ),
        );
    await db.into(db.arisanGroups).insert(
          ArisanGroupsCompanion.insert(
            name: 'Arisan RT',
            contributionAmount: 100000,
          ),
        );
    await db.into(db.favoriteAccounts).insert(
          FavoriteAccountsCompanion.insert(
            label: 'BCA Pribadi',
            providerName: 'BCA',
            accountNumber: '1234567890',
          ),
        );

    final backupJson = await repo.buildJsonBackup();
    await db.close();

    // Restore into a fresh database and verify all 10 previously missing tables
    // and SavingsGoals.defaultCardId are preserved.
    final targetDb = AppDatabase(NativeDatabase.memory());
    addTearDown(targetDb.close);
    final targetRepo = BackupRepository(targetDb);

    final result = await targetRepo.restoreFromJsonString(backupJson);
    expect(result.success, isTrue, reason: result.message);

    final restoredGoals = await targetDb.select(targetDb.savingsGoals).get();
    expect(restoredGoals.single.defaultCardId, cardId);
    expect((await targetDb.select(targetDb.savingsEntries).get()).length, 1);
    expect((await targetDb.select(targetDb.coolingOffItems).get()).length, 1);
    expect((await targetDb.select(targetDb.trackedItems).get()).length, 1);
    expect((await targetDb.select(targetDb.specialDates).get()).length, 1);
    expect((await targetDb.select(targetDb.timeCapsules).get()).length, 1);
    expect((await targetDb.select(targetDb.subscriptions).get()).length, 1);
    expect((await targetDb.select(targetDb.priceBookEntries).get()).length, 1);
    expect((await targetDb.select(targetDb.shoppingItems).get()).length, 1);
    expect((await targetDb.select(targetDb.arisanGroups).get()).length, 1);
    expect((await targetDb.select(targetDb.favoriteAccounts).get()).length, 1);
  });

  test('restores pre-v24 backup without nature field cleanly', () async {
    final now = DateTime.utc(2026, 1, 10).toIso8601String();
    final legacyPayload = jsonEncode({
      'app': 'mihuu',
      'schemaVersion': 23,
      'categories': [
        {
          'id': 1,
          'name': 'Makan',
          'type': 'expense',
          'iconKey': 'restaurant',
          'colorHex': 0xFFF2A7A0,
          'isDefault': true,
        },
      ],
      'cards': [
        {
          'id': 1,
          'name': 'Cash',
          'kind': 'cash',
          'initialBalance': 100000,
          'colorHex': 0xFF2E6F4E,
          'iconKey': 'payments',
          'isDefault': true,
          'createdAt': now,
          'updatedAt': now,
        },
      ],
      'transactions': [
        {
          'id': 1,
          'title': 'Nasi Goreng',
          'amount': 25000,
          'type': 'expense',
          'categoryId': 1,
          'cardId': 1,
          'occurredAt': now,
          'createdAt': now,
        },
      ],
    });

    final result = await repo.restoreFromJsonString(legacyPayload);
    expect(result.success, isTrue, reason: result.message);

    final txs = await db.select(db.transactions).get();
    expect(txs.single.nature, TransactionNature.regular);
  });

  test('rejects future schemaVersion, unknown enum, and broken FK gracefully',
      () async {
    final futureBackup = jsonEncode({
      'app': 'mihuu',
      'schemaVersion': db.schemaVersion + 5,
    });
    final futureRes = await repo.restoreFromJsonString(futureBackup);
    expect(futureRes.success, isFalse);

    final badEnumBackup = jsonEncode({
      'app': 'mihuu',
      'schemaVersion': db.schemaVersion,
      'categories': [
        {
          'id': 1,
          'name': 'A',
          'type': 'unknown_type',
          'iconKey': 'x',
          'colorHex': 0,
        },
      ],
    });
    final enumRes = await repo.restoreFromJsonString(badEnumBackup);
    expect(enumRes.success, isFalse);

    // Existing seeded cards/categories must remain intact after rollback.
    expect((await db.select(db.cards).get()).isNotEmpty, isTrue);

    final now = DateTime.utc(2026, 1, 1).toIso8601String();
    final brokenFkBackup = jsonEncode({
      'app': 'mihuu',
      'schemaVersion': db.schemaVersion,
      'categories': [],
      'cards': [],
      'transactions': [
        {
          'id': 1,
          'title': 'Orphan',
          'amount': 10000,
          'type': 'expense',
          'nature': 'regular',
          'categoryId': 999,
          'cardId': 999,
          'occurredAt': now,
          'createdAt': now,
        },
      ],
    });
    final fkRes = await repo.restoreFromJsonString(brokenFkBackup);
    expect(fkRes.success, isFalse);
    expect((await db.select(db.cards).get()).isNotEmpty, isTrue);
  });
}
