import 'dart:async';

import 'package:flutter/services.dart';

/// Bridges Android share-to-app image imports, power-save state, and subtle
/// tilt sensor updates without extra third-party plugins.
class DeviceIntegrationService {
  const DeviceIntegrationService();

  static const _shareChannel = MethodChannel('com.perdi.mihuu/share');
  static const _tiltChannel = EventChannel('com.perdi.mihuu/tilt');
  static Stream<Offset>? _sharedTiltStream;

  /// Returns and clears the cached local image path received from Android's
  /// share sheet (`ACTION_SEND` with `image/*`).
  Future<String?> consumeSharedImagePath() async {
    try {
      final path = await _shareChannel.invokeMethod<String>(
        'consumeSharedImage',
      );
      if (path == null || path.isEmpty) return null;
      return path;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Checks whether Android battery saver is currently enabled.
  Future<bool> isPowerSaveMode() async {
    try {
      return await _shareChannel.invokeMethod<bool>('isPowerSaveMode') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Emits normalized `(nx, ny)` tilt offsets in `[-1.0, 1.0]`.
  ///
  /// Shared as a single broadcast stream so multiple [MihuuBalanceFrame]
  /// instances never race on the underlying Android `EventChannel`.
  Stream<Offset> get tiltStream {
    final existing = _sharedTiltStream;
    if (existing != null) return existing;
    try {
      final stream = _tiltChannel.receiveBroadcastStream().map((event) {
        if (event is List && event.length >= 2) {
          final x = (event[0] as num).toDouble().clamp(-1.0, 1.0);
          final y = (event[1] as num).toDouble().clamp(-1.0, 1.0);
          return Offset(x, y);
        }
        return Offset.zero;
      }).handleError((_) {});
      _sharedTiltStream = stream;
      return stream;
    } on MissingPluginException {
      return const Stream<Offset>.empty();
    }
  }
}
