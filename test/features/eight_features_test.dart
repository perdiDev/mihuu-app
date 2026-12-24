import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/core/utils/reality_check.dart';
import 'package:mihuu/features/dashboard/domain/entities/monthly_wrapped_data.dart';
import 'package:mihuu/features/decision_helper/domain/safe_to_spend_calculator.dart';
import 'package:mihuu/features/savings/domain/entities/savings_goal_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';
import 'package:mihuu/features/warranty/data/repositories/tracked_items_repository.dart';
import 'package:mihuu/features/warranty/domain/entities/tracked_item_entity.dart';

void main() {
  group('RealityCheckHelper', () {
    test('formats integer equivalent properly', () {
      expect(
        RealityCheckHelper.formatEquivalent(
          amount: 250000,
          label: 'gelas es kopi',
          unitPrice: 20000,
        ),
        'Setara 12 gelas es kopi',
      );
      expect(
        RealityCheckHelper.formatEquivalent(
          amount: 125000,
          label: 'porsi ayam geprek',
          unitPrice: 25000,
        ),
        'Setara 5 porsi ayam geprek',
      );
    });

    test('returns null when amount is smaller than unit price or invalid', () {
      expect(
        RealityCheckHelper.formatEquivalent(
          amount: 15000,
          label: 'gelas es kopi',
          unitPrice: 20000,
        ),
        isNull,
      );
      expect(
        RealityCheckHelper.formatEquivalent(
          amount: 50000,
          label: '   ',
          unitPrice: 20000,
        ),
        isNull,
      );
    });
  });

  group('SavingsGoalEntity sinking fund countdown', () {
    test('computes ceiling daily and weekly amounts', () {
      final now = DateTime(2026, 12, 1);
      final goal = SavingsGoalEntity(
        id: 1,
        name: 'Pajak Motor',
        targetAmount: 400000,
        currentAmount: 100000,
        iconKey: 'target',
        colorHex: 0xFF2E6F4E,
        targetDate: DateTime(2026, 12, 11),
        isCompleted: false,
        createdAt: now,
        updatedAt: now,
      );

      expect(goal.remainingAmount, 300000);
      expect(goal.daysRemaining(now), 10);
      expect(goal.dailyTargetAmount(now), 30000);
      // 10 days -> ceil(10/7) = 2 weeks -> 150000/week
      expect(goal.weeklyTargetAmount(now), 150000);
    });

    test('returns null when completed or no targetDate', () {
      final now = DateTime(2026, 12, 1);
      final completed = SavingsGoalEntity(
        id: 2,
        name: 'Done',
        targetAmount: 100000,
        currentAmount: 100000,
        iconKey: 'target',
        colorHex: 0xFF2E6F4E,
        targetDate: DateTime(2026, 12, 10),
        isCompleted: true,
        createdAt: now,
        updatedAt: now,
      );
      expect(completed.dailyTargetAmount(now), isNull);
      expect(completed.weeklyTargetAmount(now), isNull);
    });
  });

  group('SafeToSpendCalculator', () {
    test('uses remaining budget when budget is set', () {
      final now = DateTime(2026, 12, 22); // 10 days remaining incl. 22nd
      final sts = SafeToSpendCalculator.computeDailySafeToSpend(
        budgetRemaining: 500000,
        hasBudget: true,
        monthlyBalance: 2000000,
        now: now,
      );
      expect(sts, 50000);
    });

    test('falls back to monthly balance when no budget set', () {
      final now = DateTime(2026, 12, 22); // 10 days remaining incl. 22nd
      final sts = SafeToSpendCalculator.computeDailySafeToSpend(
        budgetRemaining: 0,
        hasBudget: false,
        monthlyBalance: 350000,
        now: now,
      );
      expect(sts, 35000);
    });

    test('returns 0 when pool is non-positive', () {
      final now = DateTime(2026, 12, 22);
      final sts = SafeToSpendCalculator.computeDailySafeToSpend(
        budgetRemaining: -10000,
        hasBudget: true,
        monthlyBalance: 100000,
        now: now,
      );
      expect(sts, 0);
    });
  });

  group('TrackedItemsRepository (in-memory Drift v7)', () {
    late AppDatabase db;
    late TrackedItemsRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = TrackedItemsRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('inserts, archives, and deletes tracked warranty item', () async {
      final id = await repo.addItem(
        name: 'Headphone',
        kind: TrackedItemKind.warranty,
        purchaseDate: DateTime(2026, 12, 1),
        expiryDate: DateTime(2027, 12, 1),
        note: 'Toko Resmi',
      );

      var items = await repo.watchAll().first;
      expect(items.length, 1);
      expect(items.first.name, 'Headphone');
      expect(items.first.kind, TrackedItemKind.warranty);
      expect(items.first.isArchived, isFalse);

      await repo.setArchived(id, archived: true);
      items = await repo.watchAll().first;
      expect(items.first.isArchived, isTrue);

      await repo.deleteItem(id);
      items = await repo.watchAll().first;
      expect(items, isEmpty);
    });
  });

  group('buildMonthlyWrapped noSpendDays', () {
    test('counts unique expense days properly', () {
      final now = DateTime.now();
      final wrapped = buildMonthlyWrapped(
        monthLabel: 'Bulan Ini',
        transactions: [
          TransactionEntity(
            id: 1,
            title: 'Kopi',
            amount: 20000,
            type: TransactionKind.expense,
            categoryId: 1,
            cardId: 1,
            occurredAt: DateTime(now.year, now.month, 1),
            createdAt: now,
          ),
          TransactionEntity(
            id: 2,
            title: 'Gaji',
            amount: 5000000,
            type: TransactionKind.income,
            categoryId: 1,
            cardId: 1,
            occurredAt: DateTime(now.year, now.month, 1),
            createdAt: now,
          ),
        ],
      );
      expect(wrapped.noSpendDays, (now.day - 1).clamp(0, 31));
    });
  });
}
