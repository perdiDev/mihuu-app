import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'demo_mode_provider.dart';
import 'demo_mode_seeder.dart';

import '../../features/savings/domain/entities/savings_entry_type.dart';
import '../../features/transactions/domain/entities/transaction_nature.dart';
import 'tables/arisan_groups_table.dart';
import 'tables/budget_categories_table.dart';
import 'tables/budgets_table.dart';
import 'tables/cards_table.dart';
import 'tables/categories_table.dart';
import 'tables/cooling_off_items_table.dart';
import 'tables/debt_payments_table.dart';
import 'tables/debts_table.dart';
import 'tables/favorite_accounts_table.dart';
import 'tables/paylater_entries_table.dart';
import 'tables/paylater_payments_table.dart';
import 'tables/price_book_entries_table.dart';
import 'tables/recurring_transactions_table.dart';
import 'tables/savings_entries_table.dart';
import 'tables/savings_goals_table.dart';
import 'tables/shopping_items_table.dart';
import 'tables/special_dates_table.dart';
import 'tables/subscriptions_table.dart';
import 'tables/time_capsules_table.dart';
import 'tables/tracked_items_table.dart';
import 'tables/transaction_splits_table.dart';
import 'tables/transaction_templates_table.dart';
import 'tables/transactions_table.dart';

