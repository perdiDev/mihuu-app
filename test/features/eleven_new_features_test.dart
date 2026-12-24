import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/account_vault/data/repositories/account_vault_repository.dart';
import 'package:mihuu/features/account_vault/domain/entities/favorite_account_entity.dart';
import 'package:mihuu/features/arisan/data/repositories/arisan_repository.dart';
import 'package:mihuu/features/arisan/domain/entities/arisan_group_entity.dart';
import 'package:mihuu/features/cash_counter/domain/cash_denomination.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_financial_health_score.dart';
import 'package:mihuu/features/dashboard/domain/usecases/low_balance_encouragement.dart';
import 'package:mihuu/features/micro_leak/domain/micro_leak_detector.dart';
import 'package:mihuu/features/post_purchase/domain/post_purchase_evaluator.dart';
import 'package:mihuu/features/storage_cleaner/data/storage_cleaner_service.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

TransactionEntity _tx({
  required int id,
  required int amount,
  required DateTime occurredAt,
  TransactionKind type = TransactionKind.expense,
  String title = 'Test',
  String? categoryName = 'Jajan',
  String? tag,
  String? postPurchaseRating,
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
    categoryName: categoryName,
    tag: tag,
    postPurchaseRating: postPurchaseRating,
  );
}

void main() {
  test('MicroLeakDetector aggregates frequent small expenses', () {
    final now = DateTime(2026, 12, 10);
    final txs = [
      _tx(id: 1, amount: 2000, occurredAt: now, categoryName: 'Parkir'),
      _tx(id: 2, amount: 6500, occurredAt: now, categoryName: 'Admin'),
      _tx(id: 3, amount: 15000, occurredAt: now, categoryName: 'Jajan'),
      _tx(id: 4, amount: 100000, occurredAt: now, categoryName: 'Belanja'),
    ];
    final report = MicroLeakDetector.detect(txs);
    expect(report.hasLeak, isTrue);
    expect(report.transactionCount, 3);
    expect(report.totalAmount, 23500);
    expect(report.buildSummaryMessage('Rp23.500'), contains('tembus Rp23.500'));
  });

  test('FinancialHealthScoreCalculator computes bounded 0..100 score', () {
    final txs = [
      for (var d = 1; d <= 5; d++)
        _tx(id: d, amount: 50000, occurredAt: DateTime(2026, 12, d)),
    ];
    final healthy = FinancialHealthScoreCalculator.calculate(
      totalIncome: 5000000,
      totalExpense: 2500000,
      totalBudgetLimit: 3000000,
      totalBudgetSpent: 2500000,
      overBudgetCount: 0,
      transactions: txs,
    );
    expect(healthy.totalScore, inInclusiveRange(80, 100));
    expect(healthy.label, 'Sangat Sehat');

    final tight = FinancialHealthScoreCalculator.calculate(
      totalIncome: 1000000,
      totalExpense: 2000000,
      totalBudgetLimit: 1000000,
      totalBudgetSpent: 2000000,
      overBudgetCount: 3,
      transactions: txs,
    );
    expect(tight.totalScore, lessThan(45));
  });

  test('CashDenomination sums bills and coins accurately', () {
    final counts = {50000: 2, 10000: 5, 2000: 4, 500: 2};
    expect(CashDenomination.computeTotal(counts), 159000);
    expect(CashDenomination.computePieceCount(counts), 13);
    expect(
      CashDenomination.formatBreakdownSummary(counts),
      contains('2× Rp50.000'),
    );
  });

  test('PostPurchaseEvaluator finds unrated non-routine H+7 expenses', () {
    final now = DateTime(2026, 12, 24);
    final txs = [
      _tx(id: 1, amount: 150000, occurredAt: DateTime(2026, 12, 17)),
      _tx(
        id: 2,
        amount: 200000,
        occurredAt: DateTime(2026, 12, 16),
        tag: 'rutin',
      ),
      _tx(
        id: 3,
        amount: 120000,
        occurredAt: DateTime(2026, 12, 15),
        postPurchaseRating: 'loved',
      ),
      _tx(id: 4, amount: 25000, occurredAt: DateTime(2026, 12, 17)),
    ];
    final pending = PostPurchaseEvaluator.findPendingCheckIns(txs, now: now);
    expect(pending.length, 1);
    expect(pending.first.id, 1);
  });

  test('LowBalanceEncouragement calculates days until payday', () {
    final now = DateTime(2026, 12, 20);
    expect(
      LowBalanceEncouragement.shouldShow(balance: 50000, now: now),
      isTrue,
    );
    expect(
      LowBalanceEncouragement.daysUntilPayday(now: now, paydayDay: 25),
      5,
    );
    expect(LowBalanceEncouragement.messageFor(now).isNotEmpty, isTrue);
  });

  test('StorageCleanerService.formatBytes formats sizes cleanly', () {
    expect(StorageCleanerService.formatBytes(512), '512 B');
    expect(StorageCleanerService.formatBytes(2048), '2.0 KB');
    expect(StorageCleanerService.formatBytes(2 * 1024 * 1024), '2.00 MB');
  });

  test('ArisanGroupEntity and AccountVault repositories persist in Drift v11',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final arisanRepo = ArisanRepository(db);
    await arisanRepo.addGroup(
      name: 'Arisan Keluarga',
      contributionAmount: 100000,
      memberCount: 10,
      totalCycles: 10,
      dueDay: 10,
    );
    final groups = await arisanRepo.watchGroups().first;
    expect(groups.length, 1);
    expect(groups.first.potAmount, 1000000);
    await arisanRepo.recordCyclePayment(groups.first);
    await arisanRepo.toggleReceivedTurn(groups.first);
    final updatedGroups = await arisanRepo.watchGroups().first;
    expect(updatedGroups.first.paidCycles, 1);
    expect(updatedGroups.first.totalContributed, 100000);
    expect(updatedGroups.first.hasReceivedTurn, isTrue);

    final vaultRepo = AccountVaultRepository(db);
    await vaultRepo.addAccount(
      label: 'Meteran Rumah',
      category: FavoriteAccountCategory.pln,
      providerName: 'PLN',
      accountNumber: '123456789012',
    );
    final accounts = await vaultRepo.watchAccounts().first;
    expect(accounts.length, 1);
    expect(accounts.first.category, FavoriteAccountCategory.pln);
  });

  test('ArisanGroupEntity completion math', () {
    final group = ArisanGroupEntity(
      id: 1,
      name: 'Iuran RT',
      contributionAmount: 50000,
      memberCount: 5,
      paidCycles: 12,
      totalCycles: 12,
      dueDay: 5,
      hasReceivedTurn: false,
      createdAt: DateTime.utc(2026, 1, 1),
    );
    expect(group.isCompleted, isTrue);
    expect(group.remainingCycles, 0);
    expect(group.progress, 1.0);
  });
}
