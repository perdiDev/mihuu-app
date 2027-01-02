import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

void main() {
  TransactionEntity makeTx({
    required TransactionNature nature,
    TransactionKind type = TransactionKind.expense,
    String? tag,
    String? transferGroupId,
  }) {
    final now = DateTime.utc(2026, 12, 27);
    return TransactionEntity(
      id: 1,
      title: 'Test',
      amount: 50000,
      type: type,
      nature: nature,
      categoryId: 1,
      cardId: 1,
      occurredAt: now,
      tag: tag,
      transferGroupId: transferGroupId,
      createdAt: now,
    );
  }

  test('policy matrix matches TransactionNature contract', () {
    expect(TransactionNature.regular.countsAsSpending, isTrue);
    expect(TransactionNature.regular.countsAsIncome, isTrue);
    expect(TransactionNature.regular.affectsBudget, isTrue);
    expect(TransactionNature.regular.isTransferMovement, isFalse);
    expect(TransactionNature.regular.isSystemLocked, isFalse);

    expect(TransactionNature.walletTransfer.countsAsSpending, isFalse);
    expect(TransactionNature.walletTransfer.countsAsIncome, isFalse);
    expect(TransactionNature.walletTransfer.affectsBudget, isFalse);
    expect(TransactionNature.walletTransfer.isTransferMovement, isTrue);
    expect(TransactionNature.walletTransfer.isSystemLocked, isFalse);

    expect(TransactionNature.transferFee.countsAsSpending, isTrue);
    expect(TransactionNature.transferFee.countsAsIncome, isFalse);
    expect(TransactionNature.transferFee.affectsBudget, isTrue);
    expect(TransactionNature.transferFee.isTransferMovement, isFalse);
    expect(TransactionNature.transferFee.isSystemLocked, isFalse);

    expect(TransactionNature.paylaterPayment.countsAsSpending, isFalse);
    expect(TransactionNature.paylaterPayment.countsAsIncome, isFalse);
    expect(TransactionNature.paylaterPayment.affectsBudget, isFalse);
    expect(TransactionNature.paylaterPayment.isTransferMovement, isTrue);
    expect(TransactionNature.paylaterPayment.isSystemLocked, isTrue);

    expect(TransactionNature.paylaterInterest.countsAsSpending, isTrue);
    expect(TransactionNature.paylaterInterest.countsAsIncome, isFalse);
    expect(TransactionNature.paylaterInterest.affectsBudget, isTrue);
    expect(TransactionNature.paylaterInterest.isTransferMovement, isFalse);
    expect(TransactionNature.paylaterInterest.isSystemLocked, isTrue);

    expect(TransactionNature.paylaterLateFee.countsAsSpending, isTrue);
    expect(TransactionNature.paylaterLateFee.countsAsIncome, isFalse);
    expect(TransactionNature.paylaterLateFee.affectsBudget, isTrue);
    expect(TransactionNature.paylaterLateFee.isTransferMovement, isFalse);
    expect(TransactionNature.paylaterLateFee.isSystemLocked, isTrue);

    expect(TransactionNature.savingsTransfer.countsAsSpending, isFalse);
    expect(TransactionNature.savingsTransfer.countsAsIncome, isFalse);
    expect(TransactionNature.savingsTransfer.affectsBudget, isFalse);
    expect(TransactionNature.savingsTransfer.isTransferMovement, isTrue);
    expect(TransactionNature.savingsTransfer.isSystemLocked, isTrue);

    expect(TransactionNature.debtTransfer.countsAsSpending, isFalse);
    expect(TransactionNature.debtTransfer.countsAsIncome, isFalse);
    expect(TransactionNature.debtTransfer.affectsBudget, isFalse);
    expect(TransactionNature.debtTransfer.isTransferMovement, isTrue);
    expect(TransactionNature.debtTransfer.isSystemLocked, isTrue);
  });

  test('user-entered system-like tags do not alter regular transaction nature',
      () {
    final tx = makeTx(
      nature: TransactionNature.regular,
      tag: '#transfer #paylater_payment #denda_paylater',
    );
    expect(tx.isTransfer, isFalse);
    expect(tx.isPaylaterPayment, isFalse);
    expect(tx.isPaylaterInterest, isFalse);
    expect(tx.isPaylaterLateFee, isFalse);
    expect(tx.isTransferFee, isFalse);
    expect(tx.isSystemLocked, isFalse);
  });
}
