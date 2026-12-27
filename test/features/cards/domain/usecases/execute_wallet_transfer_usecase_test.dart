import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/budget/domain/entities/budget_entity.dart';
import 'package:mihuu/features/budget/domain/usecases/compute_budget_summary_usecase.dart';
import 'package:mihuu/features/cards/domain/entities/card_entity.dart';
import 'package:mihuu/features/cards/domain/usecases/compute_card_balances_usecase.dart';
import 'package:mihuu/features/cards/domain/usecases/execute_wallet_transfer_usecase.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_dashboard_analytics_usecase.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_dashboard_summary_usecase.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_split_entity.dart';
import 'package:mihuu/features/transactions/domain/repositories/transaction_repository.dart';

class _FakeTransactionRepository implements TransactionRepository {
  int? lastFromCardId;
  int? lastToCardId;
  int? lastAmount;
  int? lastAdminFee;
  int? lastAdminFeeCategoryId;
  int callCount = 0;

  @override
  Future<String> saveWalletTransfer({
    required int fromCardId,
    required int toCardId,
    required int amount,
    required int expenseCategoryId,
    required int incomeCategoryId,
    required DateTime occurredAt,
    required String outgoingTitle,
    required String incomingTitle,
    String? outgoingNote,
    String? incomingNote,
    int adminFee = 0,
    int? adminFeeCategoryId,
    String? adminFeeTitle,
    String? adminFeeNote,
  }) async {
    callCount++;
    lastFromCardId = fromCardId;
    lastToCardId = toCardId;
    lastAmount = amount;
    lastAdminFee = adminFee;
    lastAdminFeeCategoryId = adminFeeCategoryId;
    return 'tr_test_group_1';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

TransactionEntity _makeTx({
  required int id,
  required int amount,
  required TransactionKind type,
  TransactionNature nature = TransactionNature.regular,
  required int categoryId,
  required int cardId,
  String? tag,
  String? transferGroupId,
  List<TransactionSplitEntity> splits = const [],
}) {
  final now = DateTime(2026, 12, 15, 10, 0);
  return TransactionEntity(
    id: id,
    title: 'Tx $id',
    amount: amount,
    type: type,
    nature: nature,
    categoryId: categoryId,
    cardId: cardId,
    occurredAt: now,
    createdAt: now,
    tag: tag,
    transferGroupId: transferGroupId,
    splits: splits,
  );
}

void main() {
  group('ExecuteWalletTransferUseCase', () {
    test('computes integer-safe before/after balance preview', () {
      final preview = ExecuteWalletTransferUseCase.computePreview(
        fromBalance: 500000,
        toBalance: 100000,
        amount: 200000,
        adminFee: 2500,
      );

      expect(preview.fromBefore, 500000);
      expect(preview.totalDebit, 202500);
      expect(preview.fromAfter, 297500);
      expect(preview.toBefore, 100000);
      expect(preview.toAfter, 300000);
      expect(preview.isInsufficientBalance, isFalse);
      expect(preview.maxTransferableAmount, 497500);
    });

    test('flags insufficient balance when debit exceeds source balance', () {
      final preview = ExecuteWalletTransferUseCase.computePreview(
        fromBalance: 100000,
        toBalance: 0,
        amount: 100000,
        adminFee: 2500,
      );

      expect(preview.fromAfter, -2500);
      expect(preview.isInsufficientBalance, isTrue);
      expect(preview.maxTransferableAmount, 97500);
    });

    test('detects bank to cash as cash withdrawal', () {
      expect(
        ExecuteWalletTransferUseCase.isCashWithdrawal(
          fromKind: CardType.bank,
          toKind: CardType.cash,
        ),
        isTrue,
      );
      expect(
        ExecuteWalletTransferUseCase.isCashWithdrawal(
          fromKind: CardType.bank,
          toKind: CardType.ewallet,
        ),
        isFalse,
      );
    });

    test('rejects same wallet, non-positive amount, and negative admin fee', () async {
      final repo = _FakeTransactionRepository();
      final useCase = ExecuteWalletTransferUseCase(repo);
      final now = DateTime.utc(2026, 12, 25);

      await expectLater(
        () => useCase(
          fromCardId: 1,
          toCardId: 1,
          amount: 50000,
          expenseCategoryId: 10,
          incomeCategoryId: 20,
          occurredAt: now,
          outgoingTitle: 'Out',
          incomingTitle: 'In',
        ),
        throwsA(isA<TransactionFailure>()),
      );

      await expectLater(
        () => useCase(
          fromCardId: 1,
          toCardId: 2,
          amount: 0,
          expenseCategoryId: 10,
          incomeCategoryId: 20,
          occurredAt: now,
          outgoingTitle: 'Out',
          incomingTitle: 'In',
        ),
        throwsA(isA<TransactionFailure>()),
      );

      await expectLater(
        () => useCase(
          fromCardId: 1,
          toCardId: 2,
          amount: 50000,
          expenseCategoryId: 10,
          incomeCategoryId: 20,
          occurredAt: now,
          outgoingTitle: 'Out',
          incomingTitle: 'In',
          adminFee: -1000,
        ),
        throwsA(isA<TransactionFailure>()),
      );

      expect(repo.callCount, 0);
    });

    test('delegates valid transfer with admin fee to repository', () async {
      final repo = _FakeTransactionRepository();
      final useCase = ExecuteWalletTransferUseCase(repo);
      final now = DateTime.utc(2026, 12, 25);

      final groupId = await useCase(
        fromCardId: 1,
        toCardId: 2,
        amount: 250000,
        expenseCategoryId: 10,
        incomeCategoryId: 20,
        occurredAt: now,
        outgoingTitle: 'Transfer ke GoPay',
        incomingTitle: 'Transfer dari BCA',
        adminFee: 2500,
        adminFeeCategoryId: 11,
        adminFeeTitle: 'Biaya admin (BCA → GoPay)',
      );

      expect(groupId, 'tr_test_group_1');
      expect(repo.callCount, 1);
      expect(repo.lastAmount, 250000);
      expect(repo.lastAdminFee, 2500);
      expect(repo.lastAdminFeeCategoryId, 11);
    });
  });

  group('Transfer exclusion from cashflow, analytics, and budgets', () {
    test('excludes internal transfers while counting admin fee expense', () {
      final transactions = [
        _makeTx(
          id: 1,
          amount: 5000000,
          type: TransactionKind.income,
          categoryId: 20,
          cardId: 1,
        ),
        _makeTx(
          id: 2,
          amount: 100000,
          type: TransactionKind.expense,
          categoryId: 10,
          cardId: 1,
        ),
        // Paired internal transfer (should be excluded from summary/analytics/budget)
        _makeTx(
          id: 3,
          amount: 1000000,
          type: TransactionKind.expense,
          nature: TransactionNature.walletTransfer,
          categoryId: 10,
          cardId: 1,
          transferGroupId: 'tr_123',
        ),
        _makeTx(
          id: 4,
          amount: 1000000,
          type: TransactionKind.income,
          nature: TransactionNature.walletTransfer,
          categoryId: 20,
          cardId: 2,
          transferGroupId: 'tr_123',
        ),
        // Regular transaction whose user tag happens to be '#transfer' (MUST be counted)
        _makeTx(
          id: 5,
          amount: 250000,
          type: TransactionKind.expense,
          nature: TransactionNature.regular,
          categoryId: 10,
          cardId: 1,
          tag: '#transfer',
        ),
        // Real admin fee expense (MUST be counted)
        _makeTx(
          id: 6,
          amount: 2500,
          type: TransactionKind.expense,
          nature: TransactionNature.transferFee,
          categoryId: 10,
          cardId: 1,
        ),
      ];

      final summary = const ComputeDashboardSummaryUseCase()(transactions);
      expect(summary.totalIncome, 5000000);
      expect(summary.totalExpense, 352500);
      expect(summary.balance, 4647500);
      expect(summary.recentTransactions.length, 5);

      final analytics = const ComputeDashboardAnalyticsUseCase()(transactions);
      expect(analytics.totalIncome, 5000000);
      expect(analytics.totalExpense, 352500);
      expect(analytics.expenseCount, 3);
      expect(analytics.incomeCount, 1);

      final budget = BudgetEntity(
        id: 1,
        title: 'Bulanan',
        iconKey: 'wallet',
        periodKind: BudgetPeriodKind.monthly,
        inputAmount: 500000,
        limitAmount: 500000,
        categories: const [
          CategoryEntity(
            id: 10,
            name: 'Makan & Minum',
            type: TransactionKind.expense,
            iconKey: 'utensils',
            colorHex: 0xFF000000,
            isDefault: true,
          ),
        ],
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
      );
      final progress = const ComputeBudgetSummaryUseCase().evaluateSingleBudget(
        budget: budget,
        transactions: transactions,
        referenceDate: DateTime(2026, 12, 15),
      );
      expect(progress.spentAmount, 352500);

      // Card balances still reflect transfers AND admin fee
      final cards = [
        CardEntity(
          id: 1,
          name: 'Bank',
          kind: CardType.bank,
          initialBalance: 0,
          colorHex: 0xFF000000,
          iconKey: 'bank',
          isDefault: true,
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 1),
        ),
        CardEntity(
          id: 2,
          name: 'E-Wallet',
          kind: CardType.ewallet,
          initialBalance: 0,
          colorHex: 0xFF000000,
          iconKey: 'wallet',
          isDefault: false,
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 1),
        ),
      ];
      final balances = const ComputeCardBalancesUseCase()(
        cards: cards,
        totals: const [
          CardTransactionTotals(
            cardId: 1,
            totalIncome: 5000000,
            totalExpense: 1352500,
          ),
          CardTransactionTotals(
            cardId: 2,
            totalIncome: 1000000,
            totalExpense: 0,
          ),
        ],
      );
      expect(balances[0].currentBalance, 3647500);
      expect(balances[1].currentBalance, 1000000);
    });
  });
}
