import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/database/app_database.dart';
import 'package:mihuu/features/backup/data/backup_repository.dart';
import 'package:mihuu/features/dashboard/domain/entities/daily_micro_quest.dart';
import 'package:mihuu/features/dashboard/domain/usecases/compute_cashflow_runway.dart';
import 'package:mihuu/features/merchants/domain/top_merchant_calculator.dart';
import 'package:mihuu/features/statement_import/domain/bank_statement_parser.dart';
import 'package:mihuu/features/transactions/data/datasources/transaction_local_datasource.dart';
import 'package:mihuu/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mihuu/features/transactions/domain/entities/category_entity.dart';
import 'package:mihuu/features/transactions/domain/entities/transaction_entity.dart';

TransactionEntity _tx({
  required int id,
  required String title,
  required int amount,
  required DateTime occurredAt,
  TransactionKind type = TransactionKind.expense,
}) {
  return TransactionEntity(
    id: id,
    title: title,
    amount: amount,
    type: type,
    categoryId: 1,
    cardId: 1,
    occurredAt: occurredAt,
    createdAt: occurredAt,
  );
}

void main() {
  group('CashflowRunwayCalculator', () {
    test('calculates honest days remaining and date label', () {
      final now = DateTime(2026, 12, 24);
      final txs = [
        _tx(id: 1, title: 'Makan', amount: 100000, occurredAt: DateTime(2026, 12, 15)),
        _tx(id: 2, title: 'Kopi', amount: 100000, occurredAt: DateTime(2026, 12, 24)),
      ];
      final res = CashflowRunwayCalculator.compute(
        currentBalance: 380000,
        recentTransactions: txs,
        now: now,
        windowDays: 30,
      );
      expect(res.hasData, isTrue);
      // 10-day span: 200,000 / 10 = 20,000/day -> 380,000 / 20,000 = 19 days
      expect(res.dailyAverageExpense, 20000);
      expect(res.daysRemaining, 19);
      expect(res.message, contains('19 hari lagi'));
      expect(res.message, contains('12 Januari'));
    });

    test('handles zero expense history gracefully', () {
      final res = CashflowRunwayCalculator.compute(
        currentBalance: 500000,
        recentTransactions: const [],
        now: DateTime(2026, 12, 24),
      );
      expect(res.hasData, isFalse);
      expect(res.daysRemaining, isNull);
    });
  });

  group('TopMerchantCalculator', () {
    test('groups case-insensitively and sorts descending by total spending', () {
      final txs = [
        _tx(id: 1, title: 'Indomaret', amount: 150000, occurredAt: DateTime(2026, 12, 1)),
        _tx(id: 2, title: 'indomaret ', amount: 230000, occurredAt: DateTime(2026, 12, 10)),
        _tx(id: 3, title: 'Alfamart', amount: 90000, occurredAt: DateTime(2026, 12, 5)),
        _tx(
          id: 4,
          title: 'Gaji',
          amount: 5000000,
          type: TransactionKind.income,
          occurredAt: DateTime(2026, 12, 1),
        ),
      ];
      final ranked = TopMerchantCalculator.compute(txs);
      expect(ranked.length, 2);
      expect(ranked.first.merchantName.toLowerCase(), 'indomaret');
      expect(ranked.first.totalAmount, 380000);
      expect(ranked.first.visitCount, 2);
      expect(ranked.last.merchantName, 'Alfamart');
    });
  });

  group('DailyMicroQuest', () {
    test('returns deterministic quest for the same calendar day', () {
      final q1 = DailyMicroQuest.forDate(DateTime(2026, 12, 24));
      final q2 = DailyMicroQuest.forDate(DateTime(2026, 12, 24));
      expect(q1.id, q2.id);
      expect(q1.title, isNotEmpty);
    });
  });

  group('BankStatementParser', () {
    test('parses Indonesian bank CSV rows into drafts', () {
      const csv = '''
Tanggal,Keterangan,Tipe,Nominal
2026-12-20,INDOMARET POINT,DB,Rp45.000
2026-12-21,TRANSFER GAJI,CR,Rp3.500.000
''';
      final drafts = BankStatementParser.parseCsv(csv);
      expect(drafts.length, 2);
      expect(drafts[0].title, 'INDOMARET POINT');
      expect(drafts[0].amount, 45000);
      expect(drafts[0].type, TransactionKind.expense);
      expect(drafts[1].title, 'TRANSFER GAJI');
      expect(drafts[1].amount, 3500000);
      expect(drafts[1].type, TransactionKind.income);
    });

    test('extracts text from FlateDecode PDF streams offline', () {
      const content = 'BT (24/12/2026 KOPI KENANGAN Rp28.000 DB) Tj ET';
      final compressed = ZLibEncoder().convert(latin1.encode(content));
      final pdfBytes = Uint8List.fromList([
        ...latin1.encode('%PDF-1.4\n1 0 obj\nstream\n'),
        ...compressed,
        ...latin1.encode('\nendstream\nendobj\n%%EOF'),
      ]);
      final drafts = BankStatementParser.parseBytes(
        bytes: pdfBytes,
        fileName: 'mutasi.pdf',
      );
      expect(drafts.length, 1);
      expect(drafts.first.amount, 28000);
      expect(drafts.first.type, TransactionKind.expense);
    });
  });

  group('Soft delete, trash, duplicate guard & auto-backup rotation', () {
    late AppDatabase db;
    late TransactionRepositoryImpl repo;
    late int categoryId;
    late int cardId;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = TransactionRepositoryImpl(TransactionLocalDataSource(db));
      final cats = await db.select(db.categories).get();
      final cards = await db.select(db.cards).get();
      categoryId = cats.first.id;
      cardId = cards.first.id;
    });

    tearDown(() async {
      await db.close();
    });

    test('soft delete moves transaction to trash and restore brings it back', () async {
      final now = DateTime(2026, 12, 24, 10, 0);
      final id = await repo.saveTransaction(
        title: 'Bakso',
        amount: 25000,
        type: TransactionKind.expense,
        categoryId: categoryId,
        cardId: cardId,
        occurredAt: now,
      );

      await repo.deleteTransaction(id);

      final active = await repo
          .watchTransactionsByMonth(year: 2026, month: 12)
          .first;
      expect(active, isEmpty);

      final trash = await repo.watchTrashTransactions().first;
      expect(trash.length, 1);
      expect(trash.first.id, id);

      await repo.restoreTransaction(id);
      final restored = await repo
          .watchTransactionsByMonth(year: 2026, month: 12)
          .first;
      expect(restored.length, 1);
      expect(restored.first.title, 'Bakso');
    });

    test('findRecentDuplicates detects same amount and category within 15 min', () async {
      final now = DateTime.now().toUtc();
      await repo.saveTransaction(
        title: 'Es Teh',
        amount: 12000,
        type: TransactionKind.expense,
        categoryId: categoryId,
        cardId: cardId,
        occurredAt: now,
      );

      final dups = await repo.findRecentDuplicates(
        amount: 12000,
        categoryId: categoryId,
        referenceTime: now.add(const Duration(minutes: 5)),
        withinMinutes: 15,
      );
      expect(dups.length, 1);
      expect(dups.first.title, 'Es Teh');
    });

    test('rotateAutoBackups keeps at most 3 latest files', () async {
      final backupRepo = BackupRepository(db);
      final tempDir = await Directory.systemTemp.createTemp('mihuu_rot_');
      try {
        for (var i = 1; i <= 5; i++) {
          final file = File(
            '${tempDir.path}/${BackupRepository.autoBackupPrefix}2026120${i}_120000.json',
          );
          await file.writeAsString('{}');
        }
        final deleted = await backupRepo.rotateAutoBackups(tempDir, maxVersions: 3);
        expect(deleted, 2);
        final remaining = tempDir.listSync().whereType<File>().toList();
        expect(remaining.length, 3);
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });
}
