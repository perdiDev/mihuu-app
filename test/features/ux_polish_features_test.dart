import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/core/database/tables/categories_table.dart';
import 'package:mihuu/core/theme/currency_formatter.dart';
import 'package:mihuu/features/transactions/data/datasources/transaction_local_datasource.dart';

void main() {
  group('CurrencyFormatter display styles', () {
    test('formats full, noSymbol, and compact styles correctly', () {
      expect(
        CurrencyFormatter.formatWithStyle(25000, AmountDisplayStyle.full),
        'Rp25.000',
      );
      expect(
        CurrencyFormatter.formatWithStyle(25000, AmountDisplayStyle.noSymbol),
        '25.000',
      );
      expect(
        CurrencyFormatter.formatWithStyle(25000, AmountDisplayStyle.compact),
        '25rb',
      );
      expect(
        CurrencyFormatter.formatWithStyle(1500000, AmountDisplayStyle.compact),
        '1,5jt',
      );
      expect(
        CurrencyFormatter.formatWithStyle(2000000000, AmountDisplayStyle.compact),
        '2M',
      );
    });

    test('pairs signed values with explicit + and - symbols', () {
      expect(
        CurrencyFormatter.formatSigned(
          25000,
          isIncome: true,
          style: AmountDisplayStyle.compact,
        ),
        '+25rb',
      );
      expect(
        CurrencyFormatter.formatSigned(
          25000,
          isIncome: false,
          style: AmountDisplayStyle.noSymbol,
        ),
        '-25.000',
      );
    });

    test('falls back to full style for unknown storage key', () {
      expect(AmountDisplayStyle.fromKey('unknown'), AmountDisplayStyle.full);
      expect(AmountDisplayStyle.fromKey(null), AmountDisplayStyle.full);
      expect(
        AmountDisplayStyle.fromKey('compact'),
        AmountDisplayStyle.compact,
      );
    });
  });

  group('TransactionLocalDataSource.mergeCategories', () {
    test('moves transactions, merges overlapping budgets, deletes source', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final ds = TransactionLocalDataSource(db);

      final sourceId = await db.into(db.categories).insert(
            CategoriesCompanion.insert(
              name: 'Kopi Test',
              type: TransactionType.expense,
              iconKey: 'coffee',
              colorHex: 0xFFAA8866,
            ),
          );
      final targetId = await db.into(db.categories).insert(
            CategoriesCompanion.insert(
              name: 'Minuman Test',
              type: TransactionType.expense,
              iconKey: 'utensils',
              colorHex: 0xFF6688AA,
            ),
          );
      final cardId = (await db.select(db.cards).get()).first.id;

      await ds.insertTransaction(
        title: 'Es Kopi Susu',
        amount: 22000,
        type: TransactionType.expense,
        categoryId: sourceId,
        cardId: cardId,
        occurredAt: DateTime(2026, 12, 10),
      );

      await db.into(db.budgets).insert(
            BudgetsCompanion.insert(
              categoryId: sourceId,
              year: 2026,
              month: 12,
              limitAmount: 100000,
            ),
          );
      await db.into(db.budgets).insert(
            BudgetsCompanion.insert(
              categoryId: targetId,
              year: 2026,
              month: 12,
              limitAmount: 200000,
            ),
          );

      final moved = await ds.mergeCategories(
        sourceCategoryId: sourceId,
        targetCategoryId: targetId,
      );

      expect(moved, 1);

      final remainingSource = await (db.select(db.categories)
            ..where((c) => c.id.equals(sourceId)))
          .getSingleOrNull();
      expect(remainingSource, isNull);

      final txs = await (db.select(db.transactions)
            ..where((t) => t.categoryId.equals(targetId)))
          .get();
      expect(txs.length, 1);
      expect(txs.first.title, 'Es Kopi Susu');

      final mergedBudget = await (db.select(db.budgets)
            ..where(
              (b) =>
                  b.categoryId.equals(targetId) &
                  b.year.equals(2026) &
                  b.month.equals(12),
            ))
          .getSingle();
      expect(mergedBudget.limitAmount, 300000);
    });
  });
}
