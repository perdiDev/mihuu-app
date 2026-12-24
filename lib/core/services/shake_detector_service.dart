import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ShakeDetectorService {
  const ShakeDetectorService();

  static const _channel = EventChannel('com.perdi.mihuu/shake');

  Stream<int> get onShake {
    return _channel
        .receiveBroadcastStream()
        .map((event) => event is int ? event : DateTime.now().millisecondsSinceEpoch)
        .handleError((_) {});
  }
}

final shakeDetectorServiceProvider = Provider<ShakeDetectorService>((ref) {
  return const ShakeDetectorService();
});
