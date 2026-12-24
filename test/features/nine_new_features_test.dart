import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_spending_clock_usecase.dart';
import 'package:mihuu/features/price_book/data/repositories/price_book_repository.dart';
import 'package:mihuu/features/price_book/domain/entities/price_book_entry_entity.dart';
import 'package:mihuu/features/promo_calculator/domain/promo_calculator.dart';
import 'package:mihuu/features/reconcile/domain/reconcile_calculation.dart';
import 'package:mihuu/features/shopping_list/data/repositories/shopping_list_repository.dart';
import 'package:mihuu/features/shopping_list/domain/entities/shopping_item_entity.dart';
import 'package:mihuu/features/special_dates/data/repositories/special_dates_repository.dart';
import 'package:mihuu/features/special_dates/domain/entities/special_date_entity.dart';
import 'package:mihuu/features/subscriptions/data/repositories/subscriptions_repository.dart';
import 'package:mihuu/features/subscriptions/domain/entities/subscription_entity.dart';
import 'package:mihuu/features/time_capsule/data/repositories/time_capsule_repository.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

void main() {
  group('Domain logic', () {
    test('PromoCalculator compares stacked vs flat discount', () {
      final stacked = PromoCalculator.calculateStacked(
        originalPrice: 100000,
        firstPercent: 20,
        secondPercent: 10,
      );
      expect(stacked.finalPrice, 72000);
      expect(stacked.totalDiscount, 28000);

      final flat = PromoCalculator.calculateStacked(
        originalPrice: 100000,
        flatDiscount: 15000,
      );
      expect(flat.finalPrice, 85000);
    });

    test('PromoCalculator compares unit price safely with integers', () {
      final cmp = PromoCalculator.compareUnitPrice(
        priceA: 18000,
        sizeA: 250,
        priceB: 32000,
        sizeB: 500,
      );
      expect(cmp.cheaperOption, 'B');
      expect(cmp.pricePerUnitA, 7200);
      expect(cmp.pricePerUnitB, 6400);
      expect(cmp.savingsPercent, 11);
    });

    test('ReconcileCalculation detects surplus, shortage, and balanced', () {
      final surplus = ReconcileCalculation.compute(
        recordedBalance: 100000,
        actualBalance: 125000,
      );
      expect(surplus.isSurplus, isTrue);
      expect(surplus.absoluteDifference, 25000);

      final shortage = ReconcileCalculation.compute(
        recordedBalance: 100000,
        actualBalance: 80000,
      );
      expect(shortage.isShortage, isTrue);
      expect(shortage.absoluteDifference, 20000);

      final balanced = ReconcileCalculation.compute(
        recordedBalance: 100000,
        actualBalance: 100000,
      );
      expect(balanced.isBalanced, isTrue);
    });

    test('ComputeSpendingClockUseCase identifies sore peak', () {
      final now = DateTime(2026, 12, 10);
      TransactionEntity makeTx(int id, int hour, int amount) {
        return TransactionEntity(
          id: id,
          title: 'Jajan $id',
          amount: amount,
          type: TransactionKind.expense,
          categoryId: 1,
          cardId: 1,
          occurredAt: DateTime(now.year, now.month, now.day, hour),
          createdAt: now,
        );
      }

      final result = const ComputeSpendingClockUseCase()([
        makeTx(1, 16, 30000),
        makeTx(2, 15, 25000),
        makeTx(3, 9, 10000),
      ]);
      expect(result.peakBucket?.label, 'Sore');
      expect(result.totalTransactions, 3);
      expect(result.totalExpense, 65000);
    });

    test('SubscriptionEntity computes annual cost and H-2 free trial alert', () {
      final now = DateTime(2026, 12, 23);
      final sub = SubscriptionEntity(
        id: 1,
        name: 'Spotify',
        amount: 55000,
        billingCycle: SubscriptionCycle.monthly,
        isFreeTrial: true,
        trialEndsAt: DateTime(2026, 12, 25),
        nextBillingDate: DateTime(2026, 12, 25),
        isActive: true,
        createdAt: now,
      );
      expect(sub.annualCost, 660000);
      expect(sub.isTrialEndingSoon(now), isTrue);
      expect(sub.trialDaysRemaining(now), 2);
    });

    test('SpecialDateEntity matches date and computes daysUntil', () {
      final d = SpecialDateEntity(
        id: 1,
        title: 'Ultah',
        kind: SpecialDateKind.birthday,
        month: 12,
        day: 25,
        message: 'Selamat ulang tahun!',
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      );
      expect(d.matchesDate(DateTime(2026, 12, 25)), isTrue);
      expect(d.matchesDate(DateTime(2026, 12, 24)), isFalse);
      expect(d.daysUntil(DateTime(2026, 12, 23)), 2);
    });

    test('PriceBookItemSummary groups entries and finds cheapest/trend', () {
      final summaries = PriceBookItemSummary.groupEntries([
        PriceBookEntryEntity(
          id: 1,
          itemName: 'Kopi',
          storeName: 'Toko A',
          price: 20000,
          recordedAt: DateTime(2026, 12, 1),
        ),
        PriceBookEntryEntity(
          id: 2,
          itemName: 'kopi',
          storeName: 'Toko B',
          price: 25000,
          recordedAt: DateTime(2026, 12, 10),
        ),
      ]);
      expect(summaries.length, 1);
      expect(summaries.first.cheapest.storeName, 'Toko A');
      expect(summaries.first.trend, PriceTrend.up);
    });

    test('ShoppingListTotals sums checked items accurately', () {
      final now = DateTime(2026, 12, 23);
      final totals = ShoppingListTotals.fromItems([
        ShoppingItemEntity(
          id: 1,
          listName: 'Belanja',
          name: 'Susu',
          estimatedPrice: 20000,
          quantity: 2,
          isChecked: true,
          createdAt: now,
        ),
        ShoppingItemEntity(
          id: 2,
          listName: 'Belanja',
          name: 'Roti',
          estimatedPrice: 15000,
          quantity: 1,
          isChecked: false,
          createdAt: now,
        ),
      ]);
      expect(totals.checkedItems, 1);
      expect(totals.checkedTotal, 40000);
      expect(totals.estimatedAllTotal, 55000);
    });
  });

  group('Drift v8 repositories', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('CRUD round-trip for new v8 tables', () async {
      final specialRepo = SpecialDatesRepository(db);
      await specialRepo.addSpecialDate(
        title: 'Anniversary',
        kind: SpecialDateKind.anniversary,
        month: 5,
        day: 14,
        message: 'Happy anniversary!',
      );
      expect((await specialRepo.watchAll().first).length, 1);

      final capsuleRepo = TimeCapsuleRepository(db);
      await capsuleRepo.createCapsule(
        title: 'Target 2027',
        message: 'Semoga tabungan tercapai!',
        targetAmount: 10000000,
        unlockAt: DateTime(2027, 6, 1),
      );
      expect((await capsuleRepo.watchAll().first).length, 1);

      final subRepo = SubscriptionsRepository(db);
      await subRepo.addSubscription(
        name: 'Canva Pro',
        amount: 95000,
        billingCycle: SubscriptionCycle.monthly,
        isFreeTrial: true,
        trialEndsAt: DateTime(2026, 12, 25),
        nextBillingDate: DateTime(2026, 12, 25),
      );
      expect((await subRepo.watchAll().first).first.annualCost, 1140000);

      final priceRepo = PriceBookRepository(db);
      await priceRepo.addEntry(
        itemName: 'Sunscreen',
        storeName: 'Shopee',
        price: 55000,
        unitLabel: '50ml',
      );
      expect((await priceRepo.watchAll().first).length, 1);

      final shopRepo = ShoppingListRepository(db);
      final id = await shopRepo.addItem(
        name: 'Telur',
        estimatedPrice: 28000,
        quantity: 1,
      );
      await shopRepo.toggleChecked(id, isChecked: true);
      expect((await shopRepo.watchAll().first).first.isChecked, isTrue);
      await shopRepo.clearChecked();
      expect(await shopRepo.watchAll().first, isEmpty);
    });
  });
}
