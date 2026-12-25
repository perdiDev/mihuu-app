import 'dart:convert';

import '../../../../core/theme/currency_formatter.dart';
import '../../domain/entities/home_widget_config.dart';
import '../../domain/entities/pending_widget_transaction.dart';
import '../../domain/entities/shortcut_widget_config.dart';
import '../../domain/repositories/home_widget_repository.dart';
import '../datasources/home_widget_platform_datasource.dart';

class HomeWidgetRepositoryImpl implements HomeWidgetRepository {
  const HomeWidgetRepositoryImpl(this._dataSource);

  final HomeWidgetPlatformDataSource _dataSource;

  @override
  Future<HomeWidgetConfig> loadConfig() => _dataSource.loadConfig();

  @override
  Future<void> saveAndSyncConfig(HomeWidgetConfig config) async {
    await _dataSource.saveConfigLocal(config);
    await _dataSource.pushConfigToNative(config);
  }

  @override
  Future<AllShortcutWidgetsConfig> loadShortcutConfigs() =>
      _dataSource.loadShortcutConfigs();

  @override
  Future<void> saveAndSyncShortcutConfigs(
    AllShortcutWidgetsConfig configs,
  ) async {
    await _dataSource.saveShortcutConfigsLocal(configs);
    await _dataSource.pushShortcutConfigsToNative(configs);
  }

  @override
  Future<void> syncFinancialSnapshot({
    required int balance,
    required int totalIncome,
    required int totalExpense,
    required int todayExpense,
    required bool hidden,
  }) {
    return _dataSource.pushFinancialSnapshot(
      balance: balance,
      balanceText: hidden ? 'Rp ••••••' : CurrencyFormatter.format(balance),
      incomeText: hidden ? '•••' : CurrencyFormatter.format(totalIncome),
      expenseText: hidden ? '•••' : CurrencyFormatter.format(totalExpense),
      todayExpense: todayExpense,
      todayExpenseText:
          hidden ? 'Rp •••' : CurrencyFormatter.format(todayExpense),
      hidden: hidden,
    );
  }

  @override
  Future<List<PendingWidgetTransaction>> consumePendingTransactions() async {
    final raw = await _dataSource.consumePendingTransactionsJson();
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final items = <PendingWidgetTransaction>[];
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          final parsed = PendingWidgetTransaction.fromJson(entry);
          if (parsed != null) items.add(parsed);
        }
      }
      return items;
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<bool> isPinWidgetSupported() => _dataSource.isPinSupported();

  @override
  Future<bool> requestPinWidget({
    HomeWidgetSizeVariant variant = HomeWidgetSizeVariant.full,
  }) =>
      _dataSource.requestPinWidget(variant);

  @override
  Future<bool> requestPinShortcutWidget(HomeShortcutWidgetKind kind) =>
      _dataSource.requestPinShortcutWidget(kind);

  @override
  Future<String?> consumeLaunchAction() => _dataSource.consumeLaunchAction();
}
