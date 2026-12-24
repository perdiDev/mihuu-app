import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/cards/domain/entities/card_entity.dart';
import 'package:mihuu/features/cards/domain/usecases/compute_card_balances_usecase.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_dashboard_analytics_usecase.dart';
import 'package:mihuu/features/tags/domain/compute_tag_summary.dart';
import 'package:mihuu/features/tips/domain/entities/financial_tip.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_split_entity.dart';
import 'package:mihuu/features/transactions/domain/usecases/tag_parser.dart';
import 'package:mihuu/features/weekly_report/domain/weekly_report_calculator.dart';

TransactionEntity _tx({
  int id = 1,
  String title = 'Test',
  required int amount,
  TransactionKind type = TransactionKind.expense,
  int categoryId = 1,
  String categoryName = 'Makan',
  String? tag,
  required DateTime occurredAt,
  List<TransactionSplitEntity> splits = const [],
}) {
  return TransactionEntity(
    id: id,
    title: title,
    amount: amount,
    type: type,
    categoryId: categoryId,
    cardId: 1,
    occurredAt: occurredAt,
    tag: tag,
    createdAt: occurredAt,
    categoryName: categoryName,
    splits: splits,
  );
}

void main() {
  test('Hidden stash wallet is excluded from main total balance', () {
    final now = DateTime.utc(2026, 12, 24);
    const compute = ComputeCardBalancesUseCase();
    final summaries = compute(
      cards: [
        CardEntity(
          id: 1,
          name: 'Cash',
          kind: CardType.cash,
          initialBalance: 100000,
          colorHex: 0xFF2E6F4E,
          iconKey: 'payments',
          isDefault: true,
          isHidden: false,
          createdAt: now,
          updatedAt: now,
        ),
        CardEntity(
          id: 2,
          name: 'Dana Darurat',
          kind: CardType.savings,
          initialBalance: 5000000,
          colorHex: 0xFF3B6EA5,
          iconKey: 'savings',
          isDefault: false,
          isHidden: true,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      totals: const [
        CardTransactionTotals(cardId: 1, totalIncome: 50000, totalExpense: 20000),
      ],
    );

    expect(compute.totalBalanceOf(summaries), 130000);
    expect(compute.totalBalanceOf(summaries, includeHidden: true), 5130000);
    expect(compute.hiddenCountOf(summaries), 1);
  });

  test('Split transaction allocates amounts to each split category', () {
    final now = DateTime(2026, 12, 20);
    final analytics = const ComputeDashboardAnalyticsUseCase()([
      _tx(
        amount: 120000,
        categoryId: 1,
        categoryName: 'Makan',
        occurredAt: now,
        splits: const [
          TransactionSplitEntity(
            categoryId: 1,
            amount: 70000,
            categoryName: 'Makan',
          ),
          TransactionSplitEntity(
            categoryId: 2,
            amount: 50000,
            categoryName: 'Skincare',
          ),
        ],
      ),
    ]);

    expect(analytics.totalExpense, 120000);
    expect(analytics.expenseBreakdown.length, 2);
    expect(analytics.expenseBreakdown[0].categoryName, 'Makan');
    expect(analytics.expenseBreakdown[0].totalAmount, 70000);
    expect(analytics.expenseBreakdown[1].categoryName, 'Skincare');
    expect(analytics.expenseBreakdown[1].totalAmount, 50000);
  });

  test('TagParser extracts hashtags and computes cross-category summary', () {
    expect(
      TagParser.extractTags('Beli #Jastip bareng #diskon #jastip'),
      ['#jastip', '#diskon'],
    );
    expect(
      TagParser.toggleTagInText('#jastip', '#diskon'),
      '#jastip #diskon',
    );
    expect(
      TagParser.toggleTagInText('#jastip #diskon', '#jastip'),
      '#diskon',
    );

    final now = DateTime(2026, 12, 20);
    final summary = const ComputeTagSummaryUseCase()([
      _tx(id: 1, amount: 40000, tag: '#jastip #diskon', occurredAt: now),
      _tx(
        id: 2,
        amount: 60000,
        categoryId: 2,
        categoryName: 'Belanja',
        tag: '#jastip',
        occurredAt: now,
      ),
    ]);

    expect(summary.first.tag, '#jastip');
    expect(summary.first.totalExpense, 100000);
    expect(summary.first.transactionCount, 2);
  });

  test('WeeklyReportCalculator computes stamps and Sunday evening trigger', () {
    final sundayEvening = DateTime(2026, 12, 27, 19, 0);
    final sundayMorning = DateTime(2026, 12, 27, 10, 0);
    expect(WeeklyReportCalculator.isSundayEvening(sundayEvening), isTrue);
    expect(WeeklyReportCalculator.isSundayEvening(sundayMorning), isFalse);

    final frugal = WeeklyReportCalculator.compute(
      now: sundayEvening,
      allTransactions: [
        _tx(id: 1, amount: 100000, occurredAt: sundayEvening),
        _tx(
          id: 2,
          amount: 200000,
          occurredAt: sundayEvening.subtract(const Duration(days: 8)),
        ),
      ],
    );
    expect(frugal.stamp, WeeklyStampKind.frugalQueen);

    final leak = WeeklyReportCalculator.compute(
      now: sundayEvening,
      allTransactions: [
        _tx(id: 1, amount: 300000, occurredAt: sundayEvening),
        _tx(
          id: 2,
          amount: 200000,
          occurredAt: sundayEvening.subtract(const Duration(days: 8)),
        ),
      ],
    );
    expect(leak.stamp, WeeklyStampKind.tinyLeakWarning);

    expect(offlineFinancialTips, isNotEmpty);
  });
}
