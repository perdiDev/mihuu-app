import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'tables/categories_table.dart';
import 'tables/transactions_table.dart';

export 'tables/categories_table.dart';
export 'tables/transactions_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Categories, Transactions])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedDefaultCategories();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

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
