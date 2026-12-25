import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/budget/domain/entities/budget_entity.dart';
import 'package:mihuu/features/budget/domain/usecases/compute_adaptive_budget_recommendations_usecase.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

CategoryEntity _cat(int id, String name) => CategoryEntity(
      id: id,
      name: name,
      type: TransactionKind.expense,
      iconKey: 'utensils',
      colorHex: 0xFF6B8E78,
      isDefault: false,
    );

TransactionEntity _tx({
  required int id,
  required int categoryId,
  required int amount,
  required DateTime occurredAt,
  TransactionKind type = TransactionKind.expense,
  DateTime? deletedAt,
}) {
  return TransactionEntity(
    id: id,
    title: 'Tx $id',
    amount: amount,
    type: type,
    categoryId: categoryId,
    cardId: 1,
    occurredAt: occurredAt,
    createdAt: occurredAt,
    deletedAt: deletedAt,
  );
}

BudgetEntity _monthlyBudget({
  required int id,
  required CategoryEntity category,
  required int limitAmount,
}) {
  final now = DateTime(2026, 12, 1);
  return BudgetEntity(
    id: id,
    title: category.name,
    iconKey: category.iconKey,
    periodKind: BudgetPeriodKind.monthly,
    inputAmount: limitAmount,
    limitAmount: limitAmount,
    categories: [category],
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  const useCase = ComputeAdaptiveBudgetRecommendationsUseCase();
  final now = DateTime(2026, 12, 20);

  group('ComputeAdaptiveBudgetRecommendationsUseCase', () {
    test('computes blended 3-month baseline with +10% headroom and outlier resistance', () {
      final food = _cat(1, 'Makan');
      final recs = useCase(
        transactions: [
          _tx(id: 1, categoryId: 1, amount: 300000, occurredAt: DateTime(2026, 9, 10)),
          _tx(id: 2, categoryId: 1, amount: 320000, occurredAt: DateTime(2026, 10, 10)),
          // Spike in November should be dampened by median weighting
          _tx(id: 3, categoryId: 1, amount: 900000, occurredAt: DateTime(2026, 11, 10)),
        ],
        expenseCategories: [food],
        existingBudgets: const [],
        now: now,
      );

      expect(recs, hasLength(1));
      final rec = recs.first;
      // Sorted: [300k, 320k, 900k], mean = 506666, median = 320000
      // blended = (320000*2 + 506666) ~/ 3 = 382222
      expect(rec.threeMonthAverage, 382222);
      expect(rec.activeMonthsCount, 3);
      expect(rec.isUpdate, isFalse);
      // 382222 * 1.10 = 420444 -> rounded to nearest 25000 = 425000
      expect(rec.recommendedLimit, 425000);
    });

    test('falls back to current month when no prior months exist', () {
      final transport = _cat(2, 'Transport');
      final recs = useCase(
        transactions: [
          _tx(id: 1, categoryId: 2, amount: 50000, occurredAt: DateTime(2026, 12, 5)),
          _tx(id: 2, categoryId: 2, amount: 20000, occurredAt: DateTime(2026, 12, 8)),
        ],
        expenseCategories: [transport],
        existingBudgets: const [],
        now: now,
      );

      expect(recs, hasLength(1));
      expect(recs.first.threeMonthAverage, 70000);
      expect(recs.first.activeMonthsCount, 1);
      // 70000 * 1.10 = 77000 -> nearest 5000 = 75000
      expect(recs.first.recommendedLimit, 75000);
    });

    test('skips budget already calibrated within 10% and suggests update when mismatched', () {
      final coffee = _cat(3, 'Kopi');
      final shop = _cat(4, 'Belanja');
      final recs = useCase(
        transactions: [
          _tx(id: 1, categoryId: 3, amount: 200000, occurredAt: DateTime(2026, 11, 10)),
          _tx(id: 2, categoryId: 4, amount: 600000, occurredAt: DateTime(2026, 11, 10)),
        ],
        expenseCategories: [coffee, shop],
        existingBudgets: [
          // 200k * 1.1 = 220k -> rounded 225k. Existing 220k is within 10% -> skip.
          _monthlyBudget(id: 10, category: coffee, limitAmount: 220000),
          // 600k * 1.1 = 660k -> rounded 650k. Existing 300k is way off -> update.
          _monthlyBudget(id: 11, category: shop, limitAmount: 300000),
        ],
        now: now,
      );

      expect(recs, hasLength(1));
      expect(recs.first.category.id, 4);
      expect(recs.first.isUpdate, isTrue);
      expect(recs.first.existingBudgetId, 11);
      expect(recs.first.currentLimit, 300000);
      expect(recs.first.recommendedLimit, 650000);
    });

    test('ignores income and deleted transactions', () {
      final misc = _cat(5, 'Lainnya');
      final recs = useCase(
        transactions: [
          _tx(
            id: 1,
            categoryId: 5,
            amount: 500000,
            occurredAt: DateTime(2026, 11, 5),
            type: TransactionKind.income,
          ),
          _tx(
            id: 2,
            categoryId: 5,
            amount: 200000,
            occurredAt: DateTime(2026, 11, 6),
            deletedAt: DateTime(2026, 11, 7),
          ),
        ],
        expenseCategories: [misc],
        existingBudgets: const [],
        now: now,
      );

      expect(recs, isEmpty);
    });
  });
}
