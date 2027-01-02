import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';
import '../../savings/domain/entities/savings_entry_type.dart';
import '../../transactions/domain/entities/transaction_nature.dart';

class LocalBackupFileInfo {
  const LocalBackupFileInfo({
    required this.path,
    required this.fileName,
    required this.modifiedAt,
    required this.sizeBytes,
  });

  final String path;
  final String fileName;
  final DateTime modifiedAt;
  final int sizeBytes;
}

class BackupResult {
  const BackupResult({required this.success, required this.message});
  final bool success;
  final String message;
}

class BackupRepository {
  const BackupRepository(this._db);
  final AppDatabase _db;

  Future<String> buildJsonBackup() async {
    final categories = await _db.select(_db.categories).get();
    final cards = await _db.select(_db.cards).get();
    final transactions = await _db.select(_db.transactions).get();
    final transactionSplits = await _db.select(_db.transactionSplits).get();
    final budgets = await _db.select(_db.budgets).get();
    final budgetCategories = await _db.select(_db.budgetCategories).get();
    final goals = await _db.select(_db.savingsGoals).get();
    final savingsEntries = await _db.select(_db.savingsEntries).get();
    final recurring = await _db.select(_db.recurringTransactions).get();
    final templates = await _db.select(_db.transactionTemplates).get();
    final debts = await _db.select(_db.debts).get();
    final debtPayments = await _db.select(_db.debtPayments).get();
    final paylaterEntries = await _db.select(_db.paylaterEntries).get();
    final paylaterPayments = await _db.select(_db.paylaterPayments).get();
    final coolingOffItems = await _db.select(_db.coolingOffItems).get();
    final trackedItems = await _db.select(_db.trackedItems).get();
    final specialDates = await _db.select(_db.specialDates).get();
    final timeCapsules = await _db.select(_db.timeCapsules).get();
    final subscriptions = await _db.select(_db.subscriptions).get();
    final priceBookEntries = await _db.select(_db.priceBookEntries).get();
    final shoppingItems = await _db.select(_db.shoppingItems).get();
    final arisanGroups = await _db.select(_db.arisanGroups).get();
    final favoriteAccounts = await _db.select(_db.favoriteAccounts).get();

    final payload = <String, Object?>{
      'app': 'mihuu',
      'schemaVersion': _db.schemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'categories': categories
          .map((c) => {
                'id': c.id,
                'name': c.name,
                'description': c.description,
                'type': c.type.name,
                'iconKey': c.iconKey,
                'colorHex': c.colorHex,
                'isDefault': c.isDefault,
              })
          .toList(),
      'cards': cards
          .map((c) => {
                'id': c.id,
                'name': c.name,
                'kind': c.kind.name,
                'initialBalance': c.initialBalance,
                'creditLimit': c.creditLimit,
                'billingDay': c.billingDay,
                'dueDay': c.dueDay,
                'colorHex': c.colorHex,
                'iconKey': c.iconKey,
                'isDefault': c.isDefault,
                'isHidden': c.isHidden,
                'createdAt': c.createdAt.toUtc().toIso8601String(),
                'updatedAt': c.updatedAt.toUtc().toIso8601String(),
              })
          .toList(),
      'transactions': transactions
          .map((t) => {
                'id': t.id,
                'title': t.title,
                'amount': t.amount,
                'type': t.type.name,
                'nature': t.nature.name,
                'categoryId': t.categoryId,
                'cardId': t.cardId,
                'occurredAt': t.occurredAt.toUtc().toIso8601String(),
                'note': t.note,
                'tag': t.tag,
                'transferGroupId': t.transferGroupId,
                'parentTransferGroupId': t.parentTransferGroupId,
                'imagePath': t.imagePath,
                'mood': t.mood,
                'isWorthIt': t.isWorthIt,
                'isPinned': t.isPinned,
                'postPurchaseRating': t.postPurchaseRating,
                'deletedAt': t.deletedAt?.toUtc().toIso8601String(),
                'createdAt': t.createdAt.toUtc().toIso8601String(),
              })
          .toList(),
      'transactionSplits': transactionSplits
          .map((s) => {
                'id': s.id,
                'transactionId': s.transactionId,
                'categoryId': s.categoryId,
                'amount': s.amount,
                'note': s.note,
              })
          .toList(),
      'debts': debts
          .map((d) => {
                'id': d.id,
                'name': d.name,
                'counterparty': d.counterparty,
                'type': d.type,
                'principalAmount': d.principalAmount,
                'minimumPayment': d.minimumPayment,
                'interestRateBps': d.interestRateBps,
                'tenureMonths': d.tenureMonths,
                'upfrontFee': d.upfrontFee,
                'upfrontFeeMode': d.upfrontFeeMode,
                'installmentFee': d.installmentFee,
                'lateFee': d.lateFee,
                'referenceId': d.referenceId,
                'startDate': d.startDate?.toUtc().toIso8601String(),
                'interestMode': d.interestMode,
                'paymentFrequency': d.paymentFrequency,
                'reminderEnabled': d.reminderEnabled,
                'reminderDaysBefore': d.reminderDaysBefore,
                'cardId': d.cardId,
                'transactionId': d.transactionId,
                'dueDate': d.dueDate?.toUtc().toIso8601String(),
                'note': d.note,
                'isSettled': d.isSettled,
                'createdAt': d.createdAt.toUtc().toIso8601String(),
                'updatedAt': d.updatedAt.toUtc().toIso8601String(),
              })
          .toList(),
      'debtPayments': debtPayments
          .map((p) => {
                'id': p.id,
                'debtId': p.debtId,
                'amount': p.amount,
                'lateFee': p.lateFee,
                'installmentIndex': p.installmentIndex,
                'paidAt': p.paidAt.toUtc().toIso8601String(),
                'cardId': p.cardId,
                'transactionId': p.transactionId,
                'note': p.note,
                'createdAt': p.createdAt.toUtc().toIso8601String(),
              })
          .toList(),
      'paylaterEntries': paylaterEntries
          .map((e) => {
                'id': e.id,
                'cardId': e.cardId,
                'transactionId': e.transactionId,
                'entryType': e.entryType,
                'amount': e.amount,
                'principalAmount': e.principalAmount,
                'interestFeeAmount': e.interestFeeAmount,
                'billingYear': e.billingYear,
                'billingMonth': e.billingMonth,
                'installmentIndex': e.installmentIndex,
                'installmentTotal': e.installmentTotal,
                'title': e.title,
                'note': e.note,
                'createdAt': e.createdAt.toUtc().toIso8601String(),
                'updatedAt': e.updatedAt.toUtc().toIso8601String(),
              })
          .toList(),
      'paylaterPayments': paylaterPayments
          .map((p) => {
                'id': p.id,
                'cardId': p.cardId,
                'sourceCardId': p.sourceCardId,
                'billingYear': p.billingYear,
                'billingMonth': p.billingMonth,
                'amount': p.amount,
                'principalPaid': p.principalPaid,
                'interestPaid': p.interestPaid,
                'lateFee': p.lateFee,
                'paidAt': p.paidAt.toUtc().toIso8601String(),
                'transferGroupId': p.transferGroupId,
                'interestTransactionId': p.interestTransactionId,
                'lateFeeTransactionId': p.lateFeeTransactionId,
                'note': p.note,
                'createdAt': p.createdAt.toUtc().toIso8601String(),
              })
          .toList(),
      'budgets': budgets
          .map((b) => {
                'id': b.id,
                'title': b.title,
                'note': b.note,
                'iconKey': b.iconKey,
                'colorHex': b.colorHex,
                'periodKind': b.periodKind,
                'inputAmount': b.inputAmount,
                'customDays': b.customDays,
                'year': b.year,
                'month': b.month,
                'startDate': b.startDate?.toUtc().toIso8601String(),
                'endDate': b.endDate?.toUtc().toIso8601String(),
                'limitAmount': b.limitAmount,
                'isActive': b.isActive,
                'alertEnabled': b.alertEnabled,
                'alertThresholdPercent': b.alertThresholdPercent,
                'createdAt': b.createdAt.toUtc().toIso8601String(),
                'updatedAt': b.updatedAt.toUtc().toIso8601String(),
              })
          .toList(),
      'budgetCategories': budgetCategories
          .map((bc) => {
                'budgetId': bc.budgetId,
                'categoryId': bc.categoryId,
              })
          .toList(),
      'savingsGoals': goals
          .map((g) => {
                'id': g.id,
                'name': g.name,
                'targetAmount': g.targetAmount,
                'currentAmount': g.currentAmount,
                'iconKey': g.iconKey,
                'colorHex': g.colorHex,
                'defaultCardId': g.defaultCardId,
                'targetDate': g.targetDate?.toUtc().toIso8601String(),
                'isCompleted': g.isCompleted,
                'createdAt': g.createdAt.toUtc().toIso8601String(),
                'updatedAt': g.updatedAt.toUtc().toIso8601String(),
              })
          .toList(),
      'savingsEntries': savingsEntries
          .map((e) => {
                'id': e.id,
                'goalId': e.goalId,
                'amount': e.amount,
                'type': e.type.name,
                'cardId': e.cardId,
                'transactionId': e.transactionId,
                'occurredAt': e.occurredAt.toUtc().toIso8601String(),
                'note': e.note,
                'createdAt': e.createdAt.toUtc().toIso8601String(),
              })
          .toList(),
      'recurringTransactions': recurring
          .map((r) => {
                'id': r.id,
                'title': r.title,
                'amount': r.amount,
                'type': r.type.name,
                'categoryId': r.categoryId,
                'cardId': r.cardId,
                'frequency': r.frequency.name,
                'nextDueDate': r.nextDueDate.toUtc().toIso8601String(),
                'lastRunDate': r.lastRunDate?.toUtc().toIso8601String(),
                'isActive': r.isActive,
                'note': r.note,
                'createdAt': r.createdAt.toUtc().toIso8601String(),
              })
          .toList(),
      'transactionTemplates': templates
          .map((t) => {
                'id': t.id,
                'title': t.title,
                'amount': t.amount,
                'type': t.type.name,
                'categoryId': t.categoryId,
                'cardId': t.cardId,
                'iconKey': t.iconKey,
                'note': t.note,
                'createdAt': t.createdAt.toUtc().toIso8601String(),
              })
          .toList(),
      'coolingOffItems': coolingOffItems
          .map((c) => {
                'id': c.id,
                'name': c.name,
                'price': c.price,
                'note': c.note,
                'durationHours': c.durationHours,
                'status': c.status,
                'startedAt': c.startedAt.toUtc().toIso8601String(),
                'endsAt': c.endsAt.toUtc().toIso8601String(),
                'resolvedAt': c.resolvedAt?.toUtc().toIso8601String(),
              })
          .toList(),
      'trackedItems': trackedItems
          .map((t) => {
                'id': t.id,
                'transactionId': t.transactionId,
                'name': t.name,
                'itemKind': t.itemKind,
                'purchaseDate': t.purchaseDate.toUtc().toIso8601String(),
                'expiryDate': t.expiryDate.toUtc().toIso8601String(),
                'imagePath': t.imagePath,
                'note': t.note,
                'isArchived': t.isArchived,
                'createdAt': t.createdAt.toUtc().toIso8601String(),
              })
          .toList(),
      'specialDates': specialDates
          .map((s) => {
                'id': s.id,
                'title': s.title,
                'kind': s.kind,
                'month': s.month,
                'day': s.day,
                'message': s.message,
                'isActive': s.isActive,
                'createdAt': s.createdAt.toUtc().toIso8601String(),
              })
          .toList(),
      'timeCapsules': timeCapsules
          .map((t) => {
                'id': t.id,
                'title': t.title,
                'message': t.message,
                'targetAmount': t.targetAmount,
                'unlockAt': t.unlockAt.toUtc().toIso8601String(),
                'openedAt': t.openedAt?.toUtc().toIso8601String(),
                'createdAt': t.createdAt.toUtc().toIso8601String(),
              })
          .toList(),
      'subscriptions': subscriptions
          .map((s) => {
                'id': s.id,
                'name': s.name,
                'amount': s.amount,
                'billingCycle': s.billingCycle,
                'isFreeTrial': s.isFreeTrial,
                'trialEndsAt': s.trialEndsAt?.toUtc().toIso8601String(),
                'nextBillingDate': s.nextBillingDate.toUtc().toIso8601String(),
                'isActive': s.isActive,
                'note': s.note,
                'createdAt': s.createdAt.toUtc().toIso8601String(),
              })
          .toList(),
      'priceBookEntries': priceBookEntries
          .map((p) => {
                'id': p.id,
                'itemName': p.itemName,
                'storeName': p.storeName,
                'price': p.price,
                'unitLabel': p.unitLabel,
                'recordedAt': p.recordedAt.toUtc().toIso8601String(),
                'note': p.note,
              })
          .toList(),
      'shoppingItems': shoppingItems
          .map((s) => {
                'id': s.id,
                'listName': s.listName,
                'name': s.name,
                'estimatedPrice': s.estimatedPrice,
                'quantity': s.quantity,
                'isChecked': s.isChecked,
                'createdAt': s.createdAt.toUtc().toIso8601String(),
              })
          .toList(),
      'arisanGroups': arisanGroups
          .map((a) => {
                'id': a.id,
                'name': a.name,
                'contributionAmount': a.contributionAmount,
                'memberCount': a.memberCount,
                'paidCycles': a.paidCycles,
                'totalCycles': a.totalCycles,
                'dueDay': a.dueDay,
                'hasReceivedTurn': a.hasReceivedTurn,
                'receivedAt': a.receivedAt?.toUtc().toIso8601String(),
                'notes': a.notes,
                'createdAt': a.createdAt.toUtc().toIso8601String(),
              })
          .toList(),
      'favoriteAccounts': favoriteAccounts
          .map((f) => {
                'id': f.id,
                'label': f.label,
                'category': f.category,
                'providerName': f.providerName,
                'accountNumber': f.accountNumber,
                'accountHolder': f.accountHolder,
                'notes': f.notes,
                'createdAt': f.createdAt.toUtc().toIso8601String(),
              })
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<BackupResult> exportJsonToFile() async {
    try {
      final jsonStr = await buildJsonBackup();
      final bytes = Uint8List.fromList(utf8.encode(jsonStr));
      final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
      final uri = await FilePicker.saveFile(
        dialogTitle: 'Simpan Backup JSON Mihuu',
        fileName: 'mihuu_backup_$stamp.json',
        bytes: bytes,
        mimeType: 'application/json',
      );
      if (uri == null) {
        return const BackupResult(success: false, message: 'Ekspor dibatalkan.');
      }
      return const BackupResult(
        success: true,
        message: 'Backup JSON berhasil disimpan!',
      );
    } on Exception catch (_) {
      return const BackupResult(
        success: false,
        message: 'Gagal menyimpan file backup JSON.',
      );
    }
  }

  Future<String> buildMonthlyCsv({required int year, required int month}) async {
    final start = DateTime(year, month);
    final end = DateTime(year, month + 1);
    final rows = await (_db.select(_db.transactions).join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.transactions.categoryId),
      ),
      innerJoin(
        _db.cards,
        _db.cards.id.equalsExp(_db.transactions.cardId),
      ),
    ])
          ..where(
            _db.transactions.deletedAt.isNull() &
                _db.transactions.occurredAt.isBiggerOrEqualValue(start) &
                _db.transactions.occurredAt.isSmallerThanValue(end),
          )
          ..orderBy([OrderingTerm.asc(_db.transactions.occurredAt)]))
        .get();

    final dateFmt = DateFormat('yyyy-MM-dd');
    final buffer = StringBuffer('\uFEFF');
    buffer.writeln('Tanggal,Judul,Tipe,Nominal,Kategori,Kartu,Mood,Tag,Catatan');
    for (final row in rows) {
      final tx = row.readTable(_db.transactions);
      final cat = row.readTable(_db.categories);
      final card = row.readTable(_db.cards);
      buffer.writeln([
        dateFmt.format(tx.occurredAt.toLocal()),
        _csvEscape(tx.title),
        tx.type == TransactionType.income ? 'Pemasukan' : 'Pengeluaran',
        tx.amount.toString(),
        _csvEscape(cat.name),
        _csvEscape(card.name),
        _csvEscape(tx.mood ?? ''),
        _csvEscape(tx.tag ?? ''),
        _csvEscape(tx.note ?? ''),
      ].join(','));
    }
    return buffer.toString();
  }

  Future<BackupResult> exportMonthlyCsvToFile({
    required int year,
    required int month,
  }) async {
    try {
      final csv = await buildMonthlyCsv(year: year, month: month);
      final bytes = Uint8List.fromList(utf8.encode(csv));
      final mm = month.toString().padLeft(2, '0');
      final uri = await FilePicker.saveFile(
        dialogTitle: 'Simpan Laporan CSV Mihuu',
        fileName: 'mihuu_laporan_${year}_$mm.csv',
        bytes: bytes,
        mimeType: 'text/csv',
      );
      if (uri == null) {
        return const BackupResult(success: false, message: 'Ekspor dibatalkan.');
      }
      return const BackupResult(
        success: true,
        message: 'Laporan CSV berhasil disimpan!',
      );
    } on Exception catch (_) {
      return const BackupResult(
        success: false,
        message: 'Gagal menyimpan file CSV.',
      );
    }
  }

  Future<BackupResult> restoreFromPickedFile() async {
    try {
      final files = await FilePicker.pickFiles(
        dialogTitle: 'Pilih File Backup JSON Mihuu',
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (files.isEmpty) {
        return const BackupResult(success: false, message: 'Restore dibatalkan.');
      }
      final bytes = await files.first.readAsBytes();
      final jsonStr = utf8.decode(bytes);
      return await restoreFromJsonString(jsonStr);
    } on Exception catch (_) {
      return const BackupResult(
        success: false,
        message: 'File backup tidak valid atau gagal dibaca.',
      );
    }
  }

  Future<BackupResult> restoreFromJsonString(String jsonStr) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonStr);
    } on FormatException catch (_) {
      return const BackupResult(
        success: false,
        message: 'Format JSON backup rusak atau tidak valid.',
      );
    }
    if (decoded is! Map<String, dynamic> || decoded['app'] != 'mihuu') {
      return const BackupResult(
        success: false,
        message: 'Format file bukan backup Mihuu yang valid.',
      );
    }

    final Map<String, dynamic> data = decoded;
    final backupSchemaVersion = data['schemaVersion'];
    if (backupSchemaVersion is int && backupSchemaVersion > _db.schemaVersion) {
      return const BackupResult(
        success: false,
        message:
            'File backup dibuat dari versi aplikasi yang lebih baru. Perbarui Mihuu terlebih dahulu.',
      );
    }

    var skippedLegacyBudgets = false;

    await _db.customStatement('PRAGMA foreign_keys = OFF');
    try {
      await _db.transaction(() async {
      await _db.delete(_db.paylaterPayments).go();
      await _db.delete(_db.paylaterEntries).go();
      await _db.delete(_db.debtPayments).go();
      await _db.delete(_db.debts).go();
      await _db.delete(_db.savingsEntries).go();
      await _db.delete(_db.trackedItems).go();
      await _db.delete(_db.transactionSplits).go();
      await _db.delete(_db.transactionTemplates).go();
      await _db.delete(_db.recurringTransactions).go();
      await _db.delete(_db.savingsGoals).go();
      await _db.delete(_db.budgetCategories).go();
      await _db.delete(_db.budgets).go();
      await _db.delete(_db.transactions).go();
      await _db.delete(_db.cards).go();
      await _db.delete(_db.categories).go();
      await _db.delete(_db.coolingOffItems).go();
      await _db.delete(_db.specialDates).go();
      await _db.delete(_db.timeCapsules).go();
      await _db.delete(_db.subscriptions).go();
      await _db.delete(_db.priceBookEntries).go();
      await _db.delete(_db.shoppingItems).go();
      await _db.delete(_db.arisanGroups).go();
      await _db.delete(_db.favoriteAccounts).go();

      final categories = (data['categories'] as List<dynamic>? ?? []);
      for (final item in categories.cast<Map<String, dynamic>>()) {
        await _db.into(_db.categories).insert(
              CategoriesCompanion.insert(
                id: Value(item['id'] as int),
                name: item['name'] as String,
                description: Value(item['description'] as String?),
                type: TransactionType.values.byName(item['type'] as String),
                iconKey: item['iconKey'] as String,
                colorHex: item['colorHex'] as int,
                isDefault: Value(item['isDefault'] as bool? ?? false),
              ),
            );
      }

      final cards = (data['cards'] as List<dynamic>? ?? []);
      for (final item in cards.cast<Map<String, dynamic>>()) {
        await _db.into(_db.cards).insert(
              CardsCompanion.insert(
                id: Value(item['id'] as int),
                name: item['name'] as String,
                kind: CardKind.values.byName(item['kind'] as String),
                initialBalance: Value(item['initialBalance'] as int? ?? 0),
                creditLimit: Value(item['creditLimit'] as int? ?? 0),
                billingDay: Value(item['billingDay'] as int?),
                dueDay: Value(item['dueDay'] as int?),
                colorHex: item['colorHex'] as int,
                iconKey: item['iconKey'] as String,
                isDefault: Value(item['isDefault'] as bool? ?? false),
                isHidden: Value(item['isHidden'] as bool? ?? false),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
                updatedAt: Value(DateTime.parse(item['updatedAt'] as String)),
              ),
            );
      }

      final txs = (data['transactions'] as List<dynamic>? ?? []);
      for (final item in txs.cast<Map<String, dynamic>>()) {
        final rawNature = item['nature'] as String?;
        final resolvedNature = rawNature != null
            ? TransactionNature.values.byName(rawNature)
            : (item['transferGroupId'] != null
                ? TransactionNature.walletTransfer
                : TransactionNature.regular);
        await _db.into(_db.transactions).insert(
              TransactionsCompanion.insert(
                id: Value(item['id'] as int),
                title: item['title'] as String,
                amount: item['amount'] as int,
                type: TransactionType.values.byName(item['type'] as String),
                nature: Value(resolvedNature),
                categoryId: item['categoryId'] as int,
                cardId: item['cardId'] as int,
                occurredAt: DateTime.parse(item['occurredAt'] as String),
                note: Value(item['note'] as String?),
                tag: Value(item['tag'] as String?),
                transferGroupId: Value(item['transferGroupId'] as String?),
                parentTransferGroupId:
                    Value(item['parentTransferGroupId'] as String?),
                imagePath: Value(item['imagePath'] as String?),
                mood: Value(item['mood'] as String?),
                isWorthIt: Value(item['isWorthIt'] as bool? ?? false),
                isPinned: Value(item['isPinned'] as bool? ?? false),
                postPurchaseRating:
                    Value(item['postPurchaseRating'] as String?),
                deletedAt: Value(
                  item['deletedAt'] != null
                      ? DateTime.parse(item['deletedAt'] as String)
                      : null,
                ),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final budgets = (data['budgets'] as List<dynamic>? ?? []);
      final rawBudgetCategories = data['budgetCategories'];
      final isLegacyBudgetFormat = budgets.isNotEmpty &&
          ((budgets.first is Map<String, dynamic> &&
                  !(budgets.first as Map<String, dynamic>)
                      .containsKey('title')) ||
              rawBudgetCategories is! List);

      if (isLegacyBudgetFormat) {
        skippedLegacyBudgets = true;
      } else {
        final now = DateTime.now();
        for (final item in budgets.cast<Map<String, dynamic>>()) {
          final periodKind = item['periodKind'] as String? ?? 'monthly';
          final inputAmount = item['inputAmount'] as int;
          final rawYear = item['year'] as int?;
          final rawMonth = item['month'] as int?;
          final isV14Row = !item.containsKey('isActive') &&
              periodKind != 'range' &&
              rawYear != null &&
              rawMonth != null;

          final DateTime? startDate;
          final DateTime? endDate;
          final int? year;
          final int? month;
          final int limitAmount;
          if (isV14Row) {
            startDate = DateTime(rawYear, rawMonth, 1).toUtc();
            final isPastMonth = rawYear < now.year ||
                (rawYear == now.year && rawMonth < now.month);
            endDate = isPastMonth
                ? DateTime(rawYear, rawMonth + 1, 1).toUtc()
                : null;
            year = null;
            month = null;
            limitAmount = inputAmount;
          } else {
            startDate = item['startDate'] != null
                ? DateTime.parse(item['startDate'] as String)
                : null;
            endDate = item['endDate'] != null
                ? DateTime.parse(item['endDate'] as String)
                : null;
            year = rawYear;
            month = rawMonth;
            limitAmount = item['limitAmount'] as int;
          }

          await _db.into(_db.budgets).insert(
                BudgetsCompanion.insert(
                  id: Value(item['id'] as int),
                  title: item['title'] as String,
                  note: Value(item['note'] as String?),
                  iconKey: Value(item['iconKey'] as String? ?? 'wallet'),
                  colorHex: Value(item['colorHex'] as int?),
                  periodKind: Value(periodKind),
                  inputAmount: inputAmount,
                  customDays: Value(item['customDays'] as int?),
                  year: Value(year),
                  month: Value(month),
                  startDate: Value(startDate),
                  endDate: Value(endDate),
                  limitAmount: limitAmount,
                  isActive: Value(item['isActive'] as bool? ?? true),
                  alertEnabled: Value(item['alertEnabled'] as bool? ?? true),
                  alertThresholdPercent:
                      Value(item['alertThresholdPercent'] as int? ?? 80),
                  createdAt: Value(
                    item['createdAt'] != null
                        ? DateTime.parse(item['createdAt'] as String)
                        : DateTime.now().toUtc(),
                  ),
                  updatedAt: Value(
                    item['updatedAt'] != null
                        ? DateTime.parse(item['updatedAt'] as String)
                        : DateTime.now().toUtc(),
                  ),
                ),
              );
        }

        if (rawBudgetCategories is List) {
          for (final item
              in rawBudgetCategories.cast<Map<String, dynamic>>()) {
            await _db.into(_db.budgetCategories).insert(
                  BudgetCategoriesCompanion.insert(
                    budgetId: item['budgetId'] as int,
                    categoryId: item['categoryId'] as int,
                  ),
                );
          }
        }
      }

      final goals = (data['savingsGoals'] as List<dynamic>? ?? []);
      for (final item in goals.cast<Map<String, dynamic>>()) {
        await _db.into(_db.savingsGoals).insert(
              SavingsGoalsCompanion.insert(
                id: Value(item['id'] as int),
                name: item['name'] as String,
                targetAmount: item['targetAmount'] as int,
                currentAmount: Value(item['currentAmount'] as int? ?? 0),
                iconKey: item['iconKey'] as String,
                colorHex: item['colorHex'] as int,
                defaultCardId: Value(item['defaultCardId'] as int?),
                targetDate: Value(
                  item['targetDate'] != null
                      ? DateTime.parse(item['targetDate'] as String)
                      : null,
                ),
                isCompleted: Value(item['isCompleted'] as bool? ?? false),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
                updatedAt: Value(DateTime.parse(item['updatedAt'] as String)),
              ),
            );
      }

      final savingsEntries = (data['savingsEntries'] as List<dynamic>? ?? []);
      for (final item in savingsEntries.cast<Map<String, dynamic>>()) {
        await _db.into(_db.savingsEntries).insert(
              SavingsEntriesCompanion.insert(
                id: Value(item['id'] as int),
                goalId: item['goalId'] as int,
                amount: item['amount'] as int,
                type: SavingsEntryType.values.byName(item['type'] as String),
                cardId: Value(item['cardId'] as int?),
                transactionId: Value(item['transactionId'] as int?),
                occurredAt: DateTime.parse(item['occurredAt'] as String),
                note: Value(item['note'] as String?),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final recurring =
          (data['recurringTransactions'] as List<dynamic>? ?? []);
      for (final item in recurring.cast<Map<String, dynamic>>()) {
        await _db.into(_db.recurringTransactions).insert(
              RecurringTransactionsCompanion.insert(
                id: Value(item['id'] as int),
                title: item['title'] as String,
                amount: item['amount'] as int,
                type: TransactionType.values.byName(item['type'] as String),
                categoryId: item['categoryId'] as int,
                cardId: item['cardId'] as int,
                frequency:
                    RecurringFrequency.values.byName(item['frequency'] as String),
                nextDueDate: DateTime.parse(item['nextDueDate'] as String),
                lastRunDate: Value(
                  item['lastRunDate'] != null
                      ? DateTime.parse(item['lastRunDate'] as String)
                      : null,
                ),
                isActive: Value(item['isActive'] as bool? ?? true),
                note: Value(item['note'] as String?),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final templates =
          (data['transactionTemplates'] as List<dynamic>? ?? []);
      for (final item in templates.cast<Map<String, dynamic>>()) {
        await _db.into(_db.transactionTemplates).insert(
              TransactionTemplatesCompanion.insert(
                id: Value(item['id'] as int),
                title: item['title'] as String,
                amount: item['amount'] as int,
                type: TransactionType.values.byName(item['type'] as String),
                categoryId: item['categoryId'] as int,
                cardId: item['cardId'] as int,
                iconKey: item['iconKey'] as String,
                note: Value(item['note'] as String?),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final splits = (data['transactionSplits'] as List<dynamic>? ?? []);
      for (final item in splits.cast<Map<String, dynamic>>()) {
        await _db.into(_db.transactionSplits).insert(
              TransactionSplitsCompanion.insert(
                id: Value(item['id'] as int),
                transactionId: item['transactionId'] as int,
                categoryId: item['categoryId'] as int,
                amount: item['amount'] as int,
                note: Value(item['note'] as String?),
              ),
            );
      }

      final debts = (data['debts'] as List<dynamic>? ?? []);
      for (final item in debts.cast<Map<String, dynamic>>()) {
        await _db.into(_db.debts).insert(
              DebtsCompanion.insert(
                id: Value(item['id'] as int),
                name: item['name'] as String,
                counterparty: item['counterparty'] as String,
                type: item['type'] as String,
                principalAmount: item['principalAmount'] as int,
                minimumPayment: Value(item['minimumPayment'] as int? ?? 0),
                interestRateBps: Value(item['interestRateBps'] as int? ?? 0),
                tenureMonths: Value(item['tenureMonths'] as int?),
                upfrontFee: Value(item['upfrontFee'] as int? ?? 0),
                upfrontFeeMode:
                    Value(item['upfrontFeeMode'] as String? ?? 'deduct'),
                installmentFee: Value(item['installmentFee'] as int? ?? 0),
                lateFee: Value(item['lateFee'] as int? ?? 0),
                referenceId: Value(item['referenceId'] as String?),
                startDate: Value(
                  item['startDate'] != null
                      ? DateTime.parse(item['startDate'] as String)
                      : null,
                ),
                interestMode:
                    Value(item['interestMode'] as String? ?? 'none'),
                paymentFrequency:
                    Value(item['paymentFrequency'] as String? ?? 'once'),
                reminderEnabled:
                    Value(item['reminderEnabled'] as bool? ?? false),
                reminderDaysBefore: Value(item['reminderDaysBefore'] as int?),
                cardId: Value(item['cardId'] as int?),
                transactionId: Value(item['transactionId'] as int?),
                dueDate: Value(
                  item['dueDate'] != null
                      ? DateTime.parse(item['dueDate'] as String)
                      : null,
                ),
                note: Value(item['note'] as String?),
                isSettled: Value(item['isSettled'] as bool? ?? false),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
                updatedAt: Value(DateTime.parse(item['updatedAt'] as String)),
              ),
            );
      }

      final debtPayments = (data['debtPayments'] as List<dynamic>? ?? []);
      for (final item in debtPayments.cast<Map<String, dynamic>>()) {
        await _db.into(_db.debtPayments).insert(
              DebtPaymentsCompanion.insert(
                id: Value(item['id'] as int),
                debtId: item['debtId'] as int,
                amount: item['amount'] as int,
                lateFee: Value(item['lateFee'] as int? ?? 0),
                installmentIndex: Value(item['installmentIndex'] as int?),
                paidAt: DateTime.parse(item['paidAt'] as String),
                cardId: Value(item['cardId'] as int?),
                transactionId: Value(item['transactionId'] as int?),
                note: Value(item['note'] as String?),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final paylaterEntries =
          (data['paylaterEntries'] as List<dynamic>? ?? []);
      for (final item in paylaterEntries.cast<Map<String, dynamic>>()) {
        await _db.into(_db.paylaterEntries).insert(
              PaylaterEntriesCompanion.insert(
                id: Value(item['id'] as int),
                cardId: item['cardId'] as int,
                transactionId: Value(item['transactionId'] as int?),
                entryType: item['entryType'] as String,
                amount: item['amount'] as int,
                principalAmount: Value(item['principalAmount'] as int? ?? 0),
                interestFeeAmount:
                    Value(item['interestFeeAmount'] as int? ?? 0),
                billingYear: item['billingYear'] as int,
                billingMonth: item['billingMonth'] as int,
                installmentIndex: Value(item['installmentIndex'] as int?),
                installmentTotal: Value(item['installmentTotal'] as int?),
                title: item['title'] as String,
                note: Value(item['note'] as String?),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
                updatedAt: Value(DateTime.parse(item['updatedAt'] as String)),
              ),
            );
      }

      final paylaterPayments =
          (data['paylaterPayments'] as List<dynamic>? ?? []);
      for (final item in paylaterPayments.cast<Map<String, dynamic>>()) {
        await _db.into(_db.paylaterPayments).insert(
              PaylaterPaymentsCompanion.insert(
                id: Value(item['id'] as int),
                cardId: item['cardId'] as int,
                sourceCardId: Value(item['sourceCardId'] as int?),
                billingYear: item['billingYear'] as int,
                billingMonth: item['billingMonth'] as int,
                amount: item['amount'] as int,
                principalPaid: Value(item['principalPaid'] as int? ?? 0),
                interestPaid: Value(item['interestPaid'] as int? ?? 0),
                lateFee: Value(item['lateFee'] as int? ?? 0),
                paidAt: DateTime.parse(item['paidAt'] as String),
                transferGroupId: Value(item['transferGroupId'] as String?),
                interestTransactionId:
                    Value(item['interestTransactionId'] as int?),
                lateFeeTransactionId:
                    Value(item['lateFeeTransactionId'] as int?),
                note: Value(item['note'] as String?),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final coolingOffItems =
          (data['coolingOffItems'] as List<dynamic>? ?? []);
      for (final item in coolingOffItems.cast<Map<String, dynamic>>()) {
        await _db.into(_db.coolingOffItems).insert(
              CoolingOffItemsCompanion.insert(
                id: Value(item['id'] as int),
                name: item['name'] as String,
                price: item['price'] as int,
                note: Value(item['note'] as String?),
                durationHours: item['durationHours'] as int,
                status: Value(item['status'] as String? ?? 'waiting'),
                startedAt: DateTime.parse(item['startedAt'] as String),
                endsAt: DateTime.parse(item['endsAt'] as String),
                resolvedAt: Value(
                  item['resolvedAt'] != null
                      ? DateTime.parse(item['resolvedAt'] as String)
                      : null,
                ),
              ),
            );
      }

      final trackedItems = (data['trackedItems'] as List<dynamic>? ?? []);
      for (final item in trackedItems.cast<Map<String, dynamic>>()) {
        await _db.into(_db.trackedItems).insert(
              TrackedItemsCompanion.insert(
                id: Value(item['id'] as int),
                transactionId: Value(item['transactionId'] as int?),
                name: item['name'] as String,
                itemKind: Value(item['itemKind'] as String? ?? 'warranty'),
                purchaseDate: DateTime.parse(item['purchaseDate'] as String),
                expiryDate: DateTime.parse(item['expiryDate'] as String),
                imagePath: Value(item['imagePath'] as String?),
                note: Value(item['note'] as String?),
                isArchived: Value(item['isArchived'] as bool? ?? false),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final specialDates = (data['specialDates'] as List<dynamic>? ?? []);
      for (final item in specialDates.cast<Map<String, dynamic>>()) {
        await _db.into(_db.specialDates).insert(
              SpecialDatesCompanion.insert(
                id: Value(item['id'] as int),
                title: item['title'] as String,
                kind: Value(item['kind'] as String? ?? 'other'),
                month: item['month'] as int,
                day: item['day'] as int,
                message: item['message'] as String,
                isActive: Value(item['isActive'] as bool? ?? true),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final timeCapsules = (data['timeCapsules'] as List<dynamic>? ?? []);
      for (final item in timeCapsules.cast<Map<String, dynamic>>()) {
        await _db.into(_db.timeCapsules).insert(
              TimeCapsulesCompanion.insert(
                id: Value(item['id'] as int),
                title: item['title'] as String,
                message: item['message'] as String,
                targetAmount: Value(item['targetAmount'] as int?),
                unlockAt: DateTime.parse(item['unlockAt'] as String),
                openedAt: Value(
                  item['openedAt'] != null
                      ? DateTime.parse(item['openedAt'] as String)
                      : null,
                ),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final subscriptions = (data['subscriptions'] as List<dynamic>? ?? []);
      for (final item in subscriptions.cast<Map<String, dynamic>>()) {
        await _db.into(_db.subscriptions).insert(
              SubscriptionsCompanion.insert(
                id: Value(item['id'] as int),
                name: item['name'] as String,
                amount: item['amount'] as int,
                billingCycle: Value(item['billingCycle'] as String? ?? 'monthly'),
                isFreeTrial: Value(item['isFreeTrial'] as bool? ?? false),
                trialEndsAt: Value(
                  item['trialEndsAt'] != null
                      ? DateTime.parse(item['trialEndsAt'] as String)
                      : null,
                ),
                nextBillingDate:
                    DateTime.parse(item['nextBillingDate'] as String),
                isActive: Value(item['isActive'] as bool? ?? true),
                note: Value(item['note'] as String?),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final priceBookEntries =
          (data['priceBookEntries'] as List<dynamic>? ?? []);
      for (final item in priceBookEntries.cast<Map<String, dynamic>>()) {
        await _db.into(_db.priceBookEntries).insert(
              PriceBookEntriesCompanion.insert(
                id: Value(item['id'] as int),
                itemName: item['itemName'] as String,
                storeName: item['storeName'] as String,
                price: item['price'] as int,
                unitLabel: Value(item['unitLabel'] as String?),
                recordedAt: DateTime.parse(item['recordedAt'] as String),
                note: Value(item['note'] as String?),
              ),
            );
      }

      final shoppingItems = (data['shoppingItems'] as List<dynamic>? ?? []);
      for (final item in shoppingItems.cast<Map<String, dynamic>>()) {
        await _db.into(_db.shoppingItems).insert(
              ShoppingItemsCompanion.insert(
                id: Value(item['id'] as int),
                listName: Value(item['listName'] as String? ?? 'Belanja'),
                name: item['name'] as String,
                estimatedPrice: Value(item['estimatedPrice'] as int? ?? 0),
                quantity: Value(item['quantity'] as int? ?? 1),
                isChecked: Value(item['isChecked'] as bool? ?? false),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final arisanGroups = (data['arisanGroups'] as List<dynamic>? ?? []);
      for (final item in arisanGroups.cast<Map<String, dynamic>>()) {
        await _db.into(_db.arisanGroups).insert(
              ArisanGroupsCompanion.insert(
                id: Value(item['id'] as int),
                name: item['name'] as String,
                contributionAmount: item['contributionAmount'] as int,
                memberCount: Value(item['memberCount'] as int? ?? 1),
                paidCycles: Value(item['paidCycles'] as int? ?? 0),
                totalCycles: Value(item['totalCycles'] as int? ?? 12),
                dueDay: Value(item['dueDay'] as int? ?? 1),
                hasReceivedTurn: Value(item['hasReceivedTurn'] as bool? ?? false),
                receivedAt: Value(
                  item['receivedAt'] != null
                      ? DateTime.parse(item['receivedAt'] as String)
                      : null,
                ),
                notes: Value(item['notes'] as String?),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final favoriteAccounts =
          (data['favoriteAccounts'] as List<dynamic>? ?? []);
      for (final item in favoriteAccounts.cast<Map<String, dynamic>>()) {
        await _db.into(_db.favoriteAccounts).insert(
              FavoriteAccountsCompanion.insert(
                id: Value(item['id'] as int),
                label: item['label'] as String,
                category: Value(item['category'] as String? ?? 'bank'),
                providerName: item['providerName'] as String,
                accountNumber: item['accountNumber'] as String,
                accountHolder: Value(item['accountHolder'] as String?),
                notes: Value(item['notes'] as String?),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final fkViolations =
          await _db.customSelect('PRAGMA foreign_key_check').get();
      if (fkViolations.isNotEmpty) {
        throw const FormatException('foreign_key_violation');
      }

      });
    } on FormatException catch (_) {
      return const BackupResult(
        success: false,
        message: 'Isi backup mengandung format tanggal, angka, atau relasi data tidak valid.',
      );
    } on ArgumentError catch (_) {
      return const BackupResult(
        success: false,
        message: 'Isi backup mengandung nilai tipe data yang tidak dikenali.',
      );
    } on TypeError catch (_) {
      return const BackupResult(
        success: false,
        message: 'Struktur data backup tidak sesuai dengan versi aplikasi.',
      );
    } on Exception catch (_) {
      return const BackupResult(
        success: false,
        message: 'Gagal memulihkan data dari backup.',
      );
    } finally {
      await _db.customStatement('PRAGMA foreign_keys = ON');
    }

    if (skippedLegacyBudgets) {
      return const BackupResult(
        success: true,
        message:
            'Data berhasil dipulihkan! Data budget dari format backup lama dilewati.',
      );
    }

    return const BackupResult(
      success: true,
      message: 'Data berhasil dipulihkan dari backup!',
    );
  }

  static const int maxAutoBackupVersions = 3;
  static const String autoBackupPrefix = 'mihuu_auto_backup_';

  Future<Directory> resolveAutoBackupDirectory({String? customDirectory}) async {
    if (customDirectory != null && customDirectory.trim().isNotEmpty) {
      final dir = Directory(customDirectory.trim());
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir;
    }
    final appDir = await getApplicationDocumentsDirectory();
    final backupDir = Directory('${appDir.path}/mihuu_backups');
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    return backupDir;
  }

  Future<BackupResult> performLocalAutoBackup({
    String? customDirectory,
    int maxVersions = maxAutoBackupVersions,
  }) async {
    try {
      final dir = await resolveAutoBackupDirectory(
        customDirectory: customDirectory,
      );
      final jsonStr = await buildJsonBackup();
      final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final file = File('${dir.path}/$autoBackupPrefix$stamp.json');
      await file.writeAsString(jsonStr, flush: true);

      await rotateAutoBackups(dir, maxVersions: maxVersions);
      return BackupResult(
        success: true,
        message: 'Auto-backup tersimpan (${file.uri.pathSegments.last}).',
      );
    } on Exception catch (_) {
      return const BackupResult(
        success: false,
        message: 'Gagal menyimpan auto-backup ke folder yang dipilih.',
      );
    }
  }

  /// Keeps only the [maxVersions] newest auto-backup JSON files in [dir].
  Future<int> rotateAutoBackups(
    Directory dir, {
    int maxVersions = maxAutoBackupVersions,
  }) async {
    if (!await dir.exists()) return 0;
    final backups = dir
        .listSync()
        .whereType<File>()
        .where((f) {
          final name = f.uri.pathSegments.last;
          return name.startsWith(autoBackupPrefix) && name.endsWith('.json');
        })
        .toList();

    backups.sort((a, b) => b.path.compareTo(a.path));
    var deleted = 0;
    if (backups.length > maxVersions) {
      for (final old in backups.skip(maxVersions)) {
        try {
          await old.delete();
          deleted += 1;
        } on Exception catch (_) {
          // Skip files that cannot be deleted.
        }
      }
    }
    return deleted;
  }

  Future<List<LocalBackupFileInfo>> listLocalAutoBackups({
    String? customDirectory,
  }) async {
    try {
      final dir = await resolveAutoBackupDirectory(
        customDirectory: customDirectory,
      );
      if (!await dir.exists()) return const [];
      final files = dir
          .listSync()
          .whereType<File>()
          .where((f) {
            final name = f.uri.pathSegments.last;
            return name.startsWith(autoBackupPrefix) && name.endsWith('.json');
          })
          .toList();
      files.sort((a, b) => b.path.compareTo(a.path));
      final results = <LocalBackupFileInfo>[];
      for (final file in files) {
        final stat = await file.stat();
        results.add(
          LocalBackupFileInfo(
            path: file.path,
            fileName: file.uri.pathSegments.last,
            modifiedAt: stat.modified,
            sizeBytes: stat.size,
          ),
        );
      }
      return results;
    } on Exception catch (_) {
      return const [];
    }
  }

  Future<BackupResult> restoreFromLocalFile(String path) async {
    try {
      final file = File(path);
      final jsonStr = await file.readAsString();
      return await restoreFromJsonString(jsonStr);
    } on Exception catch (_) {
      return const BackupResult(
        success: false,
        message: 'Gagal membaca file auto-backup lokal.',
      );
    }
  }

  String _csvEscape(String value) {
    final clean = value.replaceAll('"', '""');
    if (clean.contains(',') || clean.contains('"') || clean.contains('\n')) {
      return '"$clean"';
    }
    return clean;
  }
}

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  return BackupRepository(ref.watch(appDatabaseProvider));
});
