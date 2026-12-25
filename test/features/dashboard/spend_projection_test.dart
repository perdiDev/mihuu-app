import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/dashboard/domain/entities/analytics_period.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_spend_projection_usecase.dart';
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

void main() {
  const useCase = ComputeSpendProjectionUseCase();

  test('computes linear projection and budget delta for ongoing month', () {
    final now = DateTime(2026, 4, 10); // 10 of 30 days elapsed
    final period = AnalyticsPeriod.month(now);
    final txs = [
      _tx(id: 1, amount: 500000, occurredAt: DateTime(2026, 4, 2)),
      _tx(id: 2, amount: 500000, occurredAt: DateTime(2026, 4, 9)),
      _tx(
        id: 3,
        amount: 3000000,
        occurredAt: DateTime(2026, 4, 1),
        type: TransactionKind.income,
      ),
    ];

    final result = useCase(
      period: period,
      transactions: txs,
      now: now,
      budgetLimit: 2500000,
    );

    expect(result, isNotNull);
    expect(result!.elapsedDays, 10);
    expect(result.totalDays, 30);
    expect(result.remainingDays, 20);
    expect(result.currentExpense, 1000000);
    expect(result.dailyAverageExpense, 100000);
    expect(result.projectedExpense, 3000000);
    expect(result.projectedBudgetDelta, 500000);
    expect(result.isOverBudgetProjected, isTrue);
    expect(result.progressPercent, 33);
  });

  test('returns null for past or rolling periods', () {
    final now = DateTime(2026, 4, 10);
    final txs = [
      _tx(id: 1, amount: 100000, occurredAt: DateTime(2026, 3, 15)),
    ];

    expect(
      useCase(
        period: AnalyticsPeriod.month(DateTime(2026, 3, 1)),
        transactions: txs,
        now: now,
      ),
      isNull,
    );
    expect(
      useCase(
        period: AnalyticsPeriod.last7Days(now),
        transactions: txs,
        now: now,
      ),
      isNull,
    );
  });

  test('returns null when there are no expenses', () {
    final now = DateTime(2026, 4, 10);
    final txs = [
      _tx(
        id: 1,
        amount: 1000000,
        occurredAt: DateTime(2026, 4, 2),
        type: TransactionKind.income,
      ),
    ];

    expect(
      useCase(
        period: AnalyticsPeriod.month(now),
        transactions: txs,
        now: now,
      ),
      isNull,
    );
  });
}
