import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';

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
    final budgets = await _db.select(_db.budgets).get();
    final budgetCategories = await _db.select(_db.budgetCategories).get();
    final goals = await _db.select(_db.savingsGoals).get();
    final recurring = await _db.select(_db.recurringTransactions).get();
    final templates = await _db.select(_db.transactionTemplates).get();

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
                'colorHex': c.colorHex,
                'iconKey': c.iconKey,
                'isDefault': c.isDefault,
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
                'categoryId': t.categoryId,
                'cardId': t.cardId,
                'occurredAt': t.occurredAt.toUtc().toIso8601String(),
                'note': t.note,
                'tag': t.tag,
                'transferGroupId': t.transferGroupId,
                'imagePath': t.imagePath,
                'mood': t.mood,
                'isWorthIt': t.isWorthIt,
                'deletedAt': t.deletedAt?.toUtc().toIso8601String(),
                'createdAt': t.createdAt.toUtc().toIso8601String(),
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
                'targetDate': g.targetDate?.toUtc().toIso8601String(),
                'isCompleted': g.isCompleted,
                'createdAt': g.createdAt.toUtc().toIso8601String(),
                'updatedAt': g.updatedAt.toUtc().toIso8601String(),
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
    final decoded = jsonDecode(jsonStr);
    if (decoded is! Map<String, dynamic> || decoded['app'] != 'mihuu') {
      return const BackupResult(
        success: false,
        message: 'Format file bukan backup Mihuu yang valid.',
      );
    }

    var skippedLegacyBudgets = false;

    await _db.transaction(() async {
      await _db.customStatement('PRAGMA foreign_keys = OFF');
      await _db.delete(_db.transactionTemplates).go();
      await _db.delete(_db.recurringTransactions).go();
      await _db.delete(_db.savingsGoals).go();
      await _db.delete(_db.budgetCategories).go();
      await _db.delete(_db.budgets).go();
      await _db.delete(_db.transactions).go();
      await _db.delete(_db.cards).go();
      await _db.delete(_db.categories).go();

      final categories = (decoded['categories'] as List<dynamic>? ?? []);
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

      final cards = (decoded['cards'] as List<dynamic>? ?? []);
      for (final item in cards.cast<Map<String, dynamic>>()) {
        await _db.into(_db.cards).insert(
              CardsCompanion.insert(
                id: Value(item['id'] as int),
                name: item['name'] as String,
                kind: CardKind.values.byName(item['kind'] as String),
                initialBalance: Value(item['initialBalance'] as int? ?? 0),
                colorHex: item['colorHex'] as int,
                iconKey: item['iconKey'] as String,
                isDefault: Value(item['isDefault'] as bool? ?? false),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
                updatedAt: Value(DateTime.parse(item['updatedAt'] as String)),
              ),
            );
      }

      final txs = (decoded['transactions'] as List<dynamic>? ?? []);
      for (final item in txs.cast<Map<String, dynamic>>()) {
        await _db.into(_db.transactions).insert(
              TransactionsCompanion.insert(
                id: Value(item['id'] as int),
                title: item['title'] as String,
                amount: item['amount'] as int,
                type: TransactionType.values.byName(item['type'] as String),
                categoryId: item['categoryId'] as int,
                cardId: item['cardId'] as int,
                occurredAt: DateTime.parse(item['occurredAt'] as String),
                note: Value(item['note'] as String?),
                tag: Value(item['tag'] as String?),
                transferGroupId: Value(item['transferGroupId'] as String?),
                imagePath: Value(item['imagePath'] as String?),
                mood: Value(item['mood'] as String?),
                isWorthIt: Value(item['isWorthIt'] as bool? ?? false),
                deletedAt: Value(
                  item['deletedAt'] != null
                      ? DateTime.parse(item['deletedAt'] as String)
                      : null,
                ),
                createdAt: Value(DateTime.parse(item['createdAt'] as String)),
              ),
            );
      }

      final budgets = (decoded['budgets'] as List<dynamic>? ?? []);
      final rawBudgetCategories = decoded['budgetCategories'];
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

      final goals = (decoded['savingsGoals'] as List<dynamic>? ?? []);
      for (final item in goals.cast<Map<String, dynamic>>()) {
        await _db.into(_db.savingsGoals).insert(
              SavingsGoalsCompanion.insert(
                id: Value(item['id'] as int),
                name: item['name'] as String,
                targetAmount: item['targetAmount'] as int,
                currentAmount: Value(item['currentAmount'] as int? ?? 0),
                iconKey: item['iconKey'] as String,
                colorHex: item['colorHex'] as int,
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

      final recurring =
          (decoded['recurringTransactions'] as List<dynamic>? ?? []);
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
          (decoded['transactionTemplates'] as List<dynamic>? ?? []);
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

      await _db.customStatement('PRAGMA foreign_keys = ON');
    });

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
