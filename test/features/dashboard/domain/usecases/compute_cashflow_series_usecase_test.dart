import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_cashflow_series_usecase.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

TransactionEntity _tx({
  required int id,
  required int amount,
  required TransactionKind type,
  required DateTime occurredAt,
  int cardId = 1,
}) {
  return TransactionEntity(
    id: id,
    title: 'Tx $id',
    amount: amount,
    type: type,
    categoryId: 1,
    cardId: cardId,
    occurredAt: occurredAt,
    createdAt: occurredAt,
  );
}

void main() {
  const useCase = ComputeCashflowSeriesUseCase();

  group('ComputeCashflowSeriesUseCase.computeMonthlyCashflow', () {
    test('builds 6 consecutive months across year boundary', () {
      final txs = [
        _tx(
          id: 1,
          amount: 5000000,
          type: TransactionKind.income,
          occurredAt: DateTime(2025, 10, 5),
        ),
        _tx(
          id: 2,
          amount: 2000000,
          type: TransactionKind.expense,
          occurredAt: DateTime(2025, 10, 12),
        ),
        _tx(
          id: 3,
          amount: 1500000,
          type: TransactionKind.expense,
          occurredAt: DateTime(2026, 2, 1),
        ),
        _tx(
          id: 4,
          amount: 4000000,
          type: TransactionKind.income,
          occurredAt: DateTime(2026, 2, 3),
        ),
        // Outside range (before Sep 2025)
        _tx(
          id: 5,
          amount: 9999999,
          type: TransactionKind.income,
          occurredAt: DateTime(2025, 8, 31),
        ),
      ];

      final points = useCase.computeMonthlyCashflow(
        transactions: txs,
        anchorMonth: DateTime(2026, 2),
        monthCount: 6,
      );

      expect(points.length, 6);
      expect(
        points.map((p) => (p.year, p.month)).toList(),
        [
          (2025, 9),
          (2025, 10),
          (2025, 11),
          (2025, 12),
          (2026, 1),
          (2026, 2),
        ],
      );
      expect(points[0].income, 0);
      expect(points[0].expense, 0);
      expect(points[0].savingsRatePercent, isNull);

      expect(points[1].income, 5000000);
      expect(points[1].expense, 2000000);
      expect(points[1].net, 3000000);
      expect(points[1].savingsRatePercent, 60);

      expect(points[5].income, 4000000);
      expect(points[5].expense, 1500000);
      expect(points[5].net, 2500000);
      expect(points[5].savingsRatePercent, 63);
    });

    test('filters by cardId and handles negative savings rate', () {
      final txs = [
        _tx(
          id: 1,
          amount: 100000,
          type: TransactionKind.income,
          occurredAt: DateTime(2026, 3, 2),
          cardId: 1,
        ),
        _tx(
          id: 2,
          amount: 150000,
          type: TransactionKind.expense,
          occurredAt: DateTime(2026, 3, 4),
          cardId: 1,
        ),
        _tx(
          id: 3,
          amount: 500000,
          type: TransactionKind.income,
          occurredAt: DateTime(2026, 3, 5),
          cardId: 2,
        ),
      ];

      final points = useCase.computeMonthlyCashflow(
        transactions: txs,
        anchorMonth: DateTime(2026, 3),
        monthCount: 3,
        cardId: 1,
      );

      final march = points.last;
      expect(march.income, 100000);
      expect(march.expense, 150000);
      expect(march.net, -50000);
      expect(march.savingsRatePercent, -50);
    });
  });

  group('ComputeCashflowSeriesUseCase.computeDayOfWeekBreakdown', () {
    test('aggregates expense amounts and share percentages across 7 weekdays', () {
      // 2026-03-02 is Monday (weekday 1), 2026-03-07 is Saturday (weekday 6)
      final txs = [
        _tx(
          id: 1,
          amount: 100000,
          type: TransactionKind.expense,
          occurredAt: DateTime(2026, 3, 2, 10),
        ),
        _tx(
          id: 2,
          amount: 300000,
          type: TransactionKind.expense,
          occurredAt: DateTime(2026, 3, 7, 14),
        ),
        // Income should be ignored
        _tx(
          id: 3,
          amount: 1000000,
          type: TransactionKind.income,
          occurredAt: DateTime(2026, 3, 3, 9),
        ),
      ];

      final points = useCase.computeDayOfWeekBreakdown(txs);

      expect(points.length, 7);
      expect(points[0].weekday, 1);
      expect(points[0].totalExpense, 100000);
      expect(points[0].transactionCount, 1);
      expect(points[0].sharePercent, 25);

      expect(points[1].totalExpense, 0);
      expect(points[1].sharePercent, 0);

      expect(points[5].weekday, 6);
      expect(points[5].totalExpense, 300000);
      expect(points[5].transactionCount, 1);
      expect(points[5].sharePercent, 75);
    });
  });
}
