import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'tables/arisan_groups_table.dart';
import 'tables/budgets_table.dart';
import 'tables/cards_table.dart';
import 'tables/categories_table.dart';
import 'tables/cooling_off_items_table.dart';
import 'tables/favorite_accounts_table.dart';
import 'tables/price_book_entries_table.dart';
import 'tables/recurring_transactions_table.dart';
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
export 'tables/budgets_table.dart';
export 'tables/cards_table.dart';
export 'tables/categories_table.dart';
export 'tables/cooling_off_items_table.dart';
export 'tables/favorite_accounts_table.dart';
export 'tables/price_book_entries_table.dart';
export 'tables/recurring_transactions_table.dart';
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
    SavingsGoals,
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
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 11;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedDefaultCategories();
      await _seedDefaultCards();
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
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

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
    final defaults = <CategoriesCompanion>[
      // Expense categories
      CategoriesCompanion.insert(
        name: 'Makan & Minum',
        type: TransactionType.expense,
        iconKey: 'restaurant',
        colorHex: 0xFFF2A7A0,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Jajan',
        type: TransactionType.expense,
        iconKey: 'cookie',
        colorHex: 0xFFF6C28B,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Transport',
        type: TransactionType.expense,
        iconKey: 'directions_bus',
        colorHex: 0xFF9AC5DB,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Belanja',
        type: TransactionType.expense,
        iconKey: 'shopping_bag',
        colorHex: 0xFFD7A8C8,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Tagihan',
        type: TransactionType.expense,
        iconKey: 'receipt_long',
        colorHex: 0xFFC5B4E3,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Lainnya',
        type: TransactionType.expense,
        iconKey: 'more_horiz',
        colorHex: 0xFFC9B8B0,
        isDefault: const Value(true),
      ),
      // Income categories
      CategoriesCompanion.insert(
        name: 'Gaji',
        type: TransactionType.income,
        iconKey: 'account_balance_wallet',
        colorHex: 0xFF97C9A6,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Bonus',
        type: TransactionType.income,
        iconKey: 'star',
        colorHex: 0xFFA8D5BA,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Hadiah',
        type: TransactionType.income,
        iconKey: 'card_giftcard',
        colorHex: 0xFFF4B6C2,
        isDefault: const Value(true),
      ),
      CategoriesCompanion.insert(
        name: 'Lainnya',
        type: TransactionType.income,
        iconKey: 'more_horiz',
        colorHex: 0xFFC9B8B0,
        isDefault: const Value(true),
      ),
    ];

    await batch((b) {
      b.insertAll(categories, defaults);
    });
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'mihuu_db');
  }
}

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}
