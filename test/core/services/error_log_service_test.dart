import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/core/services/error_log_service.dart';

void main() {
  late Directory tempDir;
  late ErrorLogService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('mihuu_error_log_test_');
    service = ErrorLogService(
      directoryProvider: () async => tempDir,
      maxEntries: 3,
      maxFileBytes: 1024 * 10,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('records, caps, formats, and clears error logs', () async {
    expect(await service.readEntries(), isEmpty);
    expect(await service.formatForShare(), isEmpty);

    await service.record(StateError('err_1'), null, contextLabel: 'ctx_1');
    await service.record(StateError('err_2'), null);
    await service.record(StateError('err_3'), null);
    await service.record(StateError('err_4'), null);

    final entries = await service.readEntries();
    expect(entries.length, 3);
    expect(entries.first, contains('err_2'));
    expect(entries.last, contains('err_4'));

    final formatted = await service.formatForShare();
    expect(formatted, contains('Mihuu Error Log'));
    expect(formatted, contains('Jumlah entri: 3'));
    expect(formatted, contains('err_4'));

    await service.clear();
    expect(await service.readEntries(), isEmpty);
  });
}
