import 'package:flutter/services.dart';

import '../theme/currency_formatter.dart';

/// Bridges Mihuu's monthly balance and privacy toggle to the Android Home Screen Widget.
class HomeWidgetService {
  const HomeWidgetService();

  static const _channel = MethodChannel('com.perdi.mihuu/home_widget');

  Future<void> updateBalanceWidget({
    required int balance,
    required bool hidden,
  }) async {
    try {
      await _channel.invokeMethod<void>('updateWidget', {
        'balanceText': hidden ? 'Rp ••••••' : CurrencyFormatter.format(balance),
        'hidden': hidden,
      });
    } on MissingPluginException {
      // Ignored on platforms without a native home widget (e.g. unit tests/desktop).
    } on PlatformException {
      // Ignored silently so UI never crashes if launcher refuses update.
    }
  }

  Future<String?> consumeLaunchAction() async {
    try {
      return await _channel.invokeMethod<String>('consumeLaunchAction');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
