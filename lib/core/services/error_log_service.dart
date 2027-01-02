import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Persists recent app errors offline so users can share diagnostics from Settings.
class ErrorLogService {
  ErrorLogService({
    Future<Directory> Function()? directoryProvider,
    this.maxEntries = 80,
    this.maxFileBytes = 200 * 1024,
  }) : _directoryProvider =
            directoryProvider ?? getApplicationDocumentsDirectory;

  static final ErrorLogService instance = ErrorLogService();
  static const _shareChannel = MethodChannel('com.perdi.mihuu/share');
  static const _fileName = 'mihuu_error_log.txt';
  static const _entrySeparator = '\n--- MIHUU_ERROR_ENTRY ---\n';

  final Future<Directory> Function() _directoryProvider;
  final int maxEntries;
  final int maxFileBytes;

  Future<void> _writeQueue = Future.value();

  Future<File> _resolveFile() async {
    final dir = await _directoryProvider();
    return File('${dir.path}/$_fileName');
  }

  /// Appends a formatted error entry to the local log file asynchronously.
  Future<void> record(
    Object error,
    StackTrace? stackTrace, {
    String? contextLabel,
  }) {
    final timestamp = DateTime.now().toIso8601String();
    final buffer = StringBuffer()..writeln('[$timestamp]');
    if (contextLabel != null && contextLabel.trim().isNotEmpty) {
      buffer.writeln('Context: ${contextLabel.trim()}');
    }
    buffer.writeln('Error: $error');
    if (stackTrace != null) {
      buffer.writeln(stackTrace.toString().trimRight());
    }
    final entry = buffer.toString().trimRight();

    final queued = _writeQueue.then((_) async {
      try {
        final file = await _resolveFile();
        final existing = await _readEntries(file);
        existing.add(entry);
        while (existing.length > maxEntries) {
          existing.removeAt(0);
        }
        var content = existing.join(_entrySeparator);
        while (content.length > maxFileBytes && existing.length > 1) {
          existing.removeAt(0);
          content = existing.join(_entrySeparator);
        }
        await file.writeAsString(content, flush: true);
      } on Object catch (_) {
        // Never crash the app while trying to persist diagnostics.
      }
    });
    _writeQueue = queued;
    return queued;
  }

  /// Returns all stored error entries, oldest first.
  Future<List<String>> readEntries() async {
    await _writeQueue;
    try {
      final file = await _resolveFile();
      return await _readEntries(file);
    } on Object catch (_) {
      return <String>[];
    }
  }

  Future<List<String>> _readEntries(File file) async {
    if (!await file.exists()) return <String>[];
    final raw = await file.readAsString();
    if (raw.trim().isEmpty) return <String>[];
    return raw
        .split(_entrySeparator)
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  /// Returns the formatted diagnostic log ready for sharing or copying.
  Future<String> formatForShare() async {
    final entries = await readEntries();
    if (entries.isEmpty) return '';

    final header = StringBuffer()
      ..writeln('Mihuu Error Log')
      ..writeln('Diekspor: ${DateTime.now().toIso8601String()}')
      ..writeln('Platform: ${Platform.operatingSystem}')
      ..writeln('Jumlah entri: ${entries.length}')
      ..writeln('========================================');

    return '${header.toString()}\n${entries.join('\n\n----------------------------------------\n\n')}';
  }

  /// Shares the formatted error log via the native share sheet.
  Future<bool> shareLogs() async {
    final text = await formatForShare();
    if (text.isEmpty) return false;
    try {
      final ok = await _shareChannel.invokeMethod<bool>('shareText', {
        'text': text,
        'title': 'Bagikan Log Error Mihuu',
      });
      return ok ?? false;
    } on PlatformException catch (_) {
      return false;
    } on MissingPluginException catch (_) {
      return false;
    }
  }

  /// Deletes all locally stored error logs.
  Future<void> clear() async {
    await _writeQueue;
    try {
      final file = await _resolveFile();
      if (await file.exists()) {
        await file.delete();
      }
    } on Object catch (_) {
      // Ignore deletion errors for missing or locked log files.
    }
  }
}
