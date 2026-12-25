import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/dashboard/domain/entities/analytics_period.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_cashflow_runway.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_spend_projection_usecase.dart';
import 'package:mihuu/features/dashboard/domain/usecases/smart_cashflow_forecaster.dart';
import 'package:mihuu/features/recurring/domain/entities/recurring_entity.dart';
import 'package:mihuu/features/subscriptions/domain/entities/subscription_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

TransactionEntity _tx({
  required int id,
  required int amount,
  required DateTime occurredAt,
  TransactionKind type = TransactionKind.expense,
}) {
  return TransactionEntity(
    id: id,
    title: 'Tx $id',
    amount: amount,
    type: type,
    categoryId: 1,
    cardId: 1,
    occurredAt: occurredAt,
    createdAt: occurredAt,
  );
}

RecurringTransactionEntity _rec({
  required int id,
  required String title,
  required int amount,
  required DateTime nextDueDate,
  TransactionKind type = TransactionKind.expense,
  RecurringPeriod frequency = RecurringPeriod.monthly,
  bool isActive = true,
  int cardId = 1,
}) {
  return RecurringTransactionEntity(
    id: id,
    title: title,
    amount: amount,
    type: type,
    categoryId: 1,
    cardId: cardId,
    frequency: frequency,
    nextDueDate: nextDueDate,
    isActive: isActive,
    createdAt: DateTime(2026, 1, 1),
  );
}

SubscriptionEntity _sub({
  required int id,
  required String name,
  required int amount,
  required DateTime nextBillingDate,
  SubscriptionCycle cycle = SubscriptionCycle.monthly,
  bool isActive = true,
  bool isFreeTrial = false,
}) {
  return SubscriptionEntity(
    id: id,
    name: name,
    amount: amount,
    billingCycle: cycle,
    isFreeTrial: isFreeTrial,
    nextBillingDate: nextBillingDate,
    isActive: isActive,
    createdAt: DateTime(2026, 1, 1),
  );
}