export 'tables/arisan_groups_table.dart';
export 'tables/budget_categories_table.dart';
export 'tables/budgets_table.dart';
export 'tables/cards_table.dart';
export 'tables/categories_table.dart';
export 'tables/cooling_off_items_table.dart';
export 'tables/debt_payments_table.dart';
export 'tables/debts_table.dart';
export 'tables/favorite_accounts_table.dart';
export 'tables/paylater_entries_table.dart';
export 'tables/paylater_payments_table.dart';
export 'tables/price_book_entries_table.dart';
export 'tables/recurring_transactions_table.dart';
export 'tables/savings_entries_table.dart';
export 'tables/savings_goals_table.dart';
export 'tables/shopping_items_table.dart';
export 'tables/special_dates_table.dart';
export 'tables/subscriptions_table.dart';
export 'tables/time_capsules_table.dart';
export 'tables/tracked_items_table.dart';
export 'tables/transaction_splits_table.dart';
export 'tables/transaction_templates_table.dart';
export 'tables/transactions_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Categories,
    Cards,
    Transactions,
    Budgets,
    BudgetCategories,
    SavingsGoals,
    SavingsEntries,
    RecurringTransactions,
    TransactionTemplates,
    CoolingOffItems,
    TrackedItems,
    SpecialDates,
    TimeCapsules,
    Subscriptions,
    PriceBookEntries,
    ShoppingItems,
    TransactionSplits,
    ArisanGroups,
    FavoriteAccounts,
    Debts,
    DebtPayments,
    PaylaterEntries,
    PaylaterPayments,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor, this.afterCreate])
      : super(executor ?? _openConnection());

  final Future<void> Function(AppDatabase db)? afterCreate;

  @override
  int get schemaVersion => 27;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedDefaultCategories();
      await _seedDefaultCards();
      if (afterCreate != null) {
        await afterCreate!(this);
      }
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await _addColumnIfMissing(m, transactions, transactions.tag);
        await _addColumnIfMissing(m, transactions, transactions.imagePath);
      }
      if (from < 3) {
        await _createTableIfMissing(m, budgets);
      }
      if (from < 4) {
        await _createTableIfMissing(m, cards);
        await _seedDefaultCards();
        if (!await _hasColumn(transactions.actualTableName, 'card_id')) {
          final cashCardId = await _defaultCashCardId();
          await customStatement(
            'ALTER TABLE transactions ADD COLUMN card_id INTEGER NOT NULL DEFAULT $cashCardId REFERENCES cards(id)',
          );
        }
        await _createIndexIfMissing(m, idxTransactionsCardId);
      }
      if (from < 5) {
        await _addColumnIfMissing(m, transactions, transactions.mood);
        await _createTableIfMissing(m, savingsGoals);
        await _createTableIfMissing(m, recurringTransactions);
        await _createTableIfMissing(m, transactionTemplates);
      }
      if (from < 6) {
        await _createTableIfMissing(m, coolingOffItems);
      }
      if (from < 7) {
        await _createTableIfMissing(m, trackedItems);
      }
      if (from < 8) {
        await _addColumnIfMissing(m, transactions, transactions.isWorthIt);
        await _createTableIfMissing(m, specialDates);
        await _createTableIfMissing(m, timeCapsules);
        await _createTableIfMissing(m, subscriptions);
        await _createTableIfMissing(m, priceBookEntries);
        await _createTableIfMissing(m, shoppingItems);
      }
      if (from < 9) {
        // Older v8 builds may already contain v9/v10 objects.
        await _addColumnIfMissing(m, cards, cards.isHidden);
        await _createTableIfMissing(m, transactionSplits);
      }
      if (from < 10) {
        await _addColumnIfMissing(m, transactions, transactions.deletedAt);
        await _createIndexIfMissing(m, idxTransactionsDeletedAt);
      }
      if (from < 11) {
        await _addColumnIfMissing(
          m,
          transactions,
          transactions.postPurchaseRating,
        );
        await _createTableIfMissing(m, arisanGroups);
        await _createTableIfMissing(m, favoriteAccounts);
      }
      if (from < 12) {
        await _addColumnIfMissing(m, transactions, transactions.isPinned);
      }
      if (from < 13) {
        await _addColumnIfMissing(m, categories, categories.description);
        await _seedDefaultCategories();
      }
      if (from < 14) {
        await _migrateBudgetsToV14(m);
      }
      if (from < 15) {
        await _migrateBudgetsToV15(m);
      }
      if (from < 16) {
        if (await _hasSchemaObject('table', transactions.actualTableName)) {
          await _addColumnIfMissing(
            m,
            transactions,
            transactions.transferGroupId,
          );
          await _createIndexIfMissing(m, idxTransactionsTransferGroupId);
        }
      }
      if (from < 17) {
        await _createTableIfMissing(m, debts);
        await _createTableIfMissing(m, debtPayments);
      }
      if (from < 18) {
        await _addColumnIfMissing(m, debts, debts.tenureMonths);
        await _addColumnIfMissing(m, debts, debts.upfrontFee);
        await _addColumnIfMissing(m, debts, debts.installmentFee);
        await _addColumnIfMissing(m, debts, debts.lateFee);
        await _addColumnIfMissing(m, debts, debts.referenceId);
        await _addColumnIfMissing(m, debtPayments, debtPayments.lateFee);
      }
      if (from < 19) {
        await _addColumnIfMissing(m, debts, debts.startDate);
        await _addColumnIfMissing(m, debts, debts.interestMode);
        await _addColumnIfMissing(m, debts, debts.paymentFrequency);
        await _addColumnIfMissing(m, debts, debts.reminderEnabled);
        await _addColumnIfMissing(m, debts, debts.reminderDaysBefore);
        await _addColumnIfMissing(m, debts, debts.cardId);
      }
      if (from < 20) {
        await _addColumnIfMissing(m, debts, debts.upfrontFeeMode);
        await _addColumnIfMissing(m, debtPayments, debtPayments.installmentIndex);
      }
      if (from < 21) {
        if (await _hasSchemaObject('table', cards.actualTableName)) {
          await _addColumnIfMissing(m, cards, cards.creditLimit);
          await _addColumnIfMissing(m, cards, cards.billingDay);
          await _addColumnIfMissing(m, cards, cards.dueDay);
        }
        await _createTableIfMissing(m, paylaterEntries);
        await _createTableIfMissing(m, paylaterPayments);
        await _createIndexIfMissing(m, idxPaylaterEntriesCardId);
        await _createIndexIfMissing(m, idxPaylaterEntriesCycle);
        await _createIndexIfMissing(m, idxPaylaterEntriesTransactionId);
        await _createIndexIfMissing(m, idxPaylaterPaymentsCardId);
        await _createIndexIfMissing(m, idxPaylaterPaymentsCycle);
        await _createIndexIfMissing(m, idxPaylaterPaymentsTransferGroup);
      }
      if (from < 22) {
        if (await _hasSchemaObject('table', paylaterEntries.actualTableName)) {
          await _addColumnIfMissing(
            m,
            paylaterEntries,
            paylaterEntries.principalAmount,
          );
          await _addColumnIfMissing(
            m,
            paylaterEntries,
            paylaterEntries.interestFeeAmount,
          );
          await customStatement('''
            UPDATE paylater_entries
            SET principal_amount = amount, interest_fee_amount = 0
            WHERE principal_amount = 0 AND interest_fee_amount = 0 AND amount > 0
          ''');
        }
        if (await _hasSchemaObject('table', paylaterPayments.actualTableName)) {
          await _addColumnIfMissing(
            m,
            paylaterPayments,
            paylaterPayments.principalPaid,
          );
          await _addColumnIfMissing(
            m,
            paylaterPayments,
            paylaterPayments.interestPaid,
          );
          await customStatement('''
            UPDATE paylater_payments
            SET principal_paid = amount, interest_paid = 0
            WHERE principal_paid = 0 AND interest_paid = 0 AND amount > 0
          ''');
        }
      }
      if (from < 23 && await _hasTable('transactions')) {
        await _addColumnIfMissing(
          m,
          transactions,
          transactions.parentTransferGroupId,
        );
        await _createIndexIfMissing(
          m,
          idxTransactionsParentTransferGroupId,
        );
      }
      if (from < 24 && await _hasTable('transactions')) {
        await _addColumnIfMissing(
          m,
          transactions,
          transactions.nature,
        );
        await _createIndexIfMissing(
          m,
          idxTransactionsNature,
        );
      }
      if (from < 25 && await _hasTable('paylater_payments')) {
        await _addColumnIfMissing(
          m,
          paylaterPayments,
          paylaterPayments.interestTransactionId,
        );
      }
      if (from < 26) {
        if (await _hasTable(savingsGoals.actualTableName)) {
          await _addColumnIfMissing(
            m,
            savingsGoals,
            savingsGoals.defaultCardId,
          );
        }
        await _createTableIfMissing(m, savingsEntries);
        await _createIndexIfMissing(m, idxSavingsEntriesGoalId);
        await _createIndexIfMissing(m, idxSavingsEntriesCardId);
        await _createIndexIfMissing(m, idxSavingsEntriesOccurredAt);
      }
      if (from < 27) {
        if (await _hasTable(debts.actualTableName)) {
          await _addColumnIfMissing(m, debts, debts.transactionId);
        }
        if (await _hasTable(debtPayments.actualTableName)) {
          await _addColumnIfMissing(m, debtPayments, debtPayments.transactionId);
        }
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
      await customStatement('PRAGMA synchronous = NORMAL');
    },
  );

  Future<void> _migrateBudgetsToV14(Migrator m) async {
    if (!await _hasSchemaObject('table', budgets.actualTableName)) {
      await m.createTable(budgets);
      await _createTableIfMissing(m, budgetCategories);
      await _createIndexIfMissing(m, idxBudgetsYearMonth);
      await _createIndexIfMissing(m, idxBudgetsDateRange);
      await _createIndexIfMissing(m, idxBudgetCategoriesBudgetId);
      await _createIndexIfMissing(m, idxBudgetCategoriesCategoryId);
      return;
    }

    if (await _hasColumn(budgets.actualTableName, 'title')) {
      await _createTableIfMissing(m, budgetCategories);
      await _createIndexIfMissing(m, idxBudgetsYearMonth);
      await _createIndexIfMissing(m, idxBudgetsDateRange);
      await _createIndexIfMissing(m, idxBudgetCategoriesBudgetId);
      await _createIndexIfMissing(m, idxBudgetCategoriesCategoryId);
      return;
    }

    await customStatement('ALTER TABLE budgets RENAME TO budgets_v13_legacy');
    await customStatement('DROP INDEX IF EXISTS idx_budgets_year_month');
    await m.createTable(budgets);
    await _createTableIfMissing(m, budgetCategories);
    await _createIndexIfMissing(m, idxBudgetsYearMonth);
    await _createIndexIfMissing(m, idxBudgetsDateRange);
    await _createIndexIfMissing(m, idxBudgetCategoriesBudgetId);
    await _createIndexIfMissing(m, idxBudgetCategoriesCategoryId);

    await customStatement('''
      INSERT INTO budgets (
        id, title, note, icon_key, color_hex, period_kind,
        input_amount, custom_days, year, month, start_date, end_date,
        limit_amount, created_at, updated_at
      )
      SELECT
        b.id,
        COALESCE(c.name, 'Budget'),
        NULL,
        COALESCE(c.icon_key, 'wallet'),
        NULL,
        'monthly',
        b.limit_amount,
        NULL,
        b.year,
        b.month,
        NULL,
        NULL,
        b.limit_amount,
        b.created_at,
        b.updated_at
      FROM budgets_v13_legacy b
      LEFT JOIN categories c ON c.id = b.category_id
    ''');

    await customStatement('''
      INSERT OR IGNORE INTO budget_categories (budget_id, category_id)
      SELECT id, category_id FROM budgets_v13_legacy
    ''');

    await customStatement('DROP TABLE budgets_v13_legacy');
  }

  Future<void> _migrateBudgetsToV15(Migrator m) async {
    await _addColumnIfMissing(m, budgets, budgets.isActive);
    await _addColumnIfMissing(m, budgets, budgets.alertEnabled);
    await _addColumnIfMissing(m, budgets, budgets.alertThresholdPercent);
    await _createIndexIfMissing(m, idxBudgetsIsActive);

    final now = DateTime.now();
    final rows = await select(budgets).get();
    for (final row in rows) {
      if (row.periodKind == 'range') continue;
      final rowYear = row.year;
      final rowMonth = row.month;
      if (rowYear == null || rowMonth == null) continue;

      final startUtc = DateTime(rowYear, rowMonth, 1).toUtc();
      final isPastMonth = rowYear < now.year ||
          (rowYear == now.year && rowMonth < now.month);
      final endUtc =
          isPastMonth ? DateTime(rowYear, rowMonth + 1, 1).toUtc() : null;

      await (update(budgets)..where((b) => b.id.equals(row.id))).write(
        BudgetsCompanion(
          limitAmount: Value(row.inputAmount),
          startDate: Value(startUtc),
          endDate: Value(endUtc),
          year: const Value(null),
          month: const Value(null),
        ),
      );
    }
  }

  Future<bool> _hasSchemaObject(String type, String name) async {
    final rows = await customSelect(
      'SELECT 1 FROM sqlite_master WHERE type = ? AND name = ? LIMIT 1',
      variables: [Variable.withString(type), Variable.withString(name)],
    ).get();
    return rows.isNotEmpty;
  }

  Future<void> _createTableIfMissing(
    Migrator m,
    TableInfo<Table, dynamic> table,
  ) async {
    if (await _hasSchemaObject('table', table.actualTableName)) return;
    await m.createTable(table);
  }

  Future<void> _createIndexIfMissing(Migrator m, Index index) async {
    if (await _hasSchemaObject('index', index.entityName)) return;
    await m.createIndex(index);
  }

  Future<bool> _hasTable(String tableName) async {
    final rows = await customSelect(
      'SELECT name FROM sqlite_master WHERE type = ? AND name = ?',
      variables: [Variable.withString('table'), Variable.withString(tableName)],
    ).get();
    return rows.isNotEmpty;
  }

  Future<bool> _hasColumn(String tableName, String columnName) async {
    final rows = await customSelect('PRAGMA table_info("$tableName")').get();
    return rows.any((row) => row.read<String>('name') == columnName);
  }

  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo<Table, dynamic> table,
    GeneratedColumn<Object> column,
  ) async {
    if (await _hasColumn(table.actualTableName, column.name)) return;
    await m.addColumn(table, column);
  }

  Future<int> _defaultCashCardId() async {
    final existing = await (select(cards)
          ..where((c) => c.kind.equalsValue(CardKind.cash))
          ..orderBy([(c) => OrderingTerm.asc(c.id)])
          ..limit(1))
        .getSingleOrNull();
    if (existing != null) return existing.id;

    final first = await (select(cards)
          ..orderBy([(c) => OrderingTerm.asc(c.id)])
          ..limit(1))
        .getSingleOrNull();
    if (first != null) return first.id;

    await _seedDefaultCards();
    final created = await (select(cards)
          ..orderBy([(c) => OrderingTerm.asc(c.id)])
          ..limit(1))
        .getSingle();
    return created.id;
  }

  Future<void> _seedDefaultCards() async {
    final existingCount = await (select(cards)..limit(1)).get();
    if (existingCount.isNotEmpty) return;

    final now = DateTime.now().toUtc();
    final defaults = <CardsCompanion>[
      CardsCompanion.insert(
        name: 'Cash',
        kind: CardKind.cash,
        initialBalance: const Value(0),
        colorHex: 0xFF2E6F4E,
        iconKey: 'payments',
        isDefault: const Value(true),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
      CardsCompanion.insert(
        name: 'Tabungan',
        kind: CardKind.savings,
        initialBalance: const Value(0),
        colorHex: 0xFF3B6EA5,
        iconKey: 'savings',
        isDefault: const Value(true),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    ];

    await batch((b) {
      b.insertAll(cards, defaults);
    });
  }

  Future<void> _seedDefaultCategories() async {
    final existingRows = await select(categories).get();
    final existingByKey = <(TransactionType, String), Category>{
      for (final row in existingRows)
        (row.type, row.name.trim().toLowerCase()): row,
    };

    final defaults = <CategoriesCompanion>[
      // Expense categories
      CategoriesCompanion.insert(
        name: 'Makan & Minum',
        description: const Value('Sarapan, makan siang, makan malam, dan masak di rumah'),
        type: TransactionType.expense,
        iconKey: 'restaurant',
        colorHex: 0xFFF2A7A0,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Jajan',
        description: const Value('Camilan, street food, dan kudapan ringan'),
        type: TransactionType.expense,
        iconKey: 'cookie',
        colorHex: 0xFFF6C28B,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Kopi & Nongkrong',
        description: const Value('Ngopi di kafe, teh, boba, dan kumpul santai'),
        type: TransactionType.expense,
        iconKey: 'coffee',
        colorHex: 0xFFD9A982,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Transport',
        description: const Value('Ojek online, angkot, bus, kereta, dan taksi'),
        type: TransactionType.expense,
        iconKey: 'directions_bus',
        colorHex: 0xFF9AC5DB,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Bensin & Parkir',
        description: const Value('Isi BBM, tol, parkir, dan cuci kendaraan'),
        type: TransactionType.expense,
        iconKey: 'fuel',
        colorHex: 0xFF8AB8C9,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Belanja',
        description: const Value('Kebutuhan harian, baju, dan barang pribadi'),
        type: TransactionType.expense,
        iconKey: 'shopping_bag',
        colorHex: 0xFFD7A8C8,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Groceries',
        description: const Value('Belanja bulanan, sayur, buah, dan bahan dapur'),
        type: TransactionType.expense,
        iconKey: 'shopping_cart',
        colorHex: 0xFFB8CFA0,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Tagihan',
        description: const Value('Listrik, air, cicilan, dan tagihan rutin lainnya'),
        type: TransactionType.expense,
        iconKey: 'receipt_long',
        colorHex: 0xFFC5B4E3,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Internet & Pulsa',
        description: const Value('Paket data, Wi-Fi rumah, dan pulsa telepon'),
        type: TransactionType.expense,
        iconKey: 'wifi',
        colorHex: 0xFF9FB4E8,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Tempat Tinggal',
        description: const Value('Kos, kontrakan, IPL, dan perawatan rumah'),
        type: TransactionType.expense,
        iconKey: 'home',
        colorHex: 0xFFD6BFA5,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Kesehatan',
        description: const Value('Obat, dokter, vitamin, dan perawatan medis'),
        type: TransactionType.expense,
        iconKey: 'health',
        colorHex: 0xFF98D4C5,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Perawatan Diri',
        description: const Value('Skincare, potong rambut, laundry, dan spa'),
        type: TransactionType.expense,
        iconKey: 'sparkles',
        colorHex: 0xFFF2B6CE,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Hiburan',
        description: const Value('Bioskop, streaming, game, konser, dan hobi'),
        type: TransactionType.expense,
        iconKey: 'music',
        colorHex: 0xFFE5B3E0,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Pendidikan',
        description: const Value('Buku, kursus, seminar, dan perlengkapan belajar'),
        type: TransactionType.expense,
        iconKey: 'book',
        colorHex: 0xFFA3BFE6,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Hadiah & Donasi',
        description: const Value('Kado, traktiran, zakat, infaq, dan sedekah'),
        type: TransactionType.expense,
        iconKey: 'heart',
        colorHex: 0xFFF4A8B8,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Liburan & Travel',
        description: const Value('Tiket perjalanan, penginapan, dan oleh-oleh'),
        type: TransactionType.expense,
        iconKey: 'plane',
        colorHex: 0xFF8ECAE6,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Lainnya',
        description: const Value('Pengeluaran lain yang belum masuk kategori khusus'),
        type: TransactionType.expense,
        iconKey: 'more_horiz',
        colorHex: 0xFFC9B8B0,
        isDefault: const Value(true),
      ),
      // Income categories
      CategoriesCompanion.insert(
        name: 'Gaji',
        description: const Value('Penghasilan tetap bulanan dari pekerjaan utama'),
        type: TransactionType.income,
        iconKey: 'account_balance_wallet',
        colorHex: 0xFF97C9A6,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Bonus',
        description: const Value('THR, insentif kinerja, dan komisi tambahan'),
        type: TransactionType.income,
        iconKey: 'star',
        colorHex: 0xFFA8D5BA,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Freelance',
        description: const Value('Proyek sampingan, jasa, dan honor lepas'),
        type: TransactionType.income,
        iconKey: 'briefcase',
        colorHex: 0xFF8CC5B8,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Usaha & Jualan',
        description: const Value('Omzet toko, reseller, dan keuntungan bisnis'),
        type: TransactionType.income,
        iconKey: 'store',
        colorHex: 0xFFB4D9A0,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Investasi & Dividen',
        description: const Value('Bunga tabungan, dividen, kupon, dan profit aset'),
        type: TransactionType.income,
        iconKey: 'trending_up',
        colorHex: 0xFF93C9C0,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Cashback & Refund',
        description: const Value('Pengembalian dana, promo cashback, dan reimburse'),
        type: TransactionType.income,
        iconKey: 'coins',
        colorHex: 0xFFD9CC8E,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Hadiah',
        description: const Value('Angpao, uang saku, atau pemberian dari orang terdekat'),
        type: TransactionType.income,
        iconKey: 'card_giftcard',
        colorHex: 0xFFF4B6C2,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Lainnya',
        description: const Value('Pemasukan lain yang belum masuk kategori khusus'),
        type: TransactionType.income,
        iconKey: 'more_horiz',
        colorHex: 0xFFC9B8B0,
        isDefault: const Value(true),
      ),
    ];

    final toInsert = <CategoriesCompanion>[];
    final toFillDescription = <(int, String)>[];

    for (final item in defaults) {
      final key = (item.type.value, item.name.value.trim().toLowerCase());
      final existing = existingByKey[key];
      if (existing == null) {
        toInsert.add(item);
      } else if ((existing.description == null || existing.description!.isEmpty) &&
          item.description.present &&
          item.description.value != null) {
        toFillDescription.add((existing.id, item.description.value!));
      }
    }

    if (toInsert.isNotEmpty) {
      await batch((b) {
        b.insertAll(categories, toInsert);
      });
    }
    for (final (id, desc) in toFillDescription) {
      await (update(categories)..where((c) => c.id.equals(id))).write(
        CategoriesCompanion(description: Value(desc)),
      );
    }
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'mihuu_db');
  }
}

final _persistentAppDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final isDemoMode = ref.watch(demoModeProvider);
  if (!isDemoMode) {
    return ref.watch(_persistentAppDatabaseProvider);
  }
  // Mode Pamer intentionally uses a separate in-memory executor alongside
  // the persistent `mihuu_db` instance so both remain completely isolated.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final demoDb = AppDatabase(NativeDatabase.memory(), seedDemoDatabase);
  ref.onDispose(demoDb.close);
  return demoDb;
}
