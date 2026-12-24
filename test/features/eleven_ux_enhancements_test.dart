import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_month_comparison.dart';
import 'package:mihuu/features/security/presentation/providers/app_lock_provider.dart';
import 'package:mihuu/features/settings/domain/entities/changelog_entry.dart';
import 'package:mihuu/features/settings/presentation/providers/demo_mode_provider.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';
import 'package:mihuu/features/transactions/domain/usecases/outlier_detector.dart';

TransactionEntity _tx({
  required int id,
  required int amount,
  required int categoryId,
  String? categoryName,
  TransactionKind type = TransactionKind.expense,
}) {
  return TransactionEntity(
    id: id,
    title: 'Tx $id',
    amount: amount,
    type: type,
    categoryId: categoryId,
    categoryName: categoryName ?? 'Cat $categoryId',
    cardId: 1,
    occurredAt: DateTime(2026, 12, 1),
    createdAt: DateTime(2026, 12, 1),
  );
}

void main() {
  group('OutlierDetector', () {
    test('flags expense at least 3x average of peers in same category', () {
      final list = [
        _tx(id: 1, amount: 20000, categoryId: 1),
        _tx(id: 2, amount: 30000, categoryId: 1),
        _tx(id: 3, amount: 150000, categoryId: 1), // peers avg 25k, 150k >= 75k
      ];
      final outliers = OutlierDetector.findOutlierIds(list);
      expect(outliers, {3});
    });

    test('ignores categories with fewer than 3 expense samples', () {
      final list = [
        _tx(id: 1, amount: 10000, categoryId: 2),
        _tx(id: 2, amount: 500000, categoryId: 2),
      ];
      expect(OutlierDetector.findOutlierIds(list), isEmpty);
    });

    test('ignores income transactions', () {
      final list = [
        _tx(id: 1, amount: 10000, categoryId: 3, type: TransactionKind.income),
        _tx(id: 2, amount: 10000, categoryId: 3, type: TransactionKind.income),
        _tx(id: 3, amount: 900000, categoryId: 3, type: TransactionKind.income),
      ];
      expect(OutlierDetector.findOutlierIds(list), isEmpty);
    });
  });

  group('ComputeMonthComparison', () {
    test('computes whole-Rupiah totals and category deltas sorted by abs diff',
        () {
      final base = [
        _tx(id: 1, amount: 100000, categoryId: 1, categoryName: 'Makan'),
        _tx(id: 2, amount: 50000, categoryId: 2, categoryName: 'Transport'),
        _tx(
          id: 3,
          amount: 5000000,
          categoryId: 10,
          categoryName: 'Gaji',
          type: TransactionKind.income,
        ),
      ];
      final compare = [
        _tx(id: 4, amount: 150000, categoryId: 1, categoryName: 'Makan'),
        _tx(id: 5, amount: 25000, categoryId: 2, categoryName: 'Transport'),
        _tx(id: 6, amount: 200000, categoryId: 3, categoryName: 'Liburan'),
      ];

      final res = ComputeMonthComparison.compare(
        baseTransactions: base,
        compareTransactions: compare,
      );

      expect(res.baseExpense, 150000);
      expect(res.compareExpense, 375000);
      expect(res.expenseDiff, 225000);
      expect(res.categoryDeltas.first.categoryName, 'Liburan');
      expect(res.categoryDeltas.first.diff, 200000);
      expect(res.categoryDeltas.first.percentChange, isNull);

      final makan =
          res.categoryDeltas.firstWhere((d) => d.categoryName == 'Makan');
      expect(makan.diff, 50000);
      expect(makan.percentChange, 50);

      final transport =
          res.categoryDeltas.firstWhere((d) => d.categoryName == 'Transport');
      expect(transport.diff, -25000);
      expect(transport.percentChange, -50);
    });
  });

  group('AutoLockGracePeriod', () {
    test('checks elapsed threshold accurately', () {
      final t0 = DateTime.utc(2026, 12, 24, 10, 0, 0);
      expect(
        AutoLockGracePeriod.immediate.hasElapsed(t0, t0),
        isTrue,
      );
      expect(
        AutoLockGracePeriod.sec30.hasElapsed(t0, t0.add(const Duration(seconds: 29))),
        isFalse,
      );
      expect(
        AutoLockGracePeriod.sec30.hasElapsed(t0, t0.add(const Duration(seconds: 30))),
        isTrue,
      );
      expect(
        AutoLockGracePeriod.min5.hasElapsed(t0, t0.add(const Duration(minutes: 4))),
        isFalse,
      );
      expect(
        AutoLockGracePeriod.min5.hasElapsed(t0, t0.add(const Duration(minutes: 5))),
        isTrue,
      );
    });
  });

  group('MihuuChangelog & DemoSampleData', () {
    test('shows changelog only when version differs', () {
      expect(MihuuChangelog.shouldShow(lastSeenVersion: null), isTrue);
      expect(MihuuChangelog.shouldShow(lastSeenVersion: '1.0.0'), isTrue);
      expect(
        MihuuChangelog.shouldShow(lastSeenVersion: MihuuChangelog.currentVersion),
        isFalse,
      );
    });

    test('demo sample data computes consistent balance', () {
      final summary = DemoSampleData.buildSummary(DateTime(2026, 12, 24));
      expect(summary.recentTransactions, isNotEmpty);
      expect(summary.balance, summary.totalIncome - summary.totalExpense);
    });
  });
}
