import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/savings/data/datasources/savings_local_datasource.dart';
import 'package:mihuu/features/savings/data/repositories/savings_repository_impl.dart';
import 'package:mihuu/features/savings/domain/entities/savings_entry_type.dart';
import 'package:mihuu/features/savings/domain/entities/savings_goal_entity.dart';
import 'package:mihuu/features/savings/domain/repositories/savings_repository.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_nature.dart';

void main() {
  late AppDatabase db;
  late SavingsRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SavingsRepositoryImpl(SavingsLocalDataSource(db));
  });

  tearDown(() async {
    await db.close();
  });

  test('deposit and withdraw record savingsEntries and savingsTransfer without mutating card initialBalance',
      () async {
    final walletId = await db.into(db.cards).insert(
          CardsCompanion.insert(
            name: 'Bank Jago',
            kind: CardKind.bank,
            initialBalance: const Value(1000000),
            colorHex: 0xFFFF9800,
            iconKey: 'account_balance',
          ),
        );

    final goalId = await repo.saveGoal(
      name: 'Dana Darurat',
      targetAmount: 500000,
      currentAmount: 0,
      iconKey: 'shield',
      colorHex: 0xFF4CAF50,
      defaultCardId: walletId,
    );

    final afterDeposit = await repo.adjustAmount(
      id: goalId,
      deltaAmount: 500000,
      cardId: walletId,
      note: 'Gaji bulan ini',
    );
    expect(afterDeposit, isNotNull);
    expect(afterDeposit!.currentAmount, 500000);
    expect(afterDeposit.isCompleted, isTrue);
    expect(afterDeposit.defaultCardId, walletId);

    // Card initialBalance MUST remain untouched.
    final cardAfterDeposit = await (db.select(db.cards)
          ..where((c) => c.id.equals(walletId)))
        .getSingle();
    expect(cardAfterDeposit.initialBalance, 1000000);

    final afterWithdraw = await repo.adjustAmount(
      id: goalId,
      deltaAmount: -200000,
      cardId: walletId,
      note: 'Kebutuhan mendadak',
    );
    expect(afterWithdraw!.currentAmount, 300000);
    expect(afterWithdraw.isCompleted, isFalse);

    final entries = await repo.watchEntries(goalId).first;
    expect(entries.length, 2);
    expect(entries.first.type, SavingsEntryType.withdraw);
    expect(entries.first.amount, 200000);
    expect(entries.first.cardId, walletId);
    expect(entries.first.transactionId, isNotNull);
    expect(entries.last.type, SavingsEntryType.deposit);
    expect(entries.last.amount, 500000);

    final txs = await db.select(db.transactions).get();
    expect(txs.length, 2);
    expect(txs.every((t) => t.nature == TransactionNature.savingsTransfer), isTrue);
    expect(txs.where((t) => t.type == TransactionType.expense).single.amount, 500000);
    expect(txs.where((t) => t.type == TransactionType.income).single.amount, 200000);
  });

  test('rejects deposit exceeding wallet balance at repository layer', () async {
    final walletId = await db.into(db.cards).insert(
          CardsCompanion.insert(
            name: 'Dompet Tipis',
            kind: CardKind.cash,
            initialBalance: const Value(50000),
            colorHex: 0xFF607D8B,
            iconKey: 'wallet',
          ),
        );
    final goalId = await repo.saveGoal(
      name: 'Beli Sepatu',
      targetAmount: 300000,
      currentAmount: 0,
      iconKey: 'star',
      colorHex: 0xFF2196F3,
    );

    expect(
      () => repo.adjustAmount(
        id: goalId,
        deltaAmount: 100000,
        cardId: walletId,
      ),
      throwsA(isA<SavingsFailure>()),
    );

    final entries = await repo.watchEntries(goalId).first;
    expect(entries, isEmpty);
  });

  test('rejects paylater card as savings wallet', () async {
    final paylaterId = await db.into(db.cards).insert(
          CardsCompanion.insert(
            name: 'SPayLater',
            kind: CardKind.paylater,
            initialBalance: const Value(0),
            creditLimit: const Value(5000000),
            colorHex: 0xFF8C6FB8,
            iconKey: 'credit_card',
          ),
        );
    final goalId = await repo.saveGoal(
      name: 'Laptop',
      targetAmount: 10000000,
      currentAmount: 0,
      iconKey: 'laptop',
      colorHex: 0xFF3F51B5,
    );

    expect(
      () => repo.adjustAmount(
        id: goalId,
        deltaAmount: 100000,
        cardId: paylaterId,
      ),
      throwsA(isA<SavingsFailure>()),
    );
  });

  test('adjust without wallet records savings entry without creating transaction',
      () async {
    final goalId = await repo.saveGoal(
      name: 'Celengan Koin',
      targetAmount: 100000,
      currentAmount: 0,
      iconKey: 'piggy_bank',
      colorHex: 0xFF4CAF50,
    );

    await repo.adjustAmount(id: goalId, deltaAmount: 40000);
    final txs = await db.select(db.transactions).get();
    expect(txs, isEmpty);

    final entries = await repo.watchEntries(goalId).first;
    expect(entries.length, 1);
    expect(entries.single.cardId, isNull);
    expect(entries.single.transactionId, isNull);
    expect(entries.single.amount, 40000);
  });

  test('rejects withdrawing more than goal balance', () async {
    final goalId = await repo.saveGoal(
      name: 'Kado',
      targetAmount: 200000,
      currentAmount: 50000,
      iconKey: 'gift',
      colorHex: 0xFFE91E63,
    );

    expect(
      () => repo.adjustAmount(id: goalId, deltaAmount: -60000),
      throwsA(isA<SavingsFailure>()),
    );
  });

  test('SavingsGoalEntity progress and target helpers use integer-safe math', () {
    final now = DateTime(2026, 12, 1);
    final goal = SavingsGoalEntity(
      id: 1,
      name: 'Umroh',
      targetAmount: 1000,
      currentAmount: 999,
      iconKey: 'star',
      colorHex: 0xFF4CAF50,
      targetDate: DateTime(2026, 12, 11),
      isCompleted: false,
      createdAt: now,
      updatedAt: now,
    );

    expect(goal.progressPercent, 99);
    expect(goal.remainingAmount, 1);
    expect(goal.daysRemaining(now), 10);
    expect(goal.dailyTargetAmount(now), 1);
    expect(goal.weeklyTargetAmount(now), 1);
  });
}
