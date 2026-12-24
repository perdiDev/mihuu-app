import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_dashboard_summary_usecase.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

TransactionEntity _tx({
  required int id,
  required int amount,
  required TransactionKind type,
  required DateTime occurredAt,
  DateTime? createdAt,
}) {
  return TransactionEntity(
    id: id,
    title: 'Tx $id',
    amount: amount,
    type: type,
    categoryId: 1,
    cardId: 1,
    occurredAt: occurredAt,
    createdAt: createdAt ?? occurredAt,
  );
}

void main() {
  const useCase = ComputeDashboardSummaryUseCase();

  test('returns zeros and empty list when there are no transactions', () {
    final summary = useCase(const []);

    expect(summary.balance, 0);
    expect(summary.totalIncome, 0);
    expect(summary.totalExpense, 0);
    expect(summary.recentTransactions, isEmpty);
  });

  test('computes integer income, expense, and balance accurately', () {
    final baseDate = DateTime(2026, 12, 10);
    final summary = useCase([
      _tx(
        id: 1,
        amount: 5000000,
        type: TransactionKind.income,
        occurredAt: baseDate,
      ),
      _tx(
        id: 2,
        amount: 250000,
        type: TransactionKind.expense,
        occurredAt: baseDate.add(const Duration(days: 1)),
      ),
      _tx(
        id: 3,
        amount: 125000,
        type: TransactionKind.expense,
        occurredAt: baseDate.add(const Duration(days: 2)),
      ),
    ]);

    expect(summary.totalIncome, 5000000);
    expect(summary.totalExpense, 375000);
    expect(summary.balance, 4625000);
  });

  test('limits recentTransactions to 5 newest items', () {
    final transactions = List.generate(
      7,
      (index) => _tx(
        id: index + 1,
        amount: 10000 * (index + 1),
        type: TransactionKind.expense,
        occurredAt: DateTime(2026, 12, index + 1),
      ),
    );

    final summary = useCase(transactions);

    expect(summary.recentTransactions.length, 5);
    expect(
      summary.recentTransactions.map((t) => t.id).toList(),
      [7, 6, 5, 4, 3],
    );
  });
}
