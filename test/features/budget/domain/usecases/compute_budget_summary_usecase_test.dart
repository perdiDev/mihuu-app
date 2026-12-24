import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/budget/domain/entities/budget_entity.dart';
import 'package:mihuu/features/budget/domain/usecases/compute_budget_summary_usecase.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

void main() {
  const useCase = ComputeBudgetSummaryUseCase();

  const food = CategoryEntity(
    id: 1,
    name: 'Makan & Minum',
    type: TransactionKind.expense,
    iconKey: 'restaurant',
    colorHex: 0xFFF2A7A0,
    isDefault: true,
  );
  const transport = CategoryEntity(
    id: 2,
    name: 'Transport',
    type: TransactionKind.expense,
    iconKey: 'directions_bus',
    colorHex: 0xFF9AC5DB,
    isDefault: true,
  );
  const salary = CategoryEntity(
    id: 3,
    name: 'Gaji',
    type: TransactionKind.income,
    iconKey: 'account_balance_wallet',
    colorHex: 0xFF97C9A6,
    isDefault: true,
  );

  final now = DateTime(2026, 12, 23, 12);

  BudgetEntity budget(int id, CategoryEntity category, int limit) =>
      BudgetEntity(
        id: id,
        categoryId: category.id,
        category: category,
        year: 2026,
        month: 12,
        limitAmount: limit,
        createdAt: now,
        updatedAt: now,
      );

  TransactionEntity tx(
    int id,
    CategoryEntity category,
    int amount,
    TransactionKind type,
  ) =>
      TransactionEntity(
        id: id,
        title: 'Tx $id',
        amount: amount,
        type: type,
        categoryId: category.id,
        cardId: 1,
        categoryName: category.name,
        categoryIconKey: category.iconKey,
        categoryColorHex: category.colorHex,
        occurredAt: now,
        createdAt: now,
      );

  test('computes integer-safe budget usage and ignores income transactions', () {
    final summary = useCase(
      budgets: [
        budget(1, food, 500000),
        budget(2, transport, 200000),
      ],
      transactions: [
        tx(1, food, 600000, TransactionKind.expense),
        tx(2, transport, 50000, TransactionKind.expense),
        tx(3, salary, 5000000, TransactionKind.income),
      ],
    );

    expect(summary.totalLimit, 700000);
    expect(summary.totalSpent, 650000);
    expect(summary.totalRemaining, 50000);
    expect(summary.overallPercent, 93);
    expect(summary.overBudgetCount, 1);

    // Highest usage percent sorted first
    expect(summary.items.first.budget.category.name, 'Makan & Minum');
    expect(summary.items.first.isOverBudget, isTrue);
    expect(summary.items.first.usagePercent, 120);
    expect(summary.items.first.remainingAmount, -100000);

    expect(summary.items.last.budget.category.name, 'Transport');
    expect(summary.items.last.isOverBudget, isFalse);
    expect(summary.items.last.usagePercent, 25);
  });

  test('returns zero summary when budgets are empty', () {
    final summary = useCase(budgets: const [], transactions: const []);
    expect(summary.totalLimit, 0);
    expect(summary.totalSpent, 0);
    expect(summary.overallPercent, 0);
    expect(summary.overBudgetCount, 0);
    expect(summary.items, isEmpty);
  });
}
