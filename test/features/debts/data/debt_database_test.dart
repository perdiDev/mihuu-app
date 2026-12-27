import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/debts/data/datasources/debt_local_datasource.dart';
import 'package:mihuu/features/debts/data/repositories/debt_repository_impl.dart';
import 'package:mihuu/features/debts/domain/entities/debt_entity.dart';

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
}
