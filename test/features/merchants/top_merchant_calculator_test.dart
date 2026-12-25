import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/merchants/domain/top_merchant_calculator.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

void main() {
  TransactionEntity tx({
    required int id,
    required String title,
    required int amount,
    required DateTime occurredAt,
    TransactionKind type = TransactionKind.expense,
  }) {
    return TransactionEntity(
      id: id,
      title: title,
      amount: amount,
      type: type,
      categoryId: 1,
      cardId: 1,
      occurredAt: occurredAt,
      createdAt: occurredAt,
    );
  }

  test('groups fuzzy-matched merchant typos and branch names together', () {
    final now = DateTime(2026, 12, 20, 12, 0);
    final result = TopMerchantCalculator.compute([
      tx(id: 1, title: 'INDOMARET POINT', amount: 20000, occurredAt: now.subtract(const Duration(days: 2))),
      tx(id: 2, title: 'lndomaret Point', amount: 30000, occurredAt: now.subtract(const Duration(days: 1))),
      tx(id: 3, title: 'Alfamart Sudirman', amount: 15000, occurredAt: now),
    ]);

    expect(result.length, 2);
    expect(result.first.totalAmount, 50000);
    expect(result.first.visitCount, 2);
    expect(result.last.merchantName, 'Alfamart Sudirman');
    expect(result.last.totalAmount, 15000);
  });

  test('ignores income transactions', () {
    final now = DateTime(2026, 12, 20);
    final result = TopMerchantCalculator.compute([
      tx(id: 1, title: 'Gaji', amount: 5000000, occurredAt: now, type: TransactionKind.income),
      tx(id: 2, title: 'Kopi', amount: 25000, occurredAt: now),
    ]);

    expect(result.length, 1);
    expect(result.first.merchantName, 'Kopi');
  });
}
