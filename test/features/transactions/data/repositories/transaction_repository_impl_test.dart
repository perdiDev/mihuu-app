import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/cards/data/datasources/paylater_local_datasource.dart';
import 'package:mihuu/features/transactions/data/datasources/transaction_local_datasource.dart';
import 'package:mihuu/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/repositories/transaction_repository.dart';

void main() {
  late AppDatabase db;
  late TransactionRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = TransactionRepositoryImpl(TransactionLocalDataSource(db));
  });

  tearDown(() async {
    await db.close();
  });

  test('watchCategoriesByType returns seeded categories per type', () async {
    final expenses =
        await repository.watchCategoriesByType(TransactionKind.expense).first;
    final incomes =
        await repository.watchCategoriesByType(TransactionKind.income).first;

    expect(expenses.length, 17);
    expect(incomes.length, 8);
    expect(expenses.every((c) => c.type == TransactionKind.expense), isTrue);
    expect(incomes.every((c) => c.type == TransactionKind.income), isTrue);
  });

  test('CRUD and monthly stream filter work correctly', () async {
    final expenseCategories =
        await repository.watchCategoriesByType(TransactionKind.expense).first;
    final categoryId = expenseCategories.first.id;
    final cards = await db.select(db.cards).get();
    final cardId = cards.first.id;

    final decId = await repository.saveTransaction(
      title: 'Makan siang',
      amount: 25000,
      type: TransactionKind.expense,
      categoryId: categoryId,
      cardId: cardId,
      occurredAt: DateTime(2026, 12, 10),
      note: 'Nasi padang',
      tag: 'Event - Jalan ke Malino',
      imagePath: '/tmp/struk_malino.jpg',
    );
    await repository.saveTransaction(
      title: 'Kopi November',
      amount: 18000,
      type: TransactionKind.expense,
      categoryId: categoryId,
      cardId: cardId,
      occurredAt: DateTime(2026, 11, 20),
    );

    final decList = await repository
        .watchTransactionsByMonth(year: 2026, month: 12)
        .first;
    expect(decList.length, 1);
    expect(decList.first.title, 'Makan siang');
    expect(decList.first.tag, 'Event - Jalan ke Malino');
    expect(decList.first.imagePath, '/tmp/struk_malino.jpg');
    expect(decList.first.categoryName, isNotNull);
    expect(decList.first.cardName, isNotNull);

    await repository.updateTransaction(
      id: decId,
      title: 'Makan malam',
      amount: 35000,
      type: TransactionKind.expense,
      categoryId: categoryId,
      cardId: cardId,
      occurredAt: DateTime(2026, 12, 10),
      note: 'Sate ayam',
      tag: 'Liburan Malino',
      imagePath: '/tmp/struk_update.jpg',
    );

    final afterUpdate = await repository
        .watchTransactionsByMonth(year: 2026, month: 12)
        .first;
    expect(afterUpdate.first.title, 'Makan malam');
    expect(afterUpdate.first.amount, 35000);
    expect(afterUpdate.first.tag, 'Liburan Malino');
    expect(afterUpdate.first.imagePath, '/tmp/struk_update.jpg');

    await repository.deleteTransaction(decId);
    final afterDelete = await repository
        .watchTransactionsByMonth(year: 2026, month: 12)
        .first;
    expect(afterDelete, isEmpty);
  });

  test('regular wallet transfer edit syncs both sides', () async {
    final expenseCategories =
        await repository.watchCategoriesByType(TransactionKind.expense).first;
    final incomeCategories =
        await repository.watchCategoriesByType(TransactionKind.income).first;
    final cards = await db.select(db.cards).get();
    final fromCardId = cards.first.id;
    final toCardId = await db.into(db.cards).insert(
          CardsCompanion.insert(
            name: 'GoPay Test',
            kind: CardKind.ewallet,
            iconKey: 'wallet',
            colorHex: 0xFF00AA5B,
          ),
        );

    final groupId = await repository.saveWalletTransfer(
      fromCardId: fromCardId,
      toCardId: toCardId,
      amount: 100000,
      expenseCategoryId: expenseCategories.first.id,
      incomeCategoryId: incomeCategories.first.id,
      occurredAt: DateTime(2026, 12, 12, 10, 0),
      outgoingTitle: 'Transfer ke GoPay Test',
      incomingTitle: 'Transfer dari Dompet',
    );

    final txs = await (db.select(db.transactions)
          ..where((t) => t.transferGroupId.equals(groupId)))
        .get();
    expect(txs.length, 2);

    final outgoing = txs.firstWhere((t) => t.type == TransactionType.expense);
    final newDate = DateTime.utc(2026, 12, 15, 9, 30);

    await repository.updateTransaction(
      id: outgoing.id,
      title: outgoing.title,
      amount: 150000,
      type: TransactionKind.expense,
      categoryId: outgoing.categoryId,
      cardId: outgoing.cardId,
      occurredAt: newDate,
      tag: outgoing.tag,
    );

    final updated = await (db.select(db.transactions)
          ..where((t) => t.transferGroupId.equals(groupId)))
        .get();
    expect(updated.every((t) => t.amount == 150000), isTrue);
    expect(updated.every((t) => t.occurredAt.toUtc() == newDate), isTrue);
  });

  test('paylater payment transfer cannot be edited directly', () async {
    final expenseCategories =
        await repository.watchCategoriesByType(TransactionKind.expense).first;
    final incomeCategories =
        await repository.watchCategoriesByType(TransactionKind.income).first;
    final cards = await db.select(db.cards).get();
    final sourceCardId = cards.first.id;
    final paylaterCardId = await db.into(db.cards).insert(
          CardsCompanion.insert(
            name: 'PayLater Test',
            kind: CardKind.paylater,
            iconKey: 'credit_card',
            colorHex: 0xFFEE4D2D,
          ),
        );

    final paylaterDs = PaylaterLocalDataSource(db);
    await paylaterDs.recordBillPayment(
      paylaterCardId: paylaterCardId,
      paylaterCardName: 'PayLater Test',
      sourceCardId: sourceCardId,
      sourceCardName: cards.first.name,
      billingYear: 2026,
      billingMonth: 12,
      amount: 200000,
      principalPaid: 180000,
      interestPaid: 20000,
      lateFee: 10000,
      paidAt: DateTime(2026, 12, 20),
      expenseCategoryId: expenseCategories.first.id,
      incomeCategoryId: incomeCategories.first.id,
      lateFeeCategoryId: expenseCategories.first.id,
    );

    final payments = await db.select(db.paylaterPayments).get();
    expect(payments.length, 1);
    final groupId = payments.first.transferGroupId!;

    final linkedTxs = await (db.select(db.transactions)
          ..where((t) => t.transferGroupId.equals(groupId)))
        .get();
    expect(linkedTxs.length, 2);

    final outgoing =
        linkedTxs.firstWhere((t) => t.type == TransactionType.expense);

    await expectLater(
      repository.updateTransaction(
        id: outgoing.id,
        title: 'Edited',
        amount: 250000,
        type: TransactionKind.expense,
        categoryId: outgoing.categoryId,
        cardId: outgoing.cardId,
        occurredAt: DateTime(2026, 12, 21),
        tag: outgoing.tag,
      ),
      throwsA(isA<TransactionFailure>()),
    );
  });

  test(
      'permanentlyDeleteTransaction removes paylater payment, late fee, and transfer pair',
      () async {
    final expenseCategories =
        await repository.watchCategoriesByType(TransactionKind.expense).first;
    final incomeCategories =
        await repository.watchCategoriesByType(TransactionKind.income).first;
    final cards = await db.select(db.cards).get();
    final sourceCardId = cards.first.id;
    final paylaterCardId = await db.into(db.cards).insert(
          CardsCompanion.insert(
            name: 'PayLater Test',
            kind: CardKind.paylater,
            iconKey: 'credit_card',
            colorHex: 0xFFEE4D2D,
          ),
        );

    final paylaterDs = PaylaterLocalDataSource(db);
    await paylaterDs.recordBillPayment(
      paylaterCardId: paylaterCardId,
      paylaterCardName: 'PayLater Test',
      sourceCardId: sourceCardId,
      sourceCardName: cards.first.name,
      billingYear: 2026,
      billingMonth: 12,
      amount: 200000,
      principalPaid: 200000,
      interestPaid: 0,
      lateFee: 15000,
      paidAt: DateTime(2026, 12, 20),
      expenseCategoryId: expenseCategories.first.id,
      incomeCategoryId: incomeCategories.first.id,
      lateFeeCategoryId: expenseCategories.first.id,
    );

    final payments = await db.select(db.paylaterPayments).get();
    final payment = payments.first;
    final groupId = payment.transferGroupId!;
    final lateFeeTxId = payment.lateFeeTransactionId!;

    final linkedTxs = await (db.select(db.transactions)
          ..where((t) => t.transferGroupId.equals(groupId)))
        .get();
    final outgoing =
        linkedTxs.firstWhere((t) => t.type == TransactionType.expense);

    await repository.permanentlyDeleteTransaction(outgoing.id);

    final remainingPayments = await db.select(db.paylaterPayments).get();
    final remainingTransfers = await (db.select(db.transactions)
          ..where((t) => t.transferGroupId.equals(groupId)))
        .get();
    final remainingLateFee = await (db.select(db.transactions)
          ..where((t) => t.id.equals(lateFeeTxId)))
        .getSingleOrNull();

    expect(remainingPayments, isEmpty);
    expect(remainingTransfers, isEmpty);
    expect(remainingLateFee, isNull);
  });

  test(
      'deleteTransaction on paylaterInterest rolls back interest-only payment atomically',
      () async {
    final expenseCategories =
        await repository.watchCategoriesByType(TransactionKind.expense).first;
    final incomeCategories =
        await repository.watchCategoriesByType(TransactionKind.income).first;
    final cards = await db.select(db.cards).get();
    final sourceCardId = cards.first.id;
    final paylaterCardId = await db.into(db.cards).insert(
          CardsCompanion.insert(
            name: 'PayLater Interest Test',
            kind: CardKind.paylater,
            iconKey: 'credit_card',
            colorHex: 0xFFEE4D2D,
          ),
        );

    final paylaterDs = PaylaterLocalDataSource(db);
    await paylaterDs.recordBillPayment(
      paylaterCardId: paylaterCardId,
      paylaterCardName: 'PayLater Interest Test',
      sourceCardId: sourceCardId,
      sourceCardName: cards.first.name,
      billingYear: 2026,
      billingMonth: 12,
      amount: 25166,
      principalPaid: 0,
      interestPaid: 25166,
      lateFee: 5000,
      paidAt: DateTime(2026, 12, 20),
      expenseCategoryId: expenseCategories.first.id,
      incomeCategoryId: incomeCategories.first.id,
      interestCategoryId: expenseCategories.first.id,
      lateFeeCategoryId: expenseCategories.first.id,
    );

    final payment = (await db.select(db.paylaterPayments).get()).first;
    expect(payment.transferGroupId, isNull);
    final interestTxId = payment.interestTransactionId!;
    final lateFeeTxId = payment.lateFeeTransactionId!;

    await repository.deleteTransaction(interestTxId);

    expect(await db.select(db.paylaterPayments).get(), isEmpty);
    expect(
      await (db.select(db.transactions)
            ..where((t) => t.id.equals(interestTxId)))
          .getSingleOrNull(),
      isNull,
    );
    expect(
      await (db.select(db.transactions)
            ..where((t) => t.id.equals(lateFeeTxId)))
          .getSingleOrNull(),
      isNull,
    );
  });
}
