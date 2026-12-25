import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_dashboard_analytics_usecase.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_period_comparison_usecase.dart';
import 'package:mihuu/features/dashboard/domain/usecases/generate_dashboard_insights_usecase.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

TransactionEntity _tx({
  required int id,
  required String title,
  required TransactionKind type,
  required int amount,
  required DateTime occurredAt,
  int categoryId = 1,
  String categoryName = 'Makan',
}) {
  return TransactionEntity(
    id: id,
    title: title,
    amount: amount,
    type: type,
    categoryId: categoryId,
    categoryName: categoryName,
    cardId: 1,
    occurredAt: occurredAt,
    createdAt: occurredAt,
  );
}

void main() {
  const useCase = GenerateDashboardInsightsUseCase();

  test('computes weekday vs weekend shares accurately', () {
    final summary = useCase.computeWeekdayWeekend([
      // Monday
      _tx(
        id: 1,
        title: 'Kopi',
        type: TransactionKind.expense,
        amount: 30000,
        occurredAt: DateTime(2026, 6, 15),
      ),
      // Saturday
      _tx(
        id: 2,
        title: 'Dinner',
        type: TransactionKind.expense,
        amount: 70000,
        occurredAt: DateTime(2026, 6, 20),
      ),
    ]);

    expect(summary.weekdayExpense, 30000);
    expect(summary.weekendExpense, 70000);
    expect(summary.weekdaySharePercent, 30);
    expect(summary.weekendSharePercent, 70);
  });

  test('groups top merchants case-insensitively and sorts by total amount', () {
    final merchants = useCase.computeTopMerchants([
      _tx(
        id: 1,
        title: 'Kopi Kenangan',
        type: TransactionKind.expense,
        amount: 25000,
        occurredAt: DateTime(2026, 6, 15),
      ),
      _tx(
        id: 2,
        title: 'kopi kenangan',
        type: TransactionKind.expense,
        amount: 30000,
        occurredAt: DateTime(2026, 6, 16),
      ),
      _tx(
        id: 3,
        title: 'Indomaret',
        type: TransactionKind.expense,
        amount: 40000,
        occurredAt: DateTime(2026, 6, 17),
      ),
    ]);

    expect(merchants.length, 2);
    expect(merchants.first.name, 'Kopi Kenangan');
    expect(merchants.first.totalAmount, 55000);
    expect(merchants.first.count, 2);
  });

  test('generates rule-based insights from comparison and patterns', () {
    final txs = [
      _tx(
        id: 1,
        title: 'Gaji',
        type: TransactionKind.income,
        amount: 5000000,
        occurredAt: DateTime(2026, 6, 1),
        categoryId: 10,
        categoryName: 'Gaji',
      ),
      _tx(
        id: 2,
        title: 'Kopi',
        type: TransactionKind.expense,
        amount: 1000000,
        occurredAt: DateTime(2026, 6, 20), // Saturday
      ),
    ];
    final analytics = const ComputeDashboardAnalyticsUseCase().call(txs);
    const comparison = PeriodComparisonResult(
      currentIncome: 5000000,
      previousIncome: 5000000,
      currentExpense: 1000000,
      previousExpense: 2000000,
    );

    final insights = useCase(
      analytics: analytics,
      transactions: txs,
      comparison: comparison,
    );

    expect(insights, isNotEmpty);
    expect(insights.any((i) => i.title.contains('turun 50%')), isTrue);
    expect(insights.any((i) => i.title.contains('Rasio tabungan 80%')), isTrue);
  });
}
