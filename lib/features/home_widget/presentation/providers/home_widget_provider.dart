import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../data/datasources/home_widget_platform_datasource.dart';
import '../../data/repositories/home_widget_repository_impl.dart';
import '../../domain/entities/home_widget_config.dart';
import '../../domain/entities/shortcut_widget_config.dart';
import '../../domain/repositories/home_widget_repository.dart';

part 'home_widget_provider.g.dart';

@riverpod
HomeWidgetRepository homeWidgetRepository(Ref ref) {
  return const HomeWidgetRepositoryImpl(HomeWidgetPlatformDataSource());
}

@riverpod
class HomeWidgetController extends _$HomeWidgetController {
  @override
  HomeWidgetConfig build() {
    _hydrate();
    return const HomeWidgetConfig();
  }

  Future<void> _hydrate() async {
    final loaded = await ref.read(homeWidgetRepositoryProvider).loadConfig();
    if (ref.mounted) {
      state = loaded;
    }
  }

  void update(HomeWidgetConfig next) {
    state = next;
  }

  void applyPreset(HomeWidgetStylePreset preset) {
    state = state.copyWith(
      backgroundColorValue: preset.backgroundColorValue,
      textColorValue: preset.textColorValue,
      accentColorValue: preset.accentColorValue,
      widgetOpacity: preset.widgetOpacity,
      cornerRadius: preset.cornerRadius,
      character: preset.character,
      fontFamilyName: preset.fontFamilyName,
      showBorder: preset.showBorder,
    );
  }

  void applyThemeColors({
    required int backgroundColorValue,
    required int textColorValue,
    required int accentColorValue,
    required MihuuMascotCharacter mascot,
    required String? fontFamilyName,
  }) {
    final mappedChar = switch (mascot) {
      MihuuMascotCharacter.moonCat => HomeWidgetCharacter.moonCat,
      MihuuMascotCharacter.strawberryCat => HomeWidgetCharacter.strawberryCat,
      MihuuMascotCharacter.bear => HomeWidgetCharacter.bear,
      _ => HomeWidgetCharacter.pastelCat,
    };
    state = state.copyWith(
      backgroundColorValue: backgroundColorValue,
      textColorValue: textColorValue,
      accentColorValue: accentColorValue,
      character: mappedChar,
      characterEnabled: mascot != MihuuMascotCharacter.none,
      fontFamilyName: fontFamilyName ?? '',
    );
  }

  void resetDefaults() {
    state = const HomeWidgetConfig();
  }

  Future<void> saveAndSync() {
    return ref.read(homeWidgetRepositoryProvider).saveAndSyncConfig(state);
  }

  Future<bool> requestPinWidget({
    HomeWidgetSizeVariant variant = HomeWidgetSizeVariant.full,
  }) async {
    await saveAndSync();
    return ref.read(homeWidgetRepositoryProvider).requestPinWidget(
          variant: variant,
        );
  }
}

@riverpod
class ShortcutWidgetsController extends _$ShortcutWidgetsController {
  @override
  AllShortcutWidgetsConfig build() {
    _hydrate();
    return AllShortcutWidgetsConfig.defaults();
  }

  Future<void> _hydrate() async {
    final loaded =
        await ref.read(homeWidgetRepositoryProvider).loadShortcutConfigs();
    if (ref.mounted) {
      state = loaded;
    }
  }

  void updateWidget(ShortcutWidgetConfig next) {
    state = state.withUpdated(next);
  }

  void resetWidget(HomeShortcutWidgetKind kind) {
    state = state.withUpdated(ShortcutWidgetConfig.defaults(kind));
  }

  Future<void> saveAndSync() {
    return ref
        .read(homeWidgetRepositoryProvider)
        .saveAndSyncShortcutConfigs(state);
  }

  Future<bool> requestPin(HomeShortcutWidgetKind kind) async {
    await ref.read(homeWidgetControllerProvider.notifier).saveAndSync();
    await saveAndSync();
    return ref
        .read(homeWidgetRepositoryProvider)
        .requestPinShortcutWidget(kind);
  }
}

/// Consumes any transactions recorded directly from the Android home widget
/// and persists them into the local Drift database.
Future<int> drainPendingWidgetTransactions(WidgetRef ref) async {
  final txRepo = ref.read(transactionRepositoryProvider);
  final expenseCategories =
      await txRepo.watchCategoriesByType(TransactionKind.expense).first;
  final incomeCategories =
      await txRepo.watchCategoriesByType(TransactionKind.income).first;
  final cards = await ref.read(cardRepositoryProvider).watchCards().first;
  if (expenseCategories.isEmpty || cards.isEmpty) return 0;

  final widgetRepo = ref.read(homeWidgetRepositoryProvider);
  final pending = await widgetRepo.consumePendingTransactions();
  if (pending.isEmpty) return 0;

  final defaultExpenseCategoryId = expenseCategories.first.id;
  final defaultIncomeCategoryId = incomeCategories.isNotEmpty
      ? incomeCategories.first.id
      : defaultExpenseCategoryId;
  final defaultCard =
      cards.where((c) => !c.isPaylater).firstOrNull ?? cards.first;

  var savedCount = 0;
  for (final item in pending) {
    try {
      await txRepo.saveTransaction(
        title: item.title,
        amount: item.amount,
        type: item.isIncome ? TransactionKind.income : TransactionKind.expense,
        categoryId: item.isIncome
            ? defaultIncomeCategoryId
            : defaultExpenseCategoryId,
        cardId: defaultCard.id,
        occurredAt: item.occurredAtUtc.toLocal(),
        note: 'Dicatat dari Widget Layar Utama',
      );
      savedCount++;
    } on Exception catch (_) {
      // Skip malformed item without aborting remaining pending widget entries.
    }
  }
  return savedCount;
}
