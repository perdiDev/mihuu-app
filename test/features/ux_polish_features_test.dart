import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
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

      final b1 = await db.into(db.budgets).insert(
            BudgetsCompanion.insert(
              title: 'Budget Kopi',
              inputAmount: 100000,
              year: const Value(2026),
              month: const Value(12),
              limitAmount: 100000,
            ),
          );
      await db.into(db.budgetCategories).insert(
            BudgetCategoriesCompanion.insert(
              budgetId: b1,
              categoryId: sourceId,
            ),
          );
      final b2 = await db.into(db.budgets).insert(
            BudgetsCompanion.insert(
              title: 'Budget Minum',
              inputAmount: 200000,
              year: const Value(2026),
              month: const Value(12),
              limitAmount: 200000,
            ),
          );
      await db.into(db.budgetCategories).insert(
            BudgetCategoriesCompanion.insert(
              budgetId: b2,
              categoryId: targetId,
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

      // D11: Both budgets stay independent, limits are NOT summed, and
      // sourceId links are replaced with targetId without duplicates.
      final allBudgets = await db.select(db.budgets).get();
      expect(allBudgets.length, 2);
      final b1After = allBudgets.firstWhere((b) => b.id == b1);
      final b2After = allBudgets.firstWhere((b) => b.id == b2);
      expect(b1After.limitAmount, 100000);
      expect(b2After.limitAmount, 200000);

      final b1Links = await (db.select(db.budgetCategories)
            ..where((bc) => bc.budgetId.equals(b1)))
          .get();
      expect(b1Links.map((l) => l.categoryId).toList(), [targetId]);

      final b2Links = await (db.select(db.budgetCategories)
            ..where((bc) => bc.budgetId.equals(b2)))
          .get();
      expect(b2Links.map((l) => l.categoryId).toList(), [targetId]);
    });
  });
}
