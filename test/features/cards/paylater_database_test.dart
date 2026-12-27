import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/cards/data/datasources/card_local_datasource.dart';
import 'package:mihuu/features/cards/data/datasources/paylater_local_datasource.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_nature.dart';

void main() {
  late AppDatabase db;
  late CardLocalDataSource cardDs;
  late PaylaterLocalDataSource paylaterDs;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cardDs = CardLocalDataSource(db);
    paylaterDs = PaylaterLocalDataSource(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('opening balance does not create expense transactions', () async {
    final paylaterId = await cardDs.insertCard(
      name: 'SPayLater',
      kind: CardKind.paylater,
      initialBalance: 0,
      creditLimit: 5000000,
      billingDay: 25,
      dueDay: 10,
      colorHex: 0xFF8C6FB8,
      iconKey: 'credit_card',
    );

    await paylaterDs.replaceOpeningBalances(
      cardId: paylaterId,
      items: const [
        (
          billingYear: 2026,
          billingMonth: 12,
          amount: 245166,
          principalAmount: 245166,
          interestFeeAmount: 0,
          note: null,
        ),
        (
          billingYear: 2027,
          billingMonth: 1,
          amount: 148696,
          principalAmount: 148696,
          interestFeeAmount: 0,
          note: null,
        ),
      ],
    );

    final txRows = await db.select(db.transactions).get();
    expect(txRows, isEmpty);

    final openingRows = await paylaterDs.getOpeningBalancesForCard(paylaterId);
    expect(openingRows.length, 2);
    expect(openingRows[0].amount, 245166);
    expect(openingRows[1].amount, 148696);
  });

  test('recording and deleting bill payment handles transfer pair atomically',
      () async {
    final bankId = await cardDs.insertCard(
      name: 'BCA',
      kind: CardKind.bank,
      initialBalance: 1000000,
      colorHex: 0xFF3B6EA5,
      iconKey: 'account_balance',
    );
    final paylaterId = await cardDs.insertCard(
      name: 'SPayLater',
      kind: CardKind.paylater,
      initialBalance: 0,
      creditLimit: 5000000,
      billingDay: 25,
      dueDay: 10,
      colorHex: 0xFF8C6FB8,
      iconKey: 'credit_card',
    );

    final cats = await db.select(db.categories).get();
    final expenseCat =
        cats.firstWhere((c) => c.type == TransactionType.expense).id;
    final incomeCat =
        cats.firstWhere((c) => c.type == TransactionType.income).id;

    final paymentId = await paylaterDs.recordBillPayment(
      paylaterCardId: paylaterId,
      paylaterCardName: 'SPayLater',
      sourceCardId: bankId,
      sourceCardName: 'BCA',
      billingYear: 2026,
      billingMonth: 12,
      amount: 200000,
      lateFee: 15000,
      paidAt: DateTime(2026, 12, 27),
      expenseCategoryId: expenseCat,
      incomeCategoryId: incomeCat,
      lateFeeCategoryId: expenseCat,
    );

    var txRows = await db.select(db.transactions).get();
    // 2 transfer rows + 1 late fee expense row
    expect(txRows.length, 3);
    final transferRows =
        txRows.where((t) => t.transferGroupId != null).toList();
    expect(transferRows.length, 2);
    expect(
      transferRows
          .every((t) => t.nature == TransactionNature.paylaterPayment),
      isTrue,
    );
    expect(transferRows.every((t) => t.tag == null), isTrue);
    final lateFeeRows = txRows
        .where((t) => t.nature == TransactionNature.paylaterLateFee)
        .toList();
    expect(lateFeeRows.length, 1);
    expect(lateFeeRows.single.amount, 15000);
    expect(lateFeeRows.single.tag, isNull);

    await paylaterDs.deleteBillPayment(paymentId);

    txRows = await db.select(db.transactions).get();
    expect(txRows, isEmpty);
    final paymentRows = await db.select(db.paylaterPayments).get();
    expect(paymentRows, isEmpty);
  });

  test('recording bill payment splits principal and interest cleanly',
      () async {
    final bankId = await cardDs.insertCard(
      name: 'BCA',
      kind: CardKind.bank,
      initialBalance: 1000000,
      colorHex: 0xFF3B6EA5,
      iconKey: 'account_balance',
    );
    final paylaterId = await cardDs.insertCard(
      name: 'SPayLater',
      kind: CardKind.paylater,
      initialBalance: 0,
      creditLimit: 5000000,
      billingDay: 25,
      dueDay: 10,
      colorHex: 0xFF8C6FB8,
      iconKey: 'credit_card',
    );

    final cats = await db.select(db.categories).get();
    final expenseCat =
        cats.firstWhere((c) => c.type == TransactionType.expense).id;
    final incomeCat =
        cats.firstWhere((c) => c.type == TransactionType.income).id;

    final paymentId = await paylaterDs.recordBillPayment(
      paylaterCardId: paylaterId,
      paylaterCardName: 'SPayLater',
      sourceCardId: bankId,
      sourceCardName: 'BCA',
      billingYear: 2026,
      billingMonth: 12,
      amount: 245166,
      principalPaid: 220000,
      interestPaid: 25166,
      lateFee: 0,
      paidAt: DateTime(2026, 12, 27),
      expenseCategoryId: expenseCat,
      incomeCategoryId: incomeCat,
      interestCategoryId: expenseCat,
    );

    final txRows = await db.select(db.transactions).get();
    expect(txRows.length, 3);
    final transferRows = txRows
        .where((t) => t.nature == TransactionNature.paylaterPayment)
        .toList();
    expect(transferRows.length, 2);
    expect(transferRows.every((t) => t.amount == 220000), isTrue);

    final interestRows = txRows
        .where((t) => t.nature == TransactionNature.paylaterInterest)
        .toList();
    expect(interestRows.length, 1);
    expect(interestRows.single.amount, 25166);
    expect(interestRows.single.cardId, bankId);

    final payment = await (db.select(db.paylaterPayments)
          ..where((p) => p.id.equals(paymentId)))
        .getSingle();
    expect(payment.interestTransactionId, interestRows.single.id);

    await paylaterDs.deleteBillPayment(paymentId);
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(await db.select(db.paylaterPayments).get(), isEmpty);
  });

  test('interest-only payment skips zero-amount transfer legs', () async {
    final bankId = await cardDs.insertCard(
      name: 'BCA',
      kind: CardKind.bank,
      initialBalance: 1000000,
      colorHex: 0xFF3B6EA5,
      iconKey: 'account_balance',
    );
    final paylaterId = await cardDs.insertCard(
      name: 'SPayLater',
      kind: CardKind.paylater,
      initialBalance: 0,
      creditLimit: 5000000,
      billingDay: 25,
      dueDay: 10,
      colorHex: 0xFF8C6FB8,
      iconKey: 'credit_card',
    );

    final cats = await db.select(db.categories).get();
    final expenseCat =
        cats.firstWhere((c) => c.type == TransactionType.expense).id;
    final incomeCat =
        cats.firstWhere((c) => c.type == TransactionType.income).id;

    final paymentId = await paylaterDs.recordBillPayment(
      paylaterCardId: paylaterId,
      paylaterCardName: 'SPayLater',
      sourceCardId: bankId,
      sourceCardName: 'BCA',
      billingYear: 2026,
      billingMonth: 12,
      amount: 25000,
      principalPaid: 0,
      interestPaid: 25000,
      paidAt: DateTime(2026, 12, 27),
      expenseCategoryId: expenseCat,
      incomeCategoryId: incomeCat,
      interestCategoryId: expenseCat,
    );

    final txRows = await db.select(db.transactions).get();
    expect(txRows.length, 1);
    expect(txRows.single.nature, TransactionNature.paylaterInterest);
    expect(txRows.single.amount, 25000);

    final payment = await (db.select(db.paylaterPayments)
          ..where((p) => p.id.equals(paymentId)))
        .getSingle();
    expect(payment.transferGroupId, isNull);
    expect(payment.interestTransactionId, txRows.single.id);
  });
}
