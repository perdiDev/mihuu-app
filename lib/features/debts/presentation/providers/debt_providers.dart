import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../cards/presentation/providers/paylater_providers.dart';
import '../../data/datasources/debt_local_datasource.dart';
import '../../data/repositories/debt_repository_impl.dart';
import '../../domain/entities/debt_entity.dart';
import '../../domain/entities/payoff_simulation.dart';
import '../../domain/repositories/debt_repository.dart';
import '../../domain/usecases/simulate_debt_payoff.dart';

final debtLocalDataSourceProvider = Provider<DebtLocalDataSource>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DebtLocalDataSource(db);
});

final debtRepositoryProvider = Provider<DebtRepository>((ref) {
  final dataSource = ref.watch(debtLocalDataSourceProvider);
  return DebtRepositoryImpl(dataSource);
});

final debtsStreamProvider = StreamProvider<List<DebtEntity>>((ref) {
  return ref.watch(debtRepositoryProvider).watchAllDebts();
});

class DebtsSummary {
  const DebtsSummary({
    required this.totalActiveDebt,
    required this.fixedDebtTotal,
    required this.paylaterDebtTotal,
    required this.totalActiveReceivable,
    required this.activeDebtCount,
    required this.paylaterActiveCount,
    required this.activeReceivableCount,
  });

  final int totalActiveDebt;
  final int fixedDebtTotal;
  final int paylaterDebtTotal;
  final int totalActiveReceivable;
  final int activeDebtCount;
  final int paylaterActiveCount;
  final int activeReceivableCount;
}

final activeDebtsSummaryProvider = Provider<DebtsSummary>((ref) {
  final debts = ref.watch(debtsStreamProvider).value ?? const [];
  final paylaterSummaries = ref.watch(paylaterAccountSummariesProvider);
  int fixedDebt = 0;
  int totalReceivable = 0;
  int debtCount = 0;
  int receivableCount = 0;

  for (final d in debts) {
    if (d.isSettled) continue;
    if (d.type == DebtType.debt) {
      fixedDebt += d.remainingAmount;
      debtCount++;
    } else {
      totalReceivable += d.remainingAmount;
      receivableCount++;
    }
  }

  int paylaterDebt = 0;
  int paylaterCount = 0;
  for (final p in paylaterSummaries) {
    if (p.totalUnpaidBill > 0) {
      paylaterDebt += p.totalUnpaidBill;
      paylaterCount++;
    }
  }

  return DebtsSummary(
    totalActiveDebt: fixedDebt + paylaterDebt,
    fixedDebtTotal: fixedDebt,
    paylaterDebtTotal: paylaterDebt,
    totalActiveReceivable: totalReceivable,
    activeDebtCount: debtCount + paylaterCount,
    paylaterActiveCount: paylaterCount,
    activeReceivableCount: receivableCount,
  );
});

class ExtraMonthlyPaymentNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setAmount(int amount) {
    state = amount < 0 ? 0 : amount;
  }
}

final extraMonthlyPaymentProvider =
    NotifierProvider<ExtraMonthlyPaymentNotifier, int>(
  ExtraMonthlyPaymentNotifier.new,
);

class IncludePaylaterInSimulatorNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
  void setValue(bool value) => state = value;
}

final includePaylaterInSimulatorProvider =
    NotifierProvider<IncludePaylaterInSimulatorNotifier, bool>(
  IncludePaylaterInSimulatorNotifier.new,
);

const _simulateDebtPayoff = SimulateDebtPayoff();

final payoffComparisonProvider = Provider<PayoffComparisonResult>((ref) {
  final debts = ref.watch(debtsStreamProvider).value ?? const [];
  final extra = ref.watch(extraMonthlyPaymentProvider);
  final includePaylater = ref.watch(includePaylaterInSimulatorProvider);
  final paylaterDebts = <PayoffDebtInput>[];
  if (includePaylater) {
    final summaries = ref.watch(paylaterAccountSummariesProvider);
    for (final s in summaries) {
      if (s.totalUnpaidBill <= 0) continue;
      final minPay = s.nearestUnpaidStatement?.remainingAmount ?? s.totalUnpaidBill;
      paylaterDebts.add(
        PayoffDebtInput(
          // Negative ID avoids collisions with fixed DebtEntity IDs.
          id: -s.cardId,
          name: s.cardName,
          balance: s.totalUnpaidBill,
          minimumPayment: minPay > 0 ? minPay : s.totalUnpaidBill,
          // Precomputed installment interest is already inside totalUnpaidBill.
          interestRateBps: 0,
          isPaylater: true,
        ),
      );
    }
  }
  return _simulateDebtPayoff.compare(
    debts: debts,
    extraMonthlyPayment: extra,
    paylaterDebts: paylaterDebts,
  );
});
