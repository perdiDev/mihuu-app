import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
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
    required this.totalActiveReceivable,
    required this.activeDebtCount,
    required this.activeReceivableCount,
  });

  final int totalActiveDebt;
  final int totalActiveReceivable;
  final int activeDebtCount;
  final int activeReceivableCount;
}

final activeDebtsSummaryProvider = Provider<DebtsSummary>((ref) {
  final debts = ref.watch(debtsStreamProvider).value ?? const [];
  int totalDebt = 0;
  int totalReceivable = 0;
  int debtCount = 0;
  int receivableCount = 0;

  for (final d in debts) {
    if (d.isSettled) continue;
    if (d.type == DebtType.debt) {
      totalDebt += d.remainingAmount;
      debtCount++;
    } else {
      totalReceivable += d.remainingAmount;
      receivableCount++;
    }
  }

  return DebtsSummary(
    totalActiveDebt: totalDebt,
    totalActiveReceivable: totalReceivable,
    activeDebtCount: debtCount,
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

const _simulateDebtPayoff = SimulateDebtPayoff();

final payoffComparisonProvider = Provider<PayoffComparisonResult>((ref) {
  final debts = ref.watch(debtsStreamProvider).value ?? const [];
  final extra = ref.watch(extraMonthlyPaymentProvider);
  return _simulateDebtPayoff.compare(
    debts: debts,
    extraMonthlyPayment: extra,
  );
});
