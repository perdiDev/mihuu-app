import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/budget/domain/entities/budget_entity.dart';
import 'package:mihuu/features/budget/domain/usecases/compute_budget_summary_usecase.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_split_entity.dart';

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
  const coffee = CategoryEntity(
    id: 4,
    name: 'Kopi',
    type: TransactionKind.expense,
    iconKey: 'coffee',
    colorHex: 0xFFB08968,
    isDefault: false,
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

  BudgetEntity budget(
    int id,
    String title,
    List<CategoryEntity> categories,
    int limit, {
    BudgetPeriodKind periodKind = BudgetPeriodKind.monthly,
    DateTime? startDate,
    DateTime? endDate,
    bool isActive = true,
    bool alertEnabled = true,
    int alertThresholdPercent = 80,
  }) =>
      BudgetEntity(
        id: id,
        title: title,
        iconKey: 'wallet',
        periodKind: periodKind,
        inputAmount: limit,
        startDate: startDate,
        endDate: endDate,
        limitAmount: limit,
        isActive: isActive,
        alertEnabled: alertEnabled,
        alertThresholdPercent: alertThresholdPercent,
        categories: categories,
        createdAt: now,
        updatedAt: now,
      );

  TransactionEntity tx(
    int id,
    CategoryEntity category,
    int amount,
    TransactionKind type, {
    DateTime? occurredAt,
    List<TransactionSplitEntity> splits = const [],
  }) =>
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
        occurredAt: occurredAt ?? now,
        createdAt: now,
        splits: splits,
      );

  test('daily budget counts today only while monthly counts the month', () {
    final items = useCase.evaluateBudgets(
      budgets: [
        budget(
          1,
          'Makan Harian',
          [food],
          50000,
          periodKind: BudgetPeriodKind.daily,
        ),
        budget(2, 'Makan Bulanan', [food], 1000000),
      ],
      transactions: [
        tx(1, food, 40000, TransactionKind.expense, occurredAt: now),
        tx(
          2,
          food,
          100000,
          TransactionKind.expense,
          occurredAt: DateTime(2026, 12, 22, 18), // yesterday
        ),
        tx(3, salary, 5000000, TransactionKind.income, occurredAt: now),
      ],
      now: now,
    );

    final daily = items.firstWhere((i) => i.budget.id == 1);
    final monthly = items.firstWhere((i) => i.budget.id == 2);

    expect(daily.spentAmount, 40000);
    expect(daily.usagePercent, 80);
    expect(daily.isNearLimit, isTrue);
    expect(daily.isOverBudget, isFalse);

    expect(monthly.spentAmount, 140000);
    expect(monthly.usagePercent, 14);
    expect(monthly.isNearLimit, isFalse);
  });

  test('uses split portions and ignores parent category when splits exist', () {
    final items = useCase.evaluateBudgets(
      budgets: [
        budget(1, 'Makan', [food], 100000),
        budget(2, 'Transport', [transport], 100000),
      ],
      transactions: [
        tx(
          1,
          food,
          100000,
          TransactionKind.expense,
          splits: const [
            TransactionSplitEntity(categoryId: 1, amount: 60000),
            TransactionSplitEntity(categoryId: 2, amount: 40000),
          ],
        ),
      ],
      now: now,
    );

    final foodItem = items.firstWhere((i) => i.budget.id == 1);
    final transportItem = items.firstWhere((i) => i.budget.id == 2);
    expect(foodItem.spentAmount, 60000);
    expect(transportItem.spentAmount, 40000);
  });

  test('multi-category budget sums all selected categories', () {
    final item = useCase.evaluateSingleBudget(
      budget: budget(1, 'Hidup Harian', [food, transport, coffee], 500000),
      transactions: [
        tx(1, food, 100000, TransactionKind.expense),
        tx(2, transport, 50000, TransactionKind.expense),
        tx(3, coffee, 25000, TransactionKind.expense),
      ],
      referenceDate: now,
    );

    expect(item.spentAmount, 175000);
    expect(item.remainingAmount, 325000);
  });

  test('range budget only counts transactions inside its window', () {
    final item = useCase.evaluateSingleBudget(
      budget: budget(
        1,
        'Liburan',
        [food],
        1000000,
        periodKind: BudgetPeriodKind.range,
        startDate: DateTime(2026, 12, 25),
        endDate: DateTime(2027, 1, 6),
      ),
      transactions: [
        tx(1, food, 100000, TransactionKind.expense,
            occurredAt: DateTime(2026, 12, 24, 23, 59)),
        tx(2, food, 200000, TransactionKind.expense,
            occurredAt: DateTime(2026, 12, 25, 0, 0)),
        tx(3, food, 300000, TransactionKind.expense,
            occurredAt: DateTime(2027, 1, 5, 23, 59)),
        tx(4, food, 400000, TransactionKind.expense,
            occurredAt: DateTime(2027, 1, 6, 0, 0)),
      ],
      referenceDate: now,
    );

    expect(item.spentAmount, 500000);
  });

  test('computeMonthlyAnalyticsSummary counts all active over-limit budgets but monthly limits only',
      () {
    final summary = useCase.computeMonthlyAnalyticsSummary(
      budgets: [
        budget(1, 'Makan Harian', [food], 50000,
            periodKind: BudgetPeriodKind.daily),
        budget(2, 'Transport Bulanan', [transport], 200000,
            periodKind: BudgetPeriodKind.monthly),
        budget(3, 'Paused', [coffee], 50000, isActive: false),
      ],
      transactions: [
        tx(1, food, 60000, TransactionKind.expense, occurredAt: now),
        tx(2, transport, 50000, TransactionKind.expense, occurredAt: now),
        tx(3, coffee, 90000, TransactionKind.expense, occurredAt: now),
      ],
      year: 2026,
      month: 12,
      now: now,
    );

    expect(summary.totalLimit, 200000); // monthly active only
    expect(summary.totalSpent, 50000); // monthly active only
    expect(summary.overBudgetCount, 1); // daily active budget is over limit
  });

  test('returns empty list when budgets are empty', () {
    final items = useCase.evaluateBudgets(
      budgets: const [],
      transactions: const [],
      now: now,
    );
    expect(items, isEmpty);
  });
}
