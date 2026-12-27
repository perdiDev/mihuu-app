import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/debts/domain/usecases/calculate_installment_schedule.dart';

void main() {
  const calculator = CalculateInstallmentSchedule();

  test('matches flat-fee schedule sum exactly across 6 months', () {
    final result = calculator.calculate(
      principalAmount: 700000,
      tenureMonths: 6,
      flatFee: 75599,
      mode: InstallmentInterestMode.flatFee,
      firstDueDate: DateTime(2026, 10, 6),
      totalPaid: 258534, // First 2 installments paid (129267 * 2)
      now: DateTime(2026, 12, 27),
    );

    expect(result.totalPayable, 775599);
    expect(result.items.length, 6);
    expect(result.items[0].amount, 129267);
    expect(result.items[5].amount, 129264);
    expect(
      result.items.fold<int>(0, (sum, i) => sum + i.amount),
      result.totalPayable,
    );
    expect(result.items[0].status, InstallmentStatus.paid);
    expect(result.items[1].status, InstallmentStatus.paid);
    expect(result.items[2].status, InstallmentStatus.overdue);
    expect(result.items[3].status, InstallmentStatus.upcoming);
  });

  test('calculates annual rate in bps accurately with integer math', () {
    final result = calculator.calculate(
      principalAmount: 1200000,
      tenureMonths: 12,
      annualRateBps: 1200, // 12% per year
      mode: InstallmentInterestMode.annualRateBps,
    );

    expect(result.totalInterestOrFee, 144000);
    expect(result.totalPayable, 1344000);
    expect(result.monthlyAmount, 112000);
  });
}
