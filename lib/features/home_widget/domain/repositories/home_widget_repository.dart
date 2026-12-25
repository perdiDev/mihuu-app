import '../entities/home_widget_config.dart';
import '../entities/pending_widget_transaction.dart';
import '../entities/shortcut_widget_config.dart';

abstract interface class HomeWidgetRepository {
  Future<HomeWidgetConfig> loadConfig();

  Future<void> saveAndSyncConfig(HomeWidgetConfig config);

  Future<AllShortcutWidgetsConfig> loadShortcutConfigs();

  Future<void> saveAndSyncShortcutConfigs(AllShortcutWidgetsConfig configs);

  Future<void> syncFinancialSnapshot({
    required int balance,
    required int totalIncome,
    required int totalExpense,
    required int todayExpense,
    required bool hidden,
  });

  Future<List<PendingWidgetTransaction>> consumePendingTransactions();

  Future<bool> isPinWidgetSupported();

  Future<bool> requestPinWidget({
    HomeWidgetSizeVariant variant = HomeWidgetSizeVariant.full,
  });

  Future<bool> requestPinShortcutWidget(HomeShortcutWidgetKind kind);

  Future<String?> consumeLaunchAction();
}
