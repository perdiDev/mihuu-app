import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/cooling_off/data/repositories/cooling_off_repository.dart';
import 'package:mihuu/features/cooling_off/domain/entities/cooling_off_item.dart';
import 'package:mihuu/features/dashboard/domain/entities/calendar_heatmap_data.dart';
import 'package:mihuu/features/dashboard/domain/entities/monthly_wrapped_data.dart';
import 'package:mihuu/features/gamification/domain/entities/reward_voucher.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_filter.dart';

TransactionEntity _tx({
  required int id,
  required String title,
  required int amount,
  required TransactionKind type,
  required int categoryId,
  required DateTime occurredAt,
  String? note,
  String? tag,
  String? mood,
  String? categoryName,
}) {
  return TransactionEntity(
    id: id,
    title: title,
    amount: amount,
    type: type,
    categoryId: categoryId,
    cardId: 1,
    occurredAt: occurredAt,
    note: note,
    tag: tag,
    mood: mood,
    createdAt: occurredAt,
    categoryName: categoryName,
  );
}

void main() {
  group('TransactionFilter', () {
    final samples = [
      _tx(
        id: 1,
        title: 'Kopi susu',
        amount: 25000,
        type: TransactionKind.expense,
        categoryId: 1,
        categoryName: 'Jajan',
        note: 'Beli sore',
        tag: 'Kantor',
        occurredAt: DateTime(2026, 12, 10),
      ),
      _tx(
        id: 2,
        title: 'Gaji Bulanan',
        amount: 5000000,
        type: TransactionKind.income,
        categoryId: 7,
        categoryName: 'Gaji',
        occurredAt: DateTime(2026, 12, 1),
      ),
      _tx(
        id: 3,
        title: 'Baju Lucu',
        amount: 150000,
        type: TransactionKind.expense,
        categoryId: 4,
        categoryName: 'Belanja',
        mood: 'impulsive',
        occurredAt: DateTime(2026, 12, 15),
      ),
    ];

    test('filters by keyword across title, note, and category', () {
      const f = TransactionFilter(query: 'kopi');
      expect(f.apply(samples).map((e) => e.id).toList(), [1]);

      const fNote = TransactionFilter(query: 'sore');
      expect(fNote.apply(samples).map((e) => e.id).toList(), [1]);
    });

    test('filters by type, category, date range, and amount bounds', () {
      final f = TransactionFilter(
        type: TransactionKind.expense,
        categoryIds: const {4},
        startDate: DateTime(2026, 12, 12),
        endDate: DateTime(2026, 12, 20),
        minAmount: 100000,
        maxAmount: 200000,
      );
      expect(f.activeFilterCount, 4);
      expect(f.apply(samples).map((e) => e.id).toList(), [3]);
    });
  });

  group('buildCalendarHeatmap', () {
    test('classifies no-spend, normal, high, and future days', () {
      final txs = [
        _tx(
          id: 1,
          title: 'Sarapan',
          amount: 20000,
          type: TransactionKind.expense,
          categoryId: 1,
          occurredAt: DateTime(2026, 12, 1),
        ),
        _tx(
          id: 2,
          title: 'Belanja Bulanan',
          amount: 300000,
          type: TransactionKind.expense,
          categoryId: 4,
          occurredAt: DateTime(2026, 12, 3),
        ),
      ];

      final map = buildCalendarHeatmap(
        year: 2026,
        month: 12,
        transactions: txs,
        today: DateTime(2026, 12, 5),
      );

      expect(map.days[0].level, DaySpendLevel.normal); // day 1: 20k
      expect(map.days[1].level, DaySpendLevel.noSpend); // day 2: 0
      expect(map.days[2].level, DaySpendLevel.high); // day 3: 300k
      expect(map.days[5].level, DaySpendLevel.future); // day 6: future
      expect(map.noSpendDayCount, 3); // days 2, 4, 5
    });
  });

  group('RewardVoucher', () {
    test('unlocks based on streak and transaction count', () {
      final iceCream = defaultRewardVouchers
          .firstWhere((v) => v.id == 'ice_cream')
          .resolve(
            currentStreak: 1,
            longestStreak: 1,
            totalTransactions: 3,
          );
      expect(iceCream.isUnlocked, isTrue);

      final massage = defaultRewardVouchers
          .firstWhere((v) => v.id == 'massage_15')
          .resolve(
            currentStreak: 4,
            longestStreak: 6,
            totalTransactions: 20,
          );
      expect(massage.isUnlocked, isFalse);
    });
  });

  group('buildMonthlyWrapped', () {
    test('computes saved total, top category, and impulsive count', () {
      final wrapped = buildMonthlyWrapped(
        monthLabel: 'Desember 2026',
        nickname: 'Alya',
        transactions: [
          _tx(
            id: 1,
            title: 'Gaji',
            amount: 1000000,
            type: TransactionKind.income,
            categoryId: 7,
            categoryName: 'Gaji',
            occurredAt: DateTime(2026, 12, 1),
          ),
          _tx(
            id: 2,
            title: 'Kopi',
            amount: 50000,
            type: TransactionKind.expense,
            categoryId: 2,
            categoryName: 'Jajan',
            mood: 'impulsive',
            occurredAt: DateTime(2026, 12, 2),
          ),
          _tx(
            id: 3,
            title: 'Makan Malam',
            amount: 150000,
            type: TransactionKind.expense,
            categoryId: 1,
            categoryName: 'Makan & Minum',
            occurredAt: DateTime(2026, 12, 3),
          ),
        ],
      );

      expect(wrapped.netSaved, 800000);
      expect(wrapped.topCategoryName, 'Makan & Minum');
      expect(wrapped.topCategoryAmount, 150000);
      expect(wrapped.impulsiveCount, 1);
      expect(wrapped.impulsiveAmount, 50000);
      expect(wrapped.appreciationMessage, contains('Alya'));
    });
  });

  group('CoolingOffRepository', () {
    late AppDatabase db;
    late CoolingOffRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = CoolingOffRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('adds cooling-off item and marks resisted', () async {
      final id = await repo.addItem(
        name: 'Sepatu Baru',
        price: 450000,
        durationHours: 24,
        note: 'Lagi promo',
      );
      var items = await repo.watchAll().first;
      expect(items.length, 1);
      expect(items.first.status, CoolingOffStatus.waiting);
      expect(items.first.price, 450000);

      await repo.markStatus(id, CoolingOffStatus.resisted);
      items = await repo.watchAll().first;
      expect(items.first.status, CoolingOffStatus.resisted);
      expect(items.first.resolvedAt, isNotNull);
    });
  });
}
