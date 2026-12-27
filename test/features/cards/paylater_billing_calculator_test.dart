import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/cards/domain/entities/card_entity.dart';
import 'package:mihuu/features/cards/domain/entities/paylater_entities.dart';
import 'package:mihuu/features/cards/domain/usecases/paylater_billing_calculator.dart';

void main() {
  group('PaylaterBillingCalculator', () {
    test('clamps billing day 31 to end of short and leap months', () {
      expect(PaylaterBillingCalculator.clampDayToMonth(2026, 2, 31), 28);
      expect(PaylaterBillingCalculator.clampDayToMonth(2024, 2, 31), 29);
      expect(PaylaterBillingCalculator.clampDayToMonth(2026, 4, 31), 30);
      expect(PaylaterBillingCalculator.clampDayToMonth(2026, 12, 31), 31);
    });

    test('auto-routes transaction date relative to billing day', () {
      // On or before cutoff -> current month cycle
      expect(
        PaylaterBillingCalculator.routeTransactionToCycle(
          occurredAt: DateTime(2026, 12, 25),
          billingDay: 25,
        ),
        const PaylaterBillingCycle(year: 2026, month: 12),
      );
      // After cutoff -> next month cycle (with year rollover)
      expect(
        PaylaterBillingCalculator.routeTransactionToCycle(
          occurredAt: DateTime(2026, 12, 26),
          billingDay: 25,
        ),
        const PaylaterBillingCycle(year: 2027, month: 1),
      );
      // billing_day = 31 in Feb 2026 clamps to 28 -> Feb 28 stays in Feb
      expect(
        PaylaterBillingCalculator.routeTransactionToCycle(
          occurredAt: DateTime(2026, 2, 28),
          billingDay: 31,
        ),
        const PaylaterBillingCycle(year: 2026, month: 2),
      );
    });

    test('splits installment schedule with remainder in last installment', () {
      final schedule = PaylaterBillingCalculator.buildSchedule(
        occurredAt: DateTime(2026, 12, 27),
        billingDay: 25,
        principalAmount: 100000,
        scheme: PaylaterPaymentScheme.installment,
        tenureMonths: 3,
        installmentFee: 0,
      );

      expect(schedule.length, 3);
      expect(schedule[0].cycle, const PaylaterBillingCycle(year: 2027, month: 1));
      expect(schedule[1].cycle, const PaylaterBillingCycle(year: 2027, month: 2));
      expect(schedule[2].cycle, const PaylaterBillingCycle(year: 2027, month: 3));
      expect(schedule[0].amount, 33333);
      expect(schedule[1].amount, 33333);
      expect(schedule[2].amount, 33334);
      expect(
        schedule.fold<int>(0, (sum, s) => sum + s.amount),
        100000,
      );
    });

    test('computes integer-safe flat and percent installment fees', () {
      expect(
        PaylaterBillingCalculator.computeInstallmentFee(
          principalAmount: 1000000,
          feeMode: PaylaterFeeMode.flat,
          feeValue: 25000,
          tenureMonths: 6,
        ),
        25000,
      );
      // 2.50% (250 hundredths) of 1.000.000 = 25.000
      expect(
        PaylaterBillingCalculator.computeInstallmentFee(
          principalAmount: 1000000,
          feeMode: PaylaterFeeMode.percent,
          feeValue: 250,
          tenureMonths: 6,
        ),
        25000,
      );
    });

    test('computes usedLimit, availableLimit, and statement statuses accurately',
        () {
      final now = DateTime(2026, 12, 27);
      final card = CardEntity(
        id: 1,
        name: 'SPayLater',
        kind: CardType.paylater,
        initialBalance: 0,
        creditLimit: 2000000,
        billingDay: 25,
        dueDay: 5,
        colorHex: 0xFF8C6FB8,
        iconKey: 'credit_card',
        isDefault: false,
        createdAt: now,
        updatedAt: now,
      );

      final entries = [
        PaylaterEntryEntity(
          id: 1,
          cardId: 1,
          entryType: PaylaterEntryType.openingBalance,
          amount: 245166,
          billingYear: 2026,
          billingMonth: 12,
          title: 'Saldo Awal Tagihan',
          createdAt: now,
          updatedAt: now,
        ),
        PaylaterEntryEntity(
          id: 2,
          cardId: 1,
          entryType: PaylaterEntryType.openingBalance,
          amount: 148696,
          billingYear: 2027,
          billingMonth: 1,
          title: 'Saldo Awal Tagihan',
          createdAt: now,
          updatedAt: now,
        ),
        PaylaterEntryEntity(
          id: 3,
          cardId: 1,
          entryType: PaylaterEntryType.refund,
          amount: 45166,
          billingYear: 2026,
          billingMonth: 12,
          title: 'Refund',
          createdAt: now,
          updatedAt: now,
        ),
      ];

      final payments = [
        PaylaterPaymentEntity(
          id: 1,
          cardId: 1,
          sourceCardId: 2,
          billingYear: 2026,
          billingMonth: 12,
          amount: 200000,
          paidAt: now,
          createdAt: now,
        ),
      ];

      final summary = PaylaterBillingCalculator.buildAccountSummary(
        card: card,
        entries: entries,
        payments: payments,
        referenceDate: now,
      );

      // Dec 2026: 245166 - 45166 - 200000 = 0 (paid)
      // Jan 2027: 148696 (upcoming)
      expect(summary.statements.length, 2);
      expect(summary.statements[0].remainingAmount, 0);
      expect(summary.statements[0].status, PaylaterStatementStatus.paid);
      expect(summary.statements[1].remainingAmount, 148696);
      expect(summary.statements[1].status, PaylaterStatementStatus.upcoming);
      expect(summary.usedLimit, 148696);
      expect(summary.availableLimit, 2000000 - 148696);
    });
  });
}
