import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/backup/data/backup_repository.dart';
import 'package:mihuu/features/budget/data/datasources/budget_local_datasource.dart';
import 'package:mihuu/features/budget/domain/entities/budget_entity.dart';
import 'package:mihuu/features/budget/domain/repositories/budget_repository.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('upgrades v13 budgets table to v15 with flexible fields', () async {
    await db.close();
    final legacyDb = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('PRAGMA user_version = 13;');
          rawDb.execute('''
            CREATE TABLE categories (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              description TEXT,
              type TEXT NOT NULL,
              icon_key TEXT NOT NULL,
              color_hex INTEGER NOT NULL,
              is_default INTEGER NOT NULL DEFAULT 0
            );
          ''');
          rawDb.execute('''
            CREATE TABLE budgets (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              category_id INTEGER NOT NULL REFERENCES categories(id),
              year INTEGER NOT NULL,
              month INTEGER NOT NULL,
              limit_amount INTEGER NOT NULL CHECK (limit_amount > 0),
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL,
              UNIQUE (category_id, year, month)
            );
          ''');
          rawDb.execute(
            'CREATE INDEX idx_budgets_year_month ON budgets (year, month);',
          );
          rawDb.execute('''
            INSERT INTO categories (id, name, type, icon_key, color_hex, is_default)
            VALUES (10, 'Makan', 'expense', 'restaurant', 4294092704, 1);
          ''');
          rawDb.execute('''
            INSERT INTO budgets (id, category_id, year, month, limit_amount, created_at, updated_at)
            VALUES (7, 10, 2026, 12, 1500000, 1700000000, 1700000000);
          ''');
        },
      ),
    );

    final rows = await legacyDb.select(legacyDb.budgets).get();
    expect(rows.length, 1);
    expect(rows.first.id, 7);
    expect(rows.first.title, 'Makan');
    expect(rows.first.iconKey, 'restaurant');
    expect(rows.first.limitAmount, 1500000);
    expect(rows.first.inputAmount, 1500000);
    expect(rows.first.periodKind, 'monthly');
    expect(rows.first.year, isNull);
    expect(rows.first.month, isNull);
    expect(rows.first.startDate, isNotNull);
    expect(rows.first.isActive, isTrue);
    expect(rows.first.alertEnabled, isTrue);
    expect(rows.first.alertThresholdPercent, 80);

    final links = await legacyDb.select(legacyDb.budgetCategories).get();
    expect(links.length, 1);
    expect(links.first.budgetId, 7);
    expect(links.first.categoryId, 10);

    await legacyDb.close();
    db = AppDatabase(NativeDatabase.memory());
  });

  test('upgrades v14 daily budget restoring unscaled limit and ending past month',
      () async {
    await db.close();
    final now = DateTime.now();
    final legacyDb = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('PRAGMA user_version = 14;');
          rawDb.execute('''
            CREATE TABLE budgets (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT NOT NULL,
              note TEXT,
              icon_key TEXT NOT NULL DEFAULT 'wallet',
              color_hex INTEGER,
              period_kind TEXT NOT NULL DEFAULT 'monthly',
              input_amount INTEGER NOT NULL CHECK (input_amount > 0),
              custom_days INTEGER,
              year INTEGER,
              month INTEGER,
              start_date INTEGER,
              end_date INTEGER,
              limit_amount INTEGER NOT NULL CHECK (limit_amount > 0),
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE budget_categories (
              budget_id INTEGER NOT NULL,
              category_id INTEGER NOT NULL,
              PRIMARY KEY (budget_id, category_id)
            );
          ''');
          // Past month scaled daily budget -> should restore limit=50000 and set end_date
          rawDb.execute('''
            INSERT INTO budgets (id, title, period_kind, input_amount, year, month, limit_amount, created_at, updated_at)
            VALUES (1, 'Past Daily', 'daily', 50000, 2020, 1, 1550000, 1700000000, 1700000000);
          ''');
          // Current month scaled daily budget -> should restore limit=50000 and keep end_date NULL
          rawDb.execute('''
            INSERT INTO budgets (id, title, period_kind, input_amount, year, month, limit_amount, created_at, updated_at)
            VALUES (2, 'Current Daily', 'daily', 50000, ${now.year}, ${now.month}, 1550000, 1700000000, 1700000000);
          ''');
        },
      ),
    );

    final rows = await (legacyDb.select(legacyDb.budgets)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    expect(rows.length, 2);

    expect(rows[0].limitAmount, 50000);
    expect(rows[0].year, isNull);
    expect(rows[0].month, isNull);
    expect(rows[0].startDate, isNotNull);
    expect(rows[0].endDate, isNotNull);

    expect(rows[1].limitAmount, 50000);
    expect(rows[1].year, isNull);
    expect(rows[1].month, isNull);
    expect(rows[1].startDate, isNotNull);
    expect(rows[1].endDate, isNull);

    await legacyDb.close();
    db = AppDatabase(NativeDatabase.memory());
  });

  test('watchAllBudgets and setBudgetActive update persistence', () async {
    final cats = await (db.select(db.categories)
          ..where((c) => c.type.equalsValue(TransactionType.expense)))
        .get();
    final ds = BudgetLocalDataSource(db);

    final id = await ds.createBudget(
      BudgetDraft(
        title: 'Liburan Akhir Tahun',
        iconKey: 'flight',
        periodKind: BudgetPeriodKind.range,
        inputAmount: 3000000,
        startDate: DateTime(2026, 12, 25),
        endDate: DateTime(2027, 1, 6),
        limitAmount: 3000000,
        categoryIds: [cats.first.id],
      ),
    );

    final initial = await ds.watchAllBudgets().first;
    expect(initial.length, 1);
    expect(initial.first.budget.isActive, isTrue);

    await ds.setBudgetActive(id: id, isActive: false);
    final updated = await ds.watchAllBudgets().first;
    expect(updated.first.budget.isActive, isFalse);
  });

  test('BackupRepository round-trips v15 budgets and skips legacy format',
      () async {
    final cats = await (db.select(db.categories)
          ..where((c) => c.type.equalsValue(TransactionType.expense)))
        .get();
    final ds = BudgetLocalDataSource(db);
    await ds.createBudget(
      BudgetDraft(
        title: 'Harian',
        iconKey: 'wallet',
        periodKind: BudgetPeriodKind.daily,
        inputAmount: 50000,
        limitAmount: 50000,
        isActive: false,
        alertEnabled: true,
        alertThresholdPercent: 90,
        categoryIds: [cats[0].id, cats[1].id],
      ),
    );

    final backupRepo = BackupRepository(db);
    final jsonStr = await backupRepo.buildJsonBackup();
    final res = await backupRepo.restoreFromJsonString(jsonStr);
    expect(res.success, isTrue);

    final restoredBudgets = await db.select(db.budgets).get();
    final restoredLinks = await db.select(db.budgetCategories).get();
    expect(restoredBudgets.length, 1);
    expect(restoredBudgets.first.title, 'Harian');
    expect(restoredBudgets.first.isActive, isFalse);
    expect(restoredBudgets.first.alertEnabled, isTrue);
    expect(restoredBudgets.first.alertThresholdPercent, 90);
    expect(restoredLinks.length, 2);

    // Legacy backup format should skip budgets cleanly.
    final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
    decoded['budgets'] = [
      {'id': 1, 'categoryId': cats[0].id, 'year': 2026, 'month': 12, 'limitAmount': 500000},
    ];
    decoded.remove('budgetCategories');
    final legacyRes = await backupRepo.restoreFromJsonString(jsonEncode(decoded));
    expect(legacyRes.success, isTrue);
    expect(legacyRes.message, contains('format backup lama'));
    expect(await db.select(db.budgets).get(), isEmpty);
  });
}
