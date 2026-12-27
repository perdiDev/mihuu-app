import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/core/theme/currency_formatter.dart';
import 'package:mihuu/features/transactions/data/datasources/transaction_local_datasource.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_nature.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('seeds default Indonesian categories on first creation', () async {
    final allCategories = await db.select(db.categories).get();
    final expenses = allCategories
        .where((c) => c.type == TransactionType.expense)
        .map((c) => c.name)
        .toList();
    final incomes = allCategories
        .where((c) => c.type == TransactionType.income)
        .map((c) => c.name)
        .toList();

    expect(allCategories.every((c) => c.isDefault), isTrue);
    expect(
      allCategories.every((c) => (c.description ?? '').isNotEmpty),
      isTrue,
    );
    expect(expenses.length, 17);
    expect(incomes.length, 8);
    expect(
      expenses,
      containsAll([
        'Makan & Minum',
        'Jajan',
        'Kopi & Nongkrong',
        'Transport',
        'Bensin & Parkir',
        'Belanja',
        'Groceries',
        'Tagihan',
        'Internet & Pulsa',
        'Tempat Tinggal',
        'Kesehatan',
        'Perawatan Diri',
        'Hiburan',
        'Pendidikan',
        'Hadiah & Donasi',
        'Liburan & Travel',
        'Lainnya',
      ]),
    );
    expect(
      incomes,
      containsAll([
        'Gaji',
        'Bonus',
        'Freelance',
        'Usaha & Jualan',
        'Investasi & Dividen',
        'Cashback & Refund',
        'Hadiah',
        'Lainnya',
      ]),
    );
  });

  test('seeds 2 default cards (Cash and Tabungan) on first creation',
      () async {
    final allCards = await db.select(db.cards).get();
    expect(allCards.length, 2);
    expect(allCards.every((c) => c.isDefault), isTrue);
    expect(allCards.map((c) => c.name).toList(), ['Cash', 'Tabungan']);
    expect(allCards.every((c) => c.initialBalance == 0), isTrue);
  });

  test(
    'inserts and queries transaction with exact integer Rupiah amount',
    () async {
      final foodCategory =
          await (db.select(db.categories)..where(
                (t) =>
                    t.name.equals('Makan & Minum') &
                    t.type.equalsValue(TransactionType.expense),
              ))
              .getSingle();
      final cashCard = await (db.select(db.cards)
            ..where((c) => c.kind.equalsValue(CardKind.cash)))
          .getSingle();

      final occurredAt = DateTime.utc(2026, 12, 23, 12, 0);
      final insertedId = await db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              title: 'Kopi susu',
              amount: 25000,
              type: TransactionType.expense,
              categoryId: foodCategory.id,
              cardId: cashCard.id,
              occurredAt: occurredAt,
              note: const Value('Di dekat kantor'),
              tag: const Value('Event - Jalan ke Malino'),
              imagePath: const Value('/docs/transaction_images/tx_1.jpg'),
            ),
          );

      final saved = await (db.select(
        db.transactions,
      )..where((t) => t.id.equals(insertedId))).getSingle();

      expect(saved.title, 'Kopi susu');
      expect(saved.amount, 25000);
      expect(saved.type, TransactionType.expense);
      expect(saved.categoryId, foodCategory.id);
      expect(saved.cardId, cashCard.id);
      expect(saved.note, 'Di dekat kantor');
      expect(saved.tag, 'Event - Jalan ke Malino');
      expect(saved.imagePath, '/docs/transaction_images/tx_1.jpg');
      expect(CurrencyFormatter.format(saved.amount), 'Rp25.000');
    },
  );

  test('rejects non-positive transaction amount', () async {
    final category = await db.select(db.categories).get();
    final cards = await db.select(db.cards).get();
    final occurredAt = DateTime.utc(2026, 12, 23, 12, 0);

    await expectLater(
      db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              title: 'Transaksi nol',
              amount: 0,
              type: TransactionType.expense,
              categoryId: category.first.id,
              cardId: cards.first.id,
              occurredAt: occurredAt,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('enforces foreign key constraint on categoryId', () async {
    final cards = await db.select(db.cards).get();
    final occurredAt = DateTime.utc(2026, 12, 23, 12, 0);

    await expectLater(
      db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              title: 'Kategori tidak ada',
              amount: 10000,
              type: TransactionType.expense,
              categoryId: 9999,
              cardId: cards.first.id,
              occurredAt: occurredAt,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('rejects negative card initialBalance', () async {
    await expectLater(
      db.into(db.cards).insert(
            CardsCompanion.insert(
              name: 'Minus',
              kind: CardKind.bank,
              initialBalance: const Value(-1000),
              colorHex: 0xFF3B6EA5,
              iconKey: 'account_balance',
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('inserts budget with exact integer Rupiah limit and enforces constraints',
      () async {
    final foodCategory = await (db.select(db.categories)
          ..where(
            (t) =>
                t.name.equals('Makan & Minum') &
                t.type.equalsValue(TransactionType.expense),
          ))
        .getSingle();

    final budgetId = await db.into(db.budgets).insert(
          BudgetsCompanion.insert(
            title: 'Makan & Minum',
            inputAmount: 1500000,
            year: const Value(2026),
            month: const Value(12),
            limitAmount: 1500000,
          ),
        );
    await db.into(db.budgetCategories).insert(
          BudgetCategoriesCompanion.insert(
            budgetId: budgetId,
            categoryId: foodCategory.id,
          ),
        );

    final saved = await (db.select(db.budgets)
          ..where((t) => t.id.equals(budgetId)))
        .getSingle();
    expect(saved.title, 'Makan & Minum');
    expect(saved.year, 2026);
    expect(saved.month, 12);
    expect(saved.limitAmount, 1500000);
    expect(saved.inputAmount, 1500000);

    final links = await (db.select(db.budgetCategories)
          ..where((t) => t.budgetId.equals(budgetId)))
        .get();
    expect(links.length, 1);
    expect(links.first.categoryId, foodCategory.id);

    // Non-positive limit rejected
    await expectLater(
      db.into(db.budgets).insert(
            BudgetsCompanion.insert(
              title: 'Invalid Limit',
              inputAmount: 500000,
              year: const Value(2026),
              month: const Value(11),
              limitAmount: 0,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );

    // Non-positive inputAmount rejected
    await expectLater(
      db.into(db.budgets).insert(
            BudgetsCompanion.insert(
              title: 'Invalid Input',
              inputAmount: 0,
              year: const Value(2026),
              month: const Value(11),
              limitAmount: 500000,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );

    // Invalid month rejected
    await expectLater(
      db.into(db.budgets).insert(
            BudgetsCompanion.insert(
              title: 'Invalid Month',
              inputAmount: 500000,
              year: const Value(2026),
              month: const Value(13),
              limitAmount: 500000,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );

    // Deleting budget cascades to budget_categories
    await (db.delete(db.budgets)..where((t) => t.id.equals(budgetId))).go();
    final afterDeleteLinks = await (db.select(db.budgetCategories)
          ..where((t) => t.budgetId.equals(budgetId)))
        .get();
    expect(afterDeleteLinks, isEmpty);
  });

  test(
    'upgrades from v8 when newer columns, tables, and indexes already exist',
    () async {
      await db.close();
      final legacyDb = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) {
            rawDb.execute('PRAGMA user_version = 8;');
            rawDb.execute('''
              CREATE TABLE categories (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                type TEXT NOT NULL,
                icon_key TEXT NOT NULL,
                color_hex INTEGER NOT NULL,
                is_default INTEGER NOT NULL DEFAULT 0
              );
            ''');
            rawDb.execute('''
              CREATE TABLE cards (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                kind TEXT NOT NULL,
                initial_balance INTEGER NOT NULL DEFAULT 0,
                color_hex INTEGER NOT NULL,
                icon_key TEXT NOT NULL,
                is_default INTEGER NOT NULL DEFAULT 0,
                is_hidden INTEGER NOT NULL DEFAULT 0,
                created_at INTEGER NOT NULL,
                updated_at INTEGER NOT NULL
              );
            ''');
            rawDb.execute('''
              CREATE TABLE transactions (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                title TEXT NOT NULL,
                amount INTEGER NOT NULL CHECK (amount > 0),
                type TEXT NOT NULL,
                category_id INTEGER NOT NULL REFERENCES categories(id),
                card_id INTEGER NOT NULL REFERENCES cards(id),
                occurred_at INTEGER NOT NULL,
                note TEXT,
                tag TEXT,
                image_path TEXT,
                mood TEXT,
                is_worth_it INTEGER NOT NULL DEFAULT 0,
                deleted_at INTEGER,
                created_at INTEGER NOT NULL
              );
            ''');
            rawDb.execute(
              'CREATE INDEX idx_transactions_deleted_at ON transactions (deleted_at);',
            );
            rawDb.execute('''
              CREATE TABLE transaction_splits (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                transaction_id INTEGER NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
                category_id INTEGER NOT NULL REFERENCES categories(id),
                amount INTEGER NOT NULL CHECK (amount > 0),
                note TEXT
              );
            ''');
          },
        ),
      );
      addTearDown(legacyDb.close);

      final cards = await legacyDb.select(legacyDb.cards).get();
      final transactions = await legacyDb.select(legacyDb.transactions).get();
      final arisan = await legacyDb.select(legacyDb.arisanGroups).get();
      final accounts = await legacyDb.select(legacyDb.favoriteAccounts).get();
      final splits = await legacyDb.select(legacyDb.transactionSplits).get();

      expect(cards, isEmpty);
      expect(transactions, isEmpty);
      expect(arisan, isEmpty);
      expect(accounts, isEmpty);
      expect(splits, isEmpty);
    },
  );

  test(
    'inserts atomic wallet transfer with admin fee and syncs delete/restore/update',
    () async {
      expect(db.schemaVersion, 26);
      final dataSource = TransactionLocalDataSource(db);
      final cards = await db.select(db.cards).get();
      final expenseCats = await (db.select(db.categories)
            ..where((c) => c.type.equalsValue(TransactionType.expense)))
          .get();
      final incomeCats = await (db.select(db.categories)
            ..where((c) => c.type.equalsValue(TransactionType.income)))
          .get();

      final occurredAt = DateTime.utc(2026, 12, 25, 8, 30);
      final groupId = await dataSource.insertWalletTransfer(
        fromCardId: cards[0].id,
        toCardId: cards[1].id,
        amount: 250000,
        expenseCategoryId: expenseCats.last.id,
        incomeCategoryId: incomeCats.last.id,
        occurredAt: occurredAt,
        outgoingTitle: 'Transfer ke ${cards[1].name}',
        incomingTitle: 'Transfer dari ${cards[0].name}',
        adminFee: 2500,
        adminFeeCategoryId: expenseCats.first.id,
        adminFeeTitle: 'Biaya admin',
      );

      final allRows = await db.select(db.transactions).get();
      expect(allRows.length, 3);

      final transferRows =
          allRows.where((r) => r.transferGroupId == groupId).toList();
      final feeRows =
          allRows.where((r) => r.transferGroupId == null).toList();

      expect(transferRows.length, 2);
      expect(
        transferRows
            .every((r) => r.nature == TransactionNature.walletTransfer),
        isTrue,
      );
      expect(transferRows.every((r) => r.tag == null), isTrue);
      expect(feeRows.length, 1);
      expect(feeRows.single.amount, 2500);
      expect(feeRows.single.nature, TransactionNature.transferFee);
      expect(feeRows.single.tag, isNull);
      expect(feeRows.single.cardId, cards[0].id);

      // Update amount & date on one leg syncs to sibling leg
      final updatedDate = DateTime.utc(2026, 12, 26, 9, 0);
      await dataSource.updateTransaction(
        id: transferRows[0].id,
        title: transferRows[0].title,
        amount: 300000,
        type: transferRows[0].type,
        categoryId: transferRows[0].categoryId,
        cardId: transferRows[0].cardId,
        occurredAt: updatedDate,
        note: transferRows[0].note,
        tag: transferRows[0].tag,
      );
      final afterUpdate = await (db.select(db.transactions)
            ..where((t) => t.transferGroupId.equals(groupId)))
          .get();
      expect(afterUpdate.every((r) => r.amount == 300000), isTrue);
      expect(afterUpdate.every((r) => r.occurredAt.isAtSameMomentAs(updatedDate)), isTrue);

      // Soft-delete one leg deletes both legs and linked admin fee
      await dataSource.deleteTransaction(transferRows[0].id);
      final afterDelete = await db.select(db.transactions).get();
      expect(
        afterDelete
            .where((r) => r.transferGroupId == groupId)
            .every((r) => r.deletedAt != null),
        isTrue,
      );
      expect(
        afterDelete.where((r) => r.transferGroupId == null).single.deletedAt !=
            null,
        isTrue,
      );

      // Restore one leg restores both legs and linked admin fee
      await dataSource.restoreTransaction(transferRows[1].id);
      final afterRestore = await db.select(db.transactions).get();
      expect(
        afterRestore
            .where((r) => r.transferGroupId == groupId)
            .every((r) => r.deletedAt == null),
        isTrue,
      );
      expect(
        afterRestore.where((r) => r.transferGroupId == null).single.deletedAt,
        isNull,
      );

      // Permanently delete one leg deletes both legs
      await dataSource.permanentlyDeleteTransaction(transferRows[0].id);
      final afterPurge = await (db.select(db.transactions)
            ..where((t) => t.transferGroupId.equals(groupId)))
          .get();
      expect(afterPurge, isEmpty);
    },
  );

  test(
    'updates wallet transfer atomically and hard-deletes admin fee when zeroed',
    () async {
      final dataSource = TransactionLocalDataSource(db);
      final cards = await db.select(db.cards).get();
      final expenseCat = await (db.select(db.categories)
            ..where((c) => c.type.equals(TransactionType.expense.name)))
          .get();
      final incomeCat = await (db.select(db.categories)
            ..where((c) => c.type.equals(TransactionType.income.name)))
          .get();

      final groupId = await dataSource.insertWalletTransfer(
        fromCardId: cards[0].id,
        toCardId: cards[1].id,
        amount: 100000,
        expenseCategoryId: expenseCat.first.id,
        incomeCategoryId: incomeCat.first.id,
        occurredAt: DateTime(2026, 6, 1, 10),
        outgoingTitle: 'Transfer keluar',
        incomingTitle: 'Transfer masuk',
        adminFee: 0,
      );

      final loaded = await dataSource.getWalletTransferByGroupId(groupId);
      expect(loaded != null, isTrue);
      expect(loaded!.outgoing.amount, 100000);
      expect(loaded.adminFee, isNull);

      // Update amount, swap wallets, and add admin fee (0 -> 2500)
      await dataSource.updateWalletTransfer(
        transferGroupId: groupId,
        fromCardId: cards[1].id,
        toCardId: cards[0].id,
        amount: 150000,
        expenseCategoryId: expenseCat.first.id,
        incomeCategoryId: incomeCat.first.id,
        occurredAt: DateTime(2026, 6, 2, 12),
        outgoingTitle: 'Transfer keluar edit',
        incomingTitle: 'Transfer masuk edit',
        outgoingNote: 'Catatan edit',
        incomingNote: 'Catatan edit',
        adminFee: 2500,
        adminFeeCategoryId: expenseCat.first.id,
        adminFeeTitle: 'Biaya Admin Edit',
      );

      final afterAddFee = await dataSource.getWalletTransferByGroupId(groupId);
      expect(afterAddFee != null, isTrue);
      expect(afterAddFee!.outgoing.cardId, cards[1].id);
      expect(afterAddFee.incoming.cardId, cards[0].id);
      expect(afterAddFee.outgoing.amount, 150000);
      expect(afterAddFee.incoming.amount, 150000);
      expect(afterAddFee.adminFee?.amount, 2500);
      expect(afterAddFee.adminFee?.cardId, cards[1].id);

      // Remove admin fee (2500 -> 0) should hard-delete the admin fee row
      await dataSource.updateWalletTransfer(
        transferGroupId: groupId,
        fromCardId: cards[1].id,
        toCardId: cards[0].id,
        amount: 150000,
        expenseCategoryId: expenseCat.first.id,
        incomeCategoryId: incomeCat.first.id,
        occurredAt: DateTime(2026, 6, 2, 12),
        outgoingTitle: 'Transfer keluar edit',
        incomingTitle: 'Transfer masuk edit',
        adminFee: 0,
      );

      final afterRemoveFee =
          await dataSource.getWalletTransferByGroupId(groupId);
      expect(afterRemoveFee!.adminFee, isNull);
      final feeRows = await (db.select(db.transactions)
            ..where((t) => t.parentTransferGroupId.equals(groupId)))
          .get();
      expect(feeRows, isEmpty);
    },
  );
}