void main() {
  group('SmartCashflowForecaster', () {
    test('expands active recurring and paid subscriptions, skipping trials and inactive', () {
      final events = SmartCashflowForecaster.expandScheduledEvents(
        startInclusive: DateTime(2026, 4, 11),
        endInclusive: DateTime(2026, 4, 30),
        recurring: [
          _rec(
            id: 1,
            title: 'Kos',
            amount: 1500000,
            nextDueDate: DateTime(2026, 4, 15),
          ),
          _rec(
            id: 2,
            title: 'Gaji',
            amount: 8000000,
            type: TransactionKind.income,
            nextDueDate: DateTime(2026, 4, 25),
          ),
          _rec(
            id: 3,
            title: 'Nonaktif',
            amount: 500000,
            isActive: false,
            nextDueDate: DateTime(2026, 4, 20),
          ),
        ],
        subscriptions: [
          _sub(
            id: 1,
            name: 'Netflix',
            amount: 54000,
            nextBillingDate: DateTime(2026, 4, 18),
          ),
          _sub(
            id: 2,
            name: 'Trial App',
            amount: 99000,
            isFreeTrial: true,
            nextBillingDate: DateTime(2026, 4, 19),
          ),
          _sub(
            id: 3,
            name: 'Paused Sub',
            amount: 50000,
            isActive: false,
            nextBillingDate: DateTime(2026, 4, 22),
          ),
        ],
      );

      expect(events.map((e) => e.title), ['Kos', 'Netflix', 'Gaji']);
    });

    test('filters recurring by cardId and omits subscriptions when card is filtered', () {
      final events = SmartCashflowForecaster.expandScheduledEvents(
        startInclusive: DateTime(2026, 4, 11),
        endInclusive: DateTime(2026, 4, 30),
        filterCardId: 2,
        recurring: [
          _rec(
            id: 1,
            title: 'Card 1 bill',
            amount: 100000,
            cardId: 1,
            nextDueDate: DateTime(2026, 4, 15),
          ),
          _rec(
            id: 2,
            title: 'Card 2 bill',
            amount: 200000,
            cardId: 2,
            nextDueDate: DateTime(2026, 4, 16),
          ),
        ],
        subscriptions: [
          _sub(
            id: 1,
            name: 'Spotify',
            amount: 54990,
            nextBillingDate: DateTime(2026, 4, 17),
          ),
        ],
      );

      expect(events.length, 1);
      expect(events.first.title, 'Card 2 bill');
    });

    test('detects weekday vs weekend spend difference when sample is sufficient', () {
      final txs = <TransactionEntity>[];
      var id = 1;
      // 2026-04-01 (Wed) to 2026-04-14 (Tue) -> 10 weekdays, 4 weekend days
      for (var day = 1; day <= 14; day++) {
        final date = DateTime(2026, 4, day);
        final isWeekend = DayTypeSpendProfile.isWeekend(date);
        txs.add(
          _tx(
            id: id++,
            amount: isWeekend ? 200000 : 50000,
            occurredAt: date,
          ),
        );
      }

      final profile = SmartCashflowForecaster.computeDayTypeProfile(
        transactions: txs,
        windowStart: DateTime(2026, 4, 1),
        windowEnd: DateTime(2026, 4, 14),
      );

      expect(profile.usesWeightedSplit, isTrue);
      expect(profile.weekdayDailyAverage, 50000);
      expect(profile.weekendDailyAverage, 200000);
    });
  });

  group('ComputeSpendProjectionUseCase with smart forecast', () {
    test('adds upcoming recurring bills and paid subscriptions to projection', () {
      const useCase = ComputeSpendProjectionUseCase();
      final now = DateTime(2026, 4, 10);
      final period = AnalyticsPeriod.month(now);
      final txs = [
        for (var day = 1; day <= 10; day++)
          _tx(id: day, amount: 100000, occurredAt: DateTime(2026, 4, day)),
      ];

      final result = useCase(
        period: period,
        transactions: txs,
        now: now,
        budgetLimit: 3200000,
        recurring: [
          _rec(
            id: 1,
            title: 'Internet',
            amount: 350000,
            nextDueDate: DateTime(2026, 4, 20),
          ),
          _rec(
            id: 2,
            title: 'Bonus',
            amount: 500000,
            type: TransactionKind.income,
            nextDueDate: DateTime(2026, 4, 25),
          ),
        ],
        subscriptions: [
          _sub(
            id: 1,
            name: 'Netflix',
            amount: 54000,
            nextBillingDate: DateTime(2026, 4, 15),
          ),
        ],
      );

      expect(result, isNotNull);
      expect(result!.usedSmartForecast, isTrue);
      expect(result.upcomingBillsAmount, 404000);
      expect(result.upcomingIncomeAmount, 500000);
      expect(result.billCount, 2);
      // 1,000,000 spent + 20 * 100,000 variable + 404,000 bills = 3,404,000
      expect(result.projectedExpense, 3404000);
      expect(result.projectedBudgetDelta, 204000);
      expect(result.isOverBudgetProjected, isTrue);
    });
  });

  group('CashflowRunwayCalculator with smart forecast', () {
    test('shortens runway when a large recurring bill is due soon', () {
      final now = DateTime(2026, 4, 10);
      final txs = [
        for (var i = 0; i < 14; i++)
          _tx(
            id: i + 1,
            amount: 100000,
            occurredAt: now.subtract(Duration(days: i)),
          ),
      ];

      final baseline = CashflowRunwayCalculator.compute(
        currentBalance: 1500000,
        recentTransactions: txs,
        now: now,
        windowDays: 14,
      );

      final smart = CashflowRunwayCalculator.compute(
        currentBalance: 1500000,
        recentTransactions: txs,
        now: now,
        windowDays: 14,
        recurring: [
          _rec(
            id: 1,
            title: 'Sewa Kos',
            amount: 1000000,
            nextDueDate: DateTime(2026, 4, 13),
          ),
        ],
      );

      expect(baseline.daysRemaining, 15);
      expect(smart.usedSmartForecast, isTrue);
      expect(smart.billCount, 1);
      expect(smart.upcomingBillsTotal, 1000000);
      expect(smart.daysRemaining, lessThan(baseline.daysRemaining!));
      expect(smart.daysRemaining, 5);
    });
  });
}
