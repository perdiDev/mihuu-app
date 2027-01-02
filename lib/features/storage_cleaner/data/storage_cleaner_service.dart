import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';

class StorageUsageStats {
  const StorageUsageStats({
    required this.databaseBytes,
    required this.receiptPhotosBytes,
    required this.receiptPhotoCount,
    required this.oldPhotoCount,
    required this.oldPhotosBytes,
  });

  final int databaseBytes;
  final int receiptPhotosBytes;
  final int receiptPhotoCount;
  final int oldPhotoCount;
  final int oldPhotosBytes;

  int get totalBytes => databaseBytes + receiptPhotosBytes;
}

class StorageCleanerService {
  const StorageCleanerService(this._db);

  final AppDatabase _db;

  static const int oldPhotoAgeDays = 180;

  Future<StorageUsageStats> inspectUsage() async {
    final docDir = await getApplicationDocumentsDirectory();
    var dbBytes = 0;
    final dbFile = File('${docDir.path}/mihuu_db.sqlite');
    if (await dbFile.exists()) {
      dbBytes += await dbFile.length();
    }
    final walFile = File('${docDir.path}/mihuu_db.sqlite-wal');
    if (await walFile.exists()) {
      dbBytes += await walFile.length();
    }

    final cutoff =
        DateTime.now().toUtc().subtract(const Duration(days: oldPhotoAgeDays));
    final rows = await (_db.select(_db.transactions)
          ..where(
            (t) => t.imagePath.isNotNull() & t.imagePath.isNotValue(''),
          ))
        .get();

    var photoBytes = 0;
    var photoCount = 0;
    var oldBytes = 0;
    var oldCount = 0;

    final seenPaths = <String>{};
    for (final row in rows) {
      final path = row.imagePath;
      if (path == null || path.isEmpty || !seenPaths.add(path)) continue;
      final file = File(path);
      if (!await file.exists()) continue;
      final size = await file.length();
      photoBytes += size;
      photoCount += 1;
      if (row.occurredAt.toUtc().isBefore(cutoff)) {
        oldBytes += size;
        oldCount += 1;
      }
    }

    return StorageUsageStats(
      databaseBytes: dbBytes,
      receiptPhotosBytes: photoBytes,
      receiptPhotoCount: photoCount,
      oldPhotoCount: oldCount,
      oldPhotosBytes: oldBytes,
    );
  }

  /// Safely deletes receipt photo files older than 6 months while keeping
  /// every transaction record intact.
  Future<({int deletedFiles, int freedBytes})> deleteOldReceiptPhotos({
    int olderThanDays = oldPhotoAgeDays,
  }) async {
    final cutoff =
        DateTime.now().toUtc().subtract(Duration(days: olderThanDays));
    final rows = await (_db.select(_db.transactions)
          ..where(
            (t) =>
                t.imagePath.isNotNull() &
                t.imagePath.isNotValue('') &
                t.occurredAt.isSmallerThanValue(cutoff),
          ))
        .get();

    final recentRows = await (_db.select(_db.transactions)
          ..where(
            (t) =>
                t.imagePath.isNotNull() &
                t.imagePath.isNotValue('') &
                t.occurredAt.isBiggerOrEqualValue(cutoff),
          ))
        .get();
    final protectedPaths = {
      for (final r in recentRows)
        if (r.imagePath != null && r.imagePath!.isNotEmpty) r.imagePath!,
    };

    var deletedFiles = 0;
    var freedBytes = 0;

    for (final row in rows) {
      final path = row.imagePath;
      if (path == null || path.isEmpty) continue;
      if (!protectedPaths.contains(path)) {
        try {
          final file = File(path);
          if (await file.exists()) {
            freedBytes += await file.length();
            await file.delete();
            deletedFiles += 1;
          }
        } on FileSystemException catch (_) {
          // Skip unreadable/locked files without aborting remaining cleanup.
          continue;
        }
      }
      await (_db.update(_db.transactions)..where((t) => t.id.equals(row.id)))
          .write(const TransactionsCompanion(imagePath: Value(null)));
    }

    return (deletedFiles: deletedFiles, freedBytes: freedBytes);
  }

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(2)} MB';
  }
}

final storageCleanerServiceProvider = Provider<StorageCleanerService>((ref) {
  return StorageCleanerService(ref.watch(appDatabaseProvider));
});
