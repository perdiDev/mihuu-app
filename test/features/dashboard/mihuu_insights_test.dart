import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_mihuu_insights_usecase.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

TransactionEntity _tx({
  required int id,
  required int amount,
  required TransactionKind type,
  int cardId = 1,
  String? cardName,
  String? tag,
  bool isWorthIt = false,
  String? postPurchaseRating,
}) {
  final now = DateTime(2026, 12, 10, 12, 0);
  return TransactionEntity(
    id: id,
    title: 'Tx $id',
    amount: amount,
    type: type,
    categoryId: 1,
    cardId: cardId,
    cardName: cardName,
    tag: tag,
    isWorthIt: isWorthIt,
    postPurchaseRating: postPurchaseRating,
    occurredAt: now,
    createdAt: now,
  );
}

void main() {
  const useCase = ComputeMihuuInsightsUseCase();

  test('computeWorthIt summarizes worth-it share and ratings for expenses', () {
    final txs = [
      _tx(
        id: 1,
        amount: 60000,
        type: TransactionKind.expense,
        isWorthIt: true,
        postPurchaseRating: 'worth_it',
      ),
      _tx(
        id: 2,
        amount: 40000,
        type: TransactionKind.expense,
        isWorthIt: false,
        postPurchaseRating: 'regret',
      ),
      _tx(
        id: 3,
        amount: 200000,
        type: TransactionKind.income,
        isWorthIt: true,
      ),
    ];

    final summary = useCase.computeWorthIt(txs);

    expect(summary.worthItCount, 1);
    expect(summary.worthItAmount, 60000);
    expect(summary.totalExpenseCount, 2);
    expect(summary.totalExpenseAmount, 100000);
    expect(summary.worthItPercent, 60);
    expect(summary.ratingCounts, {'worth_it': 1, 'regret': 1});
    expect(summary.hasData, isTrue);
  });

  test('computeTagBreakdown groups tags case-insensitively and sorts by amount', () {
    final txs = [
      _tx(id: 1, amount: 30000, type: TransactionKind.expense, tag: 'Kopi'),
      _tx(id: 2, amount: 20000, type: TransactionKind.expense, tag: ' kopi '),
      _tx(id: 3, amount: 50000, type: TransactionKind.expense, tag: 'Travel'),
      _tx(id: 4, amount: 10000, type: TransactionKind.expense, tag: '  '),
    ];

    final result = useCase.computeTagBreakdown(txs);

    expect(result.length, 2);
    expect(result[0].tag, 'Kopi');
    expect(result[0].totalAmount, 50000);
    expect(result[0].count, 2);
    expect(result[0].sharePercent, 50);
    expect(result[1].tag, 'Travel');
    expect(result[1].totalAmount, 50000);
    expect(result[1].sharePercent, 50);
  });

  test('computeCardDistribution groups by cardId with integer sharePercent', () {
    final txs = [
      _tx(
        id: 1,
        amount: 75000,
        type: TransactionKind.expense,
        cardId: 1,
        cardName: 'BCA',
      ),
      _tx(
        id: 2,
        amount: 25000,
        type: TransactionKind.expense,
        cardId: 2,
        cardName: 'Tunai',
      ),
      _tx(
        id: 3,
        amount: 100000,
        type: TransactionKind.income,
        cardId: 1,
        cardName: 'BCA',
      ),
    ];

    final result = useCase.computeCardDistribution(txs);

    expect(result.length, 2);
    expect(result[0].cardId, 1);
    expect(result[0].cardName, 'BCA');
    expect(result[0].totalExpense, 75000);
    expect(result[0].totalIncome, 100000);
    expect(result[0].sharePercent, 75);
    expect(result[1].cardId, 2);
    expect(result[1].sharePercent, 25);
  });
}
