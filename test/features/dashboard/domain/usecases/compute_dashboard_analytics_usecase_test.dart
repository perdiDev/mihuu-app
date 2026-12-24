import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_dashboard_analytics_usecase.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

void main() {
  const useCase = ComputeDashboardAnalyticsUseCase();
  final now = DateTime(2026, 12, 23, 12);

  const food = CategoryEntity(
    id: 1,
    name: 'Makan & Minum',
    type: TransactionKind.expense,
    iconKey: 'restaurant',
    colorHex: 0xFFF2A7A0,
    isDefault: true,
  );
  const shopping = CategoryEntity(
    id: 2,
    name: 'Belanja',
    type: TransactionKind.expense,
    iconKey: 'shopping_bag',
    colorHex: 0xFFD7A8C8,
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

  test('computes cashflow totals and sorted expense breakdown', () {
    final analytics = useCase([
      tx(1, salary, 1000000, TransactionKind.income),
      tx(2, food, 100000, TransactionKind.expense),
      tx(3, shopping, 300000, TransactionKind.expense),
      tx(4, food, 100000, TransactionKind.expense),
    ]);

    expect(analytics.totalIncome, 1000000);
    expect(analytics.totalExpense, 500000);
    expect(analytics.netBalance, 500000);
    expect(analytics.incomeCount, 1);
    expect(analytics.expenseCount, 3);
    expect(analytics.totalCount, 4);

    expect(analytics.topExpenseCategory?.categoryName, 'Belanja');
    expect(analytics.expenseBreakdown.first.sharePercent, 60);
    expect(analytics.expenseBreakdown.first.transactionCount, 1);
    expect(analytics.expenseBreakdown.last.categoryName, 'Makan & Minum');
    expect(analytics.expenseBreakdown.last.sharePercent, 40);
    expect(analytics.expenseBreakdown.last.transactionCount, 2);
  });
}
