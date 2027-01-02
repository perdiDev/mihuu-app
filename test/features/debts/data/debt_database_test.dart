import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/debts/data/datasources/debt_local_datasource.dart';
import 'package:mihuu/features/debts/data/repositories/debt_repository_impl.dart';
import 'package:mihuu/features/debts/domain/entities/debt_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_nature.dart';

void main() {
  late AppDatabase db;
  late DebtRepositoryImpl repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DebtRepositoryImpl(DebtLocalDataSource(db));
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> walletBalance(int cardId) async {
    final card = await (db.select(db.cards)
          ..where((c) => c.id.equals(cardId)))
        .getSingle();
    final txs = await (db.select(db.transactions)
          ..where((t) => t.cardId.equals(cardId) & t.deletedAt.isNull()))
        .get();
    var balance = card.initialBalance;
    for (final tx in txs) {
      balance += tx.type == TransactionType.income ? tx.amount : -tx.amount;
    }
    return balance;
  }

  test('add debt, partial payment, auto-settle, and reopen on payment delete',
      () async {
    final id = await repo.addDebt(
      name: 'Cicilan Laptop',
      counterparty: 'Toko Elektronik',
      type: DebtType.debt,
      principalAmount: 1000000,
      minimumPayment: 200000,
      interestRateBps: 1200,
    );

    var all = await repo.watchAllDebts().first;
    expect(all.length, 1);
    expect(all.first.isSettled, isFalse);
    expect(all.first.remainingAmount, 1000000);

    await repo.addPayment(
      debtId: id,
      amount: 400000,
      paidAt: DateTime(2026, 2, 1),
      note: 'Cicilan 1',
    );
    all = await repo.watchAllDebts().first;
    expect(all.first.totalPaid, 400000);
    expect(all.first.remainingAmount, 600000);
    expect(all.first.isSettled, isFalse);

    await repo.addPayment(
      debtId: id,
      amount: 600000,
      paidAt: DateTime(2026, 3, 1),
      note: 'Pelunasan',
    );
    all = await repo.watchAllDebts().first;
    expect(all.first.remainingAmount, 0);
    expect(all.first.isSettled, isTrue);

    final lastPaymentId = all.first.payments.first.id;
    await repo.deletePayment(lastPaymentId);
    all = await repo.watchAllDebts().first;
    expect(all.first.isSettled, isFalse);
    expect(all.first.remainingAmount, 600000);

    await repo.deleteDebt(id);
    all = await repo.watchAllDebts().first;
    expect(all, isEmpty);
  });

  test(
    'wallet-linked debt payment with lateFee settles cleanly without CHECK crash on zero initialBalance and deleteDebt restores exact balance',
    () async {
      final cashCard = await (db.select(db.cards)
            ..where((c) => c.kind.equalsValue(CardKind.cash)))
          .getSingle();
      expect(cashCard.initialBalance, 0);

      final incomeCat = await (db.select(db.categories)
            ..where((c) => c.type.equalsValue(TransactionType.income))
            ..limit(1))
          .getSingle();

      // Fund wallet via regular income transaction (initialBalance remains 0).
      await db.into(db.transactions).insert(
            TransactionsCompanion.insert(
              title: 'Gaji',
              amount: 5000000,
              type: TransactionType.income,
              nature: const Value(TransactionNature.regular),
              categoryId: incomeCat.id,
              cardId: cashCard.id,
              occurredAt: DateTime.utc(2026, 1, 1),
            ),
          );
      expect(await walletBalance(cashCard.id), 5000000);

      // Add debt affecting wallet balance (+1,000,000 disbursement).
      final debtId = await repo.addDebt(
        name: 'Pinjaman Darurat',
        counterparty: 'Teman',
        type: DebtType.debt,
        principalAmount: 1000000,
        cardId: cashCard.id,
        affectWalletBalance: true,
      );
      expect(await walletBalance(cashCard.id), 6000000);

      // Pay full principal + Rp50,000 late fee from wallet (initialBalance == 0).
      await repo.addPayment(
        debtId: debtId,
        amount: 1000000,
        lateFee: 50000,
        paidAt: DateTime.utc(2026, 2, 1),
        cardId: cashCard.id,
        affectWalletBalance: true,
      );
      expect(await walletBalance(cashCard.id), 4950000);

      final settledDebt = (await repo.watchAllDebts().first).single;
      expect(settledDebt.totalPayableAmount, 1050000);
      expect(settledDebt.totalPrincipalPaid, 1000000);
      expect(settledDebt.totalPaid, 1050000);
      expect(settledDebt.remainingAmount, 0);
      expect(settledDebt.isSettled, isTrue);

      // Deleting the debt must remove both disbursement & payment linked txs.
      await repo.deleteDebt(debtId);
      expect(await walletBalance(cashCard.id), 5000000);

      // Creating a receivable on zero-initialBalance wallet must not crash.
      final receivableId = await repo.addDebt(
        name: 'Piutang Andi',
        counterparty: 'Andi',
        type: DebtType.receivable,
        principalAmount: 750000,
        cardId: cashCard.id,
        affectWalletBalance: true,
      );
      expect(await walletBalance(cashCard.id), 4250000);

      await repo.deleteDebt(receivableId);
      expect(await walletBalance(cashCard.id), 5000000);
    },
  );
}
