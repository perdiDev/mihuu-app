import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/debts/domain/entities/debt_entity.dart';
import 'package:mihuu/features/debts/domain/entities/payoff_simulation.dart';
import 'package:mihuu/features/debts/domain/usecases/simulate_debt_payoff.dart';

DebtEntity _makeDebt({
  required int id,
  required String name,
  required int principal,
  required int minPayment,
  required int interestBps,
  DebtType type = DebtType.debt,
}) {
  final now = DateTime(2026, 1, 1);
  return DebtEntity(
    id: id,
    name: name,
    counterparty: 'Test',
    type: type,
    principalAmount: principal,
    minimumPayment: minPayment,
    interestRateBps: interestBps,
    isSettled: false,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  const simulator = SimulateDebtPayoff();

  test('Snowball pays off smallest balance first', () {
    final debts = [
      _makeDebt(
        id: 1,
        name: 'Kartu Besar',
        principal: 10000000,
        minPayment: 200000,
        interestBps: 2400, // 24%
      ),
      _makeDebt(
        id: 2,
        name: 'Pinjaman Kecil',
        principal: 1500000,
        minPayment: 200000,
        interestBps: 600, // 6%
      ),
    ];

    final result = simulator.compare(
      debts: debts,
      extraMonthlyPayment: 500000,
    );

    expect(result.snowball.steps.first.debtId, 2);
    expect(result.avalanche.isCompleted, isTrue);
    expect(result.snowball.isCompleted, isTrue);
    expect(result.interestSaved, greaterThan(0));
    expect(
      result.avalanche.totalInterestPaid,
      lessThan(result.snowball.totalInterestPaid),
    );
    expect(result.recommendedStrategy, PayoffStrategy.avalanche);
  });

  test('Zero-interest debt finishes in exact expected months', () {
    final debts = [
      _makeDebt(
        id: 1,
        name: 'Utang Teman',
        principal: 1000000,
        minPayment: 250000,
        interestBps: 0,
      ),
    ];

    final result = simulator.compare(
      debts: debts,
      extraMonthlyPayment: 0,
    );

    expect(result.snowball.isCompleted, isTrue);
    expect(result.snowball.monthsToPayoff, 4);
    expect(result.snowball.totalInterestPaid, 0);
  });

  test('Receivables are excluded from payoff simulation', () {
    final debts = [
      _makeDebt(
        id: 1,
        name: 'Piutang Andi',
        principal: 5000000,
        minPayment: 500000,
        interestBps: 0,
        type: DebtType.receivable,
      ),
    ];

    final result = simulator.compare(
      debts: debts,
      extraMonthlyPayment: 500000,
    );

    expect(result.snowball.steps, isEmpty);
    expect(result.snowball.monthsToPayoff, 0);
  });

  test('Guardrail stops simulation at maxMonths when payment cannot cover interest', () {
    final debts = [
      _makeDebt(
        id: 1,
        name: 'Bunga Tinggi',
        principal: 10000000,
        minPayment: 50000,
        interestBps: 3600, // 36%/yr -> 300k/mo interest > 50k payment
      ),
    ];

    final result = simulator.simulate(
      debts: debts,
      extraMonthlyPayment: 0,
      strategy: PayoffStrategy.avalanche,
    );

    expect(result.isCompleted, isFalse);
    expect(result.monthsToPayoff, SimulateDebtPayoff.maxMonths);
  });

  test('PayLater accounts are included without double-counting interest', () {
    final result = simulator.compare(
      debts: const [],
      extraMonthlyPayment: 0,
      paylaterDebts: const [
        PayoffDebtInput(
          id: -1,
          name: 'SPayLater',
          balance: 694936,
          minimumPayment: 234166,
          interestRateBps: 0,
          isPaylater: true,
        ),
      ],
    );

    expect(result.snowball.isCompleted, isTrue);
    expect(result.snowball.monthsToPayoff, 3);
    expect(result.snowball.totalInterestPaid, 0);
    expect(result.snowball.steps.single.isPaylater, isTrue);
    expect(result.snowball.steps.single.name, 'SPayLater');
  });
}
