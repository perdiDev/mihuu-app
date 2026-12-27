import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/cards/domain/entities/card_entity.dart';
import 'package:mihuu/features/cards/domain/entities/paylater_entities.dart';
import 'package:mihuu/features/cards/domain/usecases/paylater_billing_calculator.dart';

void main() {
  CardEntity buildPaylaterCard({required int creditLimit}) {
    final now = DateTime.utc(2026, 12, 1);
    return CardEntity(
      id: 1,
      name: 'SPayLater',
      kind: CardType.paylater,
      initialBalance: 0,
      creditLimit: creditLimit,
      billingDay: 25,
      dueDay: 5,
      colorHex: 0xFF8C6FB8,
      iconKey: 'credit_card',
      isDefault: false,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('PaylaterBillingCalculator principal vs interest separation', () {
    test('calibrates opening balances from Sisa Limit Saat Ini exactly', () {
      const creditLimit = 750000;
      const remainingLimit = 131401;
      const rawItems = [
        PaylaterOpeningBalanceInput(
          billingYear: 2026,
          billingMonth: 12,
          amount: 234166,
        ),
        PaylaterOpeningBalanceInput(
          billingYear: 2027,
          billingMonth: 1,
          amount: 148696,
        ),
        PaylaterOpeningBalanceInput(
          billingYear: 2027,
          billingMonth: 2,
          amount: 148698,
        ),
        PaylaterOpeningBalanceInput(
          billingYear: 2027,
          billingMonth: 3,
          amount: 105144,
        ),
        PaylaterOpeningBalanceInput(
          billingYear: 2027,
          billingMonth: 4,
          amount: 41210,
        ),
        PaylaterOpeningBalanceInput(
          billingYear: 2027,
          billingMonth: 5,
          amount: 17022,
        ),
      ];

      final allocated = PaylaterBillingCalculator.allocateOpeningBalances(
        creditLimit: creditLimit,
        remainingLimit: remainingLimit,
        items: rawItems,
      );

      final sumTotal = allocated.fold<int>(0, (s, i) => s + i.amount);
      final sumPrincipal =
          allocated.fold<int>(0, (s, i) => s + i.principalAmount);
      final sumInterest =
          allocated.fold<int>(0, (s, i) => s + i.interestFeeAmount);

      expect(sumTotal, 694936);
      expect(sumPrincipal, 618599);
      expect(sumInterest, 76337);

      final now = DateTime.utc(2026, 12, 10);
      final entries = <PaylaterEntryEntity>[
        for (var i = 0; i < allocated.length; i++)
          PaylaterEntryEntity(
            id: i + 1,
            cardId: 1,
            entryType: PaylaterEntryType.openingBalance,
            amount: allocated[i].amount,
            principalAmount: allocated[i].principalAmount,
            interestFeeAmount: allocated[i].interestFeeAmount,
            billingYear: allocated[i].billingYear,
            billingMonth: allocated[i].billingMonth,
            title: 'Saldo Awal Tagihan',
            createdAt: now,
            updatedAt: now,
          ),
      ];

      final summary = PaylaterBillingCalculator.buildAccountSummary(
        card: buildPaylaterCard(creditLimit: creditLimit),
        entries: entries,
        payments: const [],
        referenceDate: now,
      );

      expect(summary.usedLimit, 618599);
      expect(summary.totalUnpaidInterest, 76337);
      expect(summary.availableLimit, 131401);
      expect(summary.totalUnpaidBill, 694936);

      // Full payment of December statement restores ONLY December's principal.
      final decStatement = summary.statements.first;
      final decSplit = PaylaterBillingCalculator.splitPaymentPrincipalInterest(
        paymentAmount: decStatement.remainingAmount,
        remainingPrincipal: decStatement.remainingPrincipal,
        remainingInterest: decStatement.remainingInterest,
      );

      expect(decSplit.principalPaid + decSplit.interestPaid, 234166);
      expect(decSplit.principalPaid, decStatement.remainingPrincipal);
      expect(decSplit.interestPaid, decStatement.remainingInterest);

      final payment = PaylaterPaymentEntity(
        id: 1,
        cardId: 1,
        sourceCardId: 2,
        billingYear: 2026,
        billingMonth: 12,
        amount: 234166,
        principalPaid: decSplit.principalPaid,
        interestPaid: decSplit.interestPaid,
        paidAt: now,
        createdAt: now,
      );

      final afterPay = PaylaterBillingCalculator.buildAccountSummary(
        card: buildPaylaterCard(creditLimit: creditLimit),
        entries: entries,
        payments: [payment],
        referenceDate: now,
      );

      expect(afterPay.totalUnpaidBill, 694936 - 234166);
      expect(afterPay.availableLimit, 131401 + decSplit.principalPaid);
      expect(afterPay.usedLimit, 618599 - decSplit.principalPaid);

      // Deleting the payment restores exact original figures.
      final afterDelete = PaylaterBillingCalculator.buildAccountSummary(
        card: buildPaylaterCard(creditLimit: creditLimit),
        entries: entries,
        payments: const [],
        referenceDate: now,
      );

      expect(afterDelete.usedLimit, 618599);
      expect(afterDelete.totalUnpaidInterest, 76337);
      expect(afterDelete.availableLimit, 131401);
      expect(afterDelete.totalUnpaidBill, 694936);
    });

    test('installment schedule splits principal and interest independently', () {
      final schedule = PaylaterBillingCalculator.buildSchedule(
        occurredAt: DateTime(2026, 12, 10),
        billingDay: 25,
        principalAmount: 100000,
        scheme: PaylaterPaymentScheme.installment,
        tenureMonths: 3,
        installmentFee: 10000,
      );

      expect(schedule.length, 3);
      final sumPrincipal =
          schedule.fold<int>(0, (s, d) => s + d.principalAmount);
      final sumInterest =
          schedule.fold<int>(0, (s, d) => s + d.interestFeeAmount);
      final sumAmount = schedule.fold<int>(0, (s, d) => s + d.amount);

      expect(sumPrincipal, 100000);
      expect(sumInterest, 10000);
      expect(sumAmount, 110000);
      // Remainder goes to final installment.
      expect(schedule.last.principalAmount, 33334);
      expect(schedule.last.interestFeeAmount, 3334);
    });
  });
}
