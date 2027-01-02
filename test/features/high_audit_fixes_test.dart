import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/dashboard/domain/entities/monthly_wrapped_data.dart';
import 'package:mihuu/features/receipt_scanner/domain/entities/ocr_text_block.dart';
import 'package:mihuu/features/receipt_scanner/domain/usecases/receipt_parser.dart';
import 'package:mihuu/features/special_dates/domain/entities/special_date_entity.dart';
import 'package:mihuu/features/statement_import/domain/bank_statement_parser.dart';
import 'package:mihuu/features/subscriptions/domain/entities/subscription_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';
import 'package:mihuu/features/transactions/domain/usecases/outlier_detector.dart';

void main() {
  test('ReceiptParser matches TOTAL BAYAR, ignores pure-letter OCR words, and strips non-zero cents',
      () {
    const parser = ReceiptParser();
    final lines = [
      const OcrTextLine(
        text: 'TOKO KOPI NUSANTARA',
        boundingBox: OcrBoundingBox(left: 10, top: 10, right: 200, bottom: 30),
      ),
      const OcrTextLine(
        text: 'Kopi Susu LOO',
        boundingBox: OcrBoundingBox(left: 10, top: 45, right: 150, bottom: 65),
      ),
      const OcrTextLine(
        text: 'TOTAL BAYAR Rp 45.000,50',
        boundingBox: OcrBoundingBox(left: 10, top: 90, right: 220, bottom: 110),
      ),
      const OcrTextLine(
        text: 'TUNAI Rp 50.000',
        boundingBox: OcrBoundingBox(left: 10, top: 120, right: 220, bottom: 140),
      ),
      const OcrTextLine(
        text: 'KEMBALI Rp 5.000',
        boundingBox: OcrBoundingBox(left: 10, top: 150, right: 220, bottom: 170),
      ),
    ];

    final parsed = parser.parse(lines);
    expect(parsed.totalAmount, 45000);
    // "Kopi Susu LOO" must not be misread as Rp100.
    expect(parsed.items, isEmpty);
  });

  test('BankStatementParser handles semicolon CSV with decimal commas, separate Debit/Credit columns, and ignores TRX IDs/timestamps',
      () {
    const csv = '''
Tanggal;Keterangan;Ref;Debit;Kredit
01/04/2026;Gaji Bulanan;TRX-20260401-99;0;5.000.000,00
02/04/2026;Kopi Pagi 14:30:00;TRX-20260402-01;35.000,00;0
''';
    final drafts = BankStatementParser.parseCsv(csv);
    expect(drafts.length, 2);

    expect(drafts[0].type, TransactionKind.income);
    expect(drafts[0].amount, 5000000);
    expect(drafts[0].title, 'Gaji Bulanan');

    expect(drafts[1].type, TransactionKind.expense);
    expect(drafts[1].amount, 35000);
  });

  test('SpecialDateEntity handles Feb 29 consistently in non-leap years', () {
    final leapBirthday = SpecialDateEntity(
      id: 1,
      title: 'Ulang Tahun Kabisat',
      kind: SpecialDateKind.birthday,
      month: 2,
      day: 29,
      message: 'Selamat!',
      isActive: true,
      createdAt: DateTime.utc(2024, 1, 1),
    );

    final feb28NonLeap = DateTime(2026, 2, 28);
    expect(leapBirthday.daysUntil(feb28NonLeap), 0);
    expect(leapBirthday.matchesDate(feb28NonLeap), isTrue);

    final feb28Leap = DateTime(2028, 2, 28);
    expect(leapBirthday.daysUntil(feb28Leap), 1);
    expect(leapBirthday.matchesDate(feb28Leap), isFalse);
    expect(leapBirthday.matchesDate(DateTime(2028, 2, 29)), isTrue);
  });

  test('buildMonthlyWrapped computes accurate noSpendDays for past months', () {
    final aprilTx = [
      TransactionEntity(
        id: 1,
        title: 'Makan',
        amount: 50000,
        type: TransactionKind.expense,
        nature: TransactionNature.regular,
        categoryId: 1,
        cardId: 1,
        occurredAt: DateTime(2025, 4, 5),
        createdAt: DateTime(2025, 4, 5),
      ),
      TransactionEntity(
        id: 2,
        title: 'Transfer Internal',
        amount: 500000,
        type: TransactionKind.expense,
        nature: TransactionNature.walletTransfer,
        categoryId: 1,
        cardId: 1,
        occurredAt: DateTime(2025, 4, 6),
        createdAt: DateTime(2025, 4, 6),
      ),
    ];

    final wrapped = buildMonthlyWrapped(
      monthLabel: 'April 2025',
      transactions: aprilTx,
      year: 2025,
      month: 4,
    );
    // April 2025 has 30 days; 1 spending day -> 29 no-spend days.
    expect(wrapped.noSpendDays, 29);
    // Internal transfer is excluded from totalTransactions.
    expect(wrapped.totalTransactions, 1);
  });

  test('OutlierDetector ignores internal wallet transfers', () {
    final now = DateTime(2026, 4, 1);
    final txs = [
      TransactionEntity(
        id: 1,
        title: 'Makan 1',
        amount: 30000,
        type: TransactionKind.expense,
        nature: TransactionNature.regular,
        categoryId: 1,
        cardId: 1,
        occurredAt: now,
        createdAt: now,
      ),
      TransactionEntity(
        id: 2,
        title: 'Makan 2',
        amount: 30000,
        type: TransactionKind.expense,
        nature: TransactionNature.regular,
        categoryId: 1,
        cardId: 1,
        occurredAt: now,
        createdAt: now,
      ),
      TransactionEntity(
        id: 3,
        title: 'Transfer Besar',
        amount: 5000000,
        type: TransactionKind.expense,
        nature: TransactionNature.walletTransfer,
        categoryId: 1,
        cardId: 1,
        occurredAt: now,
        createdAt: now,
      ),
    ];
    expect(OutlierDetector.findOutlierIds(txs), isEmpty);
  });

  test('SubscriptionEntity.trialDaysRemaining converts UTC trialEndsAt to local day',
      () {
    final localEnd = DateTime(2026, 5, 10, 0, 30);
    final sub = SubscriptionEntity(
      id: 1,
      name: 'Music',
      amount: 55000,
      billingCycle: SubscriptionCycle.monthly,
      isFreeTrial: true,
      trialEndsAt: localEnd.toUtc(),
      nextBillingDate: localEnd.toUtc(),
      isActive: true,
      createdAt: DateTime.utc(2026, 5, 1),
    );
    expect(sub.trialDaysRemaining(DateTime(2026, 5, 8, 12, 0)), 2);
  });
}
