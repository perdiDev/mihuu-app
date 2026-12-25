import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/home_widget_config.dart';
import '../../domain/entities/shortcut_widget_config.dart';

class HomeWidgetPlatformDataSource {
  const HomeWidgetPlatformDataSource();

  static const _channel = MethodChannel('com.perdi.mihuu/home_widget');
  static const _prefsKey = 'mihuu_home_widget_config_v1';
  static const _shortcutPrefsKey = 'mihuu_shortcut_widgets_config_v1';

  Future<HomeWidgetConfig> loadConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) return const HomeWidgetConfig();
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return HomeWidgetConfig.fromJson(decoded);
      }
      return const HomeWidgetConfig();
    } catch (_) {
      return const HomeWidgetConfig();
    }
  }

  Future<void> saveConfigLocal(HomeWidgetConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(config.toJson()));
  }

  Future<void> pushConfigToNative(HomeWidgetConfig config) async {
    try {
      await _channel.invokeMethod<void>('updateConfig', config.toJson());
    } on MissingPluginException {
      // Ignored on platforms without Android home widget support.
    } on PlatformException {
      // Ignored safely so UI remains responsive.
    }
  }

  Future<AllShortcutWidgetsConfig> loadShortcutConfigs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_shortcutPrefsKey);
      if (raw == null || raw.isEmpty) {
        return AllShortcutWidgetsConfig.defaults();
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AllShortcutWidgetsConfig.fromJson(decoded);
      }
      return AllShortcutWidgetsConfig.defaults();
    } catch (_) {
      return AllShortcutWidgetsConfig.defaults();
    }
  }

  Future<void> saveShortcutConfigsLocal(
    AllShortcutWidgetsConfig configs,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_shortcutPrefsKey, jsonEncode(configs.toJson()));
  }

  Future<void> pushShortcutConfigsToNative(
    AllShortcutWidgetsConfig configs,
  ) async {
    try {
      await _channel.invokeMethod<void>(
        'updateShortcutConfigs',
        configs.toJson(),
      );
    } on MissingPluginException {
      // Ignored on non-Android platforms.
    } on PlatformException {
      // Ignored safely so UI remains responsive.
    }
  }

  Future<void> pushFinancialSnapshot({
    required int balance,
    required String balanceText,
    required String incomeText,
    required String expenseText,
    required int todayExpense,
    required String todayExpenseText,
    required bool hidden,
  }) async {
    try {
      await _channel.invokeMethod<void>('updateWidget', {
        'balance': balance,
        'balanceText': balanceText,
        'incomeText': incomeText,
        'expenseText': expenseText,
        'todayExpense': todayExpense,
        'todayExpenseText': todayExpenseText,
        'hidden': hidden,
      });
    } on MissingPluginException {
      // Ignored on non-Android platforms.
    } on PlatformException {
      // Ignored safely.
    }
  }

  Future<String?> consumePendingTransactionsJson() async {
    try {
      return await _channel.invokeMethod<String>('consumePendingTransactions');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<bool> isPinSupported() async {
    try {
      return await _channel.invokeMethod<bool>('isPinSupported') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> requestPinWidget(HomeWidgetSizeVariant variant) async {
    try {
      return await _channel.invokeMethod<bool>('requestPinWidget', {
            'variant': variant.name,
          }) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> requestPinShortcutWidget(HomeShortcutWidgetKind kind) async {
    try {
      return await _channel.invokeMethod<bool>('requestPinShortcutWidget', {
            'kind': kind.name,
          }) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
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
