import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/budget/domain/entities/budget_entity.dart';
import 'package:mihuu/features/budget/domain/repositories/budget_repository.dart';
import 'package:mihuu/features/budget/domain/usecases/budget_math.dart';
import 'package:mihuu/features/budget/domain/usecases/save_budget_usecase.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';

class _FakeBudgetRepository implements BudgetRepository {
  final List<BudgetDraft> created = [];
  final List<BudgetEntity> all = [];

  @override
  Future<int> createBudget(BudgetDraft draft) async {
    created.add(draft);
    return created.length;
  }

  @override
  Future<void> deleteBudget(int id) async {}

  @override
  Future<List<BudgetEntity>> getAllBudgetsOnce() async => all;

  @override
  Future<void> setBudgetActive({
    required int id,
    required bool isActive,
  }) async {}

  @override
  Future<void> updateBudget({
    required int id,
    required BudgetDraft draft,
  }) async {}

  @override
  Stream<List<BudgetEntity>> watchAllBudgets() => Stream.value(all);

  @override
  Stream<BudgetEntity?> watchBudgetById(int id) => Stream.value(
        all.cast<BudgetEntity?>().firstWhere(
              (b) => b?.id == id,
              orElse: () => null,
            ),
      );
}

void main() {
  const food = CategoryEntity(
    id: 1,
    name: 'Makan',
    type: TransactionKind.expense,
    iconKey: 'restaurant',
    colorHex: 0xFFF2A7A0,
    isDefault: true,
  );

  final now = DateTime(2026, 12, 23, 14, 30);

  BudgetEntity makeBudget({
    BudgetPeriodKind periodKind = BudgetPeriodKind.monthly,
    int inputAmount = 500000,
    int? customDays,
    DateTime? startDate,
    DateTime? endDate,
    bool isActive = true,
    bool alertEnabled = true,
    int alertThresholdPercent = 80,
  }) =>
      BudgetEntity(
        id: 1,
        title: 'Test',
        iconKey: 'wallet',
        periodKind: periodKind,
        inputAmount: inputAmount,
        customDays: customDays,
        startDate: startDate,
        endDate: endDate,
        limitAmount: inputAmount,
        isActive: isActive,
        alertEnabled: alertEnabled,
        alertThresholdPercent: alertThresholdPercent,
        categories: const [food],
        createdAt: now,
        updatedAt: now,
      );

  group('resolveBudgetWindow', () {
    test('resolves all 6 period kinds and periodOffset', () {
      final daily = resolveBudgetWindow(
        makeBudget(periodKind: BudgetPeriodKind.daily),
        referenceDate: now,
      );
      expect(daily.start, DateTime(2026, 12, 23));
      expect(daily.end, DateTime(2026, 12, 24));

      final prevDaily = resolveBudgetWindow(
        makeBudget(periodKind: BudgetPeriodKind.daily),
        referenceDate: now,
        periodOffset: -1,
      );
      expect(prevDaily.start, DateTime(2026, 12, 22));
      expect(prevDaily.end, DateTime(2026, 12, 23));

      final weekly = resolveBudgetWindow(
        makeBudget(periodKind: BudgetPeriodKind.weekly),
        referenceDate: now, // Wednesday 23 Dec 2026
      );
      expect(weekly.start, DateTime(2026, 12, 21)); // Monday
      expect(weekly.end, DateTime(2026, 12, 28)); // Next Monday

      final monthly = resolveBudgetWindow(
        makeBudget(periodKind: BudgetPeriodKind.monthly),
        referenceDate: now,
      );
      expect(monthly.start, DateTime(2026, 12, 1));
      expect(monthly.end, DateTime(2027, 1, 1));

      final yearly = resolveBudgetWindow(
        makeBudget(periodKind: BudgetPeriodKind.yearly),
        referenceDate: now,
      );
      expect(yearly.start, DateTime(2026, 1, 1));
      expect(yearly.end, DateTime(2027, 1, 1));

      final custom = resolveBudgetWindow(
        makeBudget(
          periodKind: BudgetPeriodKind.customDays,
          customDays: 7,
          startDate: DateTime(2026, 12, 10),
        ),
        referenceDate: DateTime(2026, 12, 23),
      );
      // 13 days since 10 Dec -> cycle index 1 -> [17 Dec, 24 Dec)
      expect(custom.start, DateTime(2026, 12, 17));
      expect(custom.end, DateTime(2026, 12, 24));

      final range = resolveBudgetWindow(
        makeBudget(
          periodKind: BudgetPeriodKind.range,
          startDate: DateTime(2026, 12, 20),
          endDate: DateTime(2027, 1, 5),
        ),
        referenceDate: now,
      );
      expect(range.start, DateTime(2026, 12, 20));
      expect(range.end, DateTime(2027, 1, 5));
    });

    test('clamps effectiveStart and effectiveEnd to validity window', () {
      final window = resolveBudgetWindow(
        makeBudget(
          periodKind: BudgetPeriodKind.monthly,
          startDate: DateTime(2026, 12, 10),
          endDate: DateTime(2026, 12, 26),
        ),
        referenceDate: DateTime(2026, 12, 15),
      );
      expect(window.start, DateTime(2026, 12, 1));
      expect(window.end, DateTime(2027, 1, 1));
      expect(window.effectiveStart, DateTime(2026, 12, 10));
      expect(window.effectiveEnd, DateTime(2026, 12, 26));
      expect(window.isEmpty, isFalse);

      final emptyWindow = resolveBudgetWindow(
        makeBudget(
          periodKind: BudgetPeriodKind.monthly,
          startDate: DateTime(2026, 12, 10),
          endDate: DateTime(2026, 12, 26),
        ),
        referenceDate: DateTime(2026, 12, 15),
        periodOffset: -1, // November is before startDate
      );
      expect(emptyWindow.isEmpty, isTrue);
    });
  });

  group('evaluateBudgetStatus', () {
    test('evaluates paused, upcoming, ended, and active', () {
      expect(
        evaluateBudgetStatus(
          makeBudget(isActive: false),
          now,
        ),
        BudgetLifecycleStatus.paused,
      );
      expect(
        evaluateBudgetStatus(
          makeBudget(startDate: DateTime(2026, 12, 25)),
          now,
        ),
        BudgetLifecycleStatus.upcoming,
      );
      expect(
        evaluateBudgetStatus(
          makeBudget(endDate: DateTime(2026, 12, 23)), // exclusive midnight
          now,
        ),
        BudgetLifecycleStatus.ended,
      );
      expect(
        evaluateBudgetStatus(
          makeBudget(
            startDate: DateTime(2026, 12, 1),
            endDate: DateTime(2026, 12, 24),
          ),
          now,
        ),
        BudgetLifecycleStatus.active,
      );
    });
  });

  group('SaveBudgetUseCase', () {
    test('validates required fields and alert threshold', () async {
      final repo = _FakeBudgetRepository();
      final save = SaveBudgetUseCase(repo);

      await expectLater(
        () => save(
          title: '   ',
          iconKey: 'wallet',
          periodKind: BudgetPeriodKind.monthly,
          inputAmount: 100000,
          categoryIds: const [1],
        ),
        throwsA(isA<BudgetFailure>()),
      );

      await expectLater(
        () => save(
          title: 'Makan',
          iconKey: 'wallet',
          periodKind: BudgetPeriodKind.monthly,
          inputAmount: 100000,
          categoryIds: const [],
        ),
        throwsA(isA<BudgetFailure>()),
      );

      await expectLater(
        () => save(
          title: 'Liburan',
          iconKey: 'wallet',
          periodKind: BudgetPeriodKind.range,
          inputAmount: 1000000,
          startDate: DateTime(2026, 12, 20),
          endDate: DateTime(2026, 12, 10),
          categoryIds: const [1],
        ),
        throwsA(isA<BudgetFailure>()),
      );

      await expectLater(
        () => save(
          title: 'Makan',
          iconKey: 'wallet',
          periodKind: BudgetPeriodKind.daily,
          inputAmount: 50000,
          categoryIds: const [1],
          alertThresholdPercent: 0,
        ),
        throwsA(isA<BudgetFailure>()),
      );
    });

    test('converts inclusive endDate to exclusive midnight for range and recurring',
        () async {
      final repo = _FakeBudgetRepository();
      final save = SaveBudgetUseCase(repo);

      await save(
        title: 'Liburan',
        iconKey: 'wallet',
        periodKind: BudgetPeriodKind.range,
        inputAmount: 2000000,
        startDate: DateTime(2026, 12, 25, 14, 30),
        endDate: DateTime(2027, 1, 5, 9, 15),
        categoryIds: const [1, 1],
      );

      final rangeDraft = repo.created.first;
      expect(rangeDraft.startDate, DateTime(2026, 12, 25));
      expect(rangeDraft.endDate, DateTime(2027, 1, 6));
      expect(rangeDraft.limitAmount, 2000000);
      expect(rangeDraft.categoryIds, [1]);

      await save(
        title: 'Jajan Harian',
        iconKey: 'wallet',
        periodKind: BudgetPeriodKind.daily,
        inputAmount: 50000,
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 31),
        categoryIds: const [1],
        alertEnabled: true,
        alertThresholdPercent: 90,
      );

      final dailyDraft = repo.created.last;
      expect(dailyDraft.startDate, DateTime(2026, 12, 1));
      expect(dailyDraft.endDate, DateTime(2027, 1, 1));
      expect(dailyDraft.limitAmount, 50000);
      expect(dailyDraft.alertThresholdPercent, 90);
    });
  });
}
