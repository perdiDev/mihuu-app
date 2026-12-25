import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_dashboard_analytics_usecase.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_period_comparison_usecase.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

TransactionEntity _tx({
  required int id,
  required TransactionKind type,
  required int amount,
  int categoryId = 1,
  String? categoryName,
}) {
  return TransactionEntity(
    id: id,
    title: 'Tx $id',
    amount: amount,
    type: type,
    categoryId: categoryId,
    categoryName: categoryName,
    cardId: 1,
    occurredAt: DateTime(2026, 6, 15),
    createdAt: DateTime(2026, 6, 15),
  );
}

void main() {
  group('ComputePeriodComparisonUseCase', () {
    const useCase = ComputePeriodComparisonUseCase();

    test('computes integer deltas and rounded percent changes', () {
      final result = useCase(
        currentTransactions: [
          _tx(id: 1, type: TransactionKind.income, amount: 6000000),
          _tx(id: 2, type: TransactionKind.expense, amount: 2500000),
        ],
        previousTransactions: [
          _tx(id: 3, type: TransactionKind.income, amount: 5000000),
          _tx(id: 4, type: TransactionKind.expense, amount: 2000000),
        ],
      );

      expect(result.hasPreviousData, isTrue);
      expect(result.incomeDelta, 1000000);
      expect(result.expenseDelta, 500000);
      expect(result.netDelta, 500000);
      expect(result.incomePercentChange, 20);
      expect(result.expensePercentChange, 25);
      expect(result.netPercentChange, 17);
    });

    test('returns null percent change when previous value is zero', () {
      final result = useCase(
        currentTransactions: [
          _tx(id: 1, type: TransactionKind.income, amount: 3000000),
        ],
        previousTransactions: const [],
      );

      expect(result.hasPreviousData, isFalse);
      expect(result.incomePercentChange, isNull);
      expect(result.expensePercentChange, isNull);
      expect(result.netPercentChange, isNull);
    });
  });

  group('ComputeDashboardAnalyticsUseCase incomeBreakdown', () {
    const useCase = ComputeDashboardAnalyticsUseCase();

    test('groups and sorts income categories with integer sharePercent', () {
      final analytics = useCase([
        _tx(
          id: 1,
          type: TransactionKind.income,
          amount: 7500000,
          categoryId: 10,
          categoryName: 'Gaji',
        ),
        _tx(
          id: 2,
          type: TransactionKind.income,
          amount: 2500000,
          categoryId: 11,
          categoryName: 'Bonus',
        ),
      ]);

      expect(analytics.incomeBreakdown.length, 2);
      expect(analytics.incomeBreakdown.first.categoryName, 'Gaji');
      expect(analytics.incomeBreakdown.first.sharePercent, 75);
      expect(analytics.incomeBreakdown.last.categoryName, 'Bonus');
      expect(analytics.incomeBreakdown.last.sharePercent, 25);
    });
  });
}
