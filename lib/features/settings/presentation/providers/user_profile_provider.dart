import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/router/bottom_nav_config.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/utils/reality_check.dart';

import '../../../dashboard/domain/entities/dashboard_module_config.dart';

class UserProfileState {
  const UserProfileState({
    this.nickname = '',
    this.reminderEnabled = false,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.balanceHidden = false,
    this.realityCheckEnabled = true,
    this.realityCheckLabel = RealityCheckHelper.defaultLabel,
    this.realityCheckUnitPrice = RealityCheckHelper.defaultUnitPrice,
    this.soundEffectsEnabled = true,
    this.appIconKey = 'minimal',
    this.dateJarTitle = 'Nonton Bioskop + Dinner',
    this.dateJarTargetAmount = 350000,
    this.dateJarCurrentAmount = 0,
    this.specialDayLabel = 'Anniversary',
    this.specialDayDateIso,
    this.shakeToHideEnabled = true,
    this.compactDensity = false,
    this.completedQuestDateIso,
    this.autoBackupEnabled = true,
    this.autoBackupIntervalDays = 7,
    this.autoBackupDirectory,
    this.lastAutoBackupIso,
    this.paydayDay = 25,
    this.onboardingCompleted = false,
    this.amountFontScale = 1.0,
    this.reduceMotion = false,
    this.autoReduceMotionOnLowBattery = true,
    this.lowBalanceEncouragementEnabled = true,
    this.lowBalanceThreshold = 200000,
    this.zenModeEnabled = false,
    this.dashboardCardOrder = DashboardModules.defaultCardOrder,
    this.hiddenDashboardCards = const [],
    this.pinnedQuickActions = DashboardModules.defaultPinnedActions,
    this.pinnedActionsShowLabel = false,
    this.pinnedActionsColumns = 2,
    this.adaptiveCategorySort = true,
    this.categoryAsDrawer = true,
    this.manualCategoryOrder = const [],
    this.dismissedCoachMarks = const [],
    this.amountDisplayStyle = AmountDisplayStyle.full,
    this.bottomNavItemIds = BottomNavConfig.defaultIds,
    this.weekStartsOnMonday = true,
    this.outdoorContrastMode = false,
    this.language = AppLanguage.id,
  });

  final String nickname;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final bool balanceHidden;
  final bool realityCheckEnabled;
  final String realityCheckLabel;
  final int realityCheckUnitPrice;
  final bool soundEffectsEnabled;
  final String appIconKey;
  final String dateJarTitle;
  final int dateJarTargetAmount;
  final int dateJarCurrentAmount;
  final String specialDayLabel;
  final String? specialDayDateIso;
  final bool shakeToHideEnabled;
  final bool compactDensity;
  final String? completedQuestDateIso;
  final bool autoBackupEnabled;
  final int autoBackupIntervalDays;
  final String? autoBackupDirectory;
  final String? lastAutoBackupIso;
  final int paydayDay;
  final bool onboardingCompleted;
  final double amountFontScale;
  final bool reduceMotion;
  final bool autoReduceMotionOnLowBattery;
  final bool lowBalanceEncouragementEnabled;
  final int lowBalanceThreshold;
  final bool zenModeEnabled;
  final List<String> dashboardCardOrder;
  final List<String> hiddenDashboardCards;
  final List<String> pinnedQuickActions;
  final bool pinnedActionsShowLabel;
  final int pinnedActionsColumns;
  final bool adaptiveCategorySort;
  final bool categoryAsDrawer;
  final List<int> manualCategoryOrder;
  final List<String> dismissedCoachMarks;
  final AmountDisplayStyle amountDisplayStyle;
  final List<String> bottomNavItemIds;
  final bool weekStartsOnMonday;
  final bool outdoorContrastMode;
  final AppLanguage language;

  DateTime? get specialDayDate =>
      specialDayDateIso == null ? null : DateTime.tryParse(specialDayDateIso!);

  DateTime? get lastAutoBackupAt =>
      lastAutoBackupIso == null ? null : DateTime.tryParse(lastAutoBackupIso!);

  bool isQuestCompletedToday(DateTime now) {
    final key =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return completedQuestDateIso == key;
  }

  UserProfileState copyWith({
    String? nickname,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool? balanceHidden,
    bool? realityCheckEnabled,
    String? realityCheckLabel,
    int? realityCheckUnitPrice,
    bool? soundEffectsEnabled,
    String? appIconKey,
    String? dateJarTitle,
    int? dateJarTargetAmount,
    int? dateJarCurrentAmount,
    String? specialDayLabel,
    String? specialDayDateIso,
    bool clearSpecialDayDate = false,
    bool? shakeToHideEnabled,
    bool? compactDensity,
    String? completedQuestDateIso,
    bool? autoBackupEnabled,
    int? autoBackupIntervalDays,
    String? autoBackupDirectory,
    bool clearAutoBackupDirectory = false,
    String? lastAutoBackupIso,
    int? paydayDay,
    bool? onboardingCompleted,
    double? amountFontScale,
    bool? reduceMotion,
    bool? autoReduceMotionOnLowBattery,
    bool? lowBalanceEncouragementEnabled,
    int? lowBalanceThreshold,
    bool? zenModeEnabled,
    List<String>? dashboardCardOrder,
    List<String>? hiddenDashboardCards,
    List<String>? pinnedQuickActions,
    bool? pinnedActionsShowLabel,
    int? pinnedActionsColumns,
    bool? adaptiveCategorySort,
    bool? categoryAsDrawer,
    List<int>? manualCategoryOrder,
    List<String>? dismissedCoachMarks,
    AmountDisplayStyle? amountDisplayStyle,
    List<String>? bottomNavItemIds,
    bool? weekStartsOnMonday,
    bool? outdoorContrastMode,
    AppLanguage? language,
  }) {
    return UserProfileState(
      nickname: nickname ?? this.nickname,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      balanceHidden: balanceHidden ?? this.balanceHidden,
      realityCheckEnabled: realityCheckEnabled ?? this.realityCheckEnabled,
      realityCheckLabel: realityCheckLabel ?? this.realityCheckLabel,
      realityCheckUnitPrice:
          realityCheckUnitPrice ?? this.realityCheckUnitPrice,
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      appIconKey: appIconKey ?? this.appIconKey,
      dateJarTitle: dateJarTitle ?? this.dateJarTitle,
      dateJarTargetAmount: dateJarTargetAmount ?? this.dateJarTargetAmount,
      dateJarCurrentAmount: dateJarCurrentAmount ?? this.dateJarCurrentAmount,
      specialDayLabel: specialDayLabel ?? this.specialDayLabel,
      specialDayDateIso: clearSpecialDayDate
          ? null
          : (specialDayDateIso ?? this.specialDayDateIso),
      shakeToHideEnabled: shakeToHideEnabled ?? this.shakeToHideEnabled,
      compactDensity: compactDensity ?? this.compactDensity,
      completedQuestDateIso:
          completedQuestDateIso ?? this.completedQuestDateIso,
      autoBackupEnabled: autoBackupEnabled ?? this.autoBackupEnabled,
      autoBackupIntervalDays:
          autoBackupIntervalDays ?? this.autoBackupIntervalDays,
      autoBackupDirectory: clearAutoBackupDirectory
          ? null
          : (autoBackupDirectory ?? this.autoBackupDirectory),
      lastAutoBackupIso: lastAutoBackupIso ?? this.lastAutoBackupIso,
      paydayDay: paydayDay ?? this.paydayDay,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      amountFontScale: amountFontScale ?? this.amountFontScale,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      autoReduceMotionOnLowBattery:
          autoReduceMotionOnLowBattery ?? this.autoReduceMotionOnLowBattery,
      lowBalanceEncouragementEnabled:
          lowBalanceEncouragementEnabled ?? this.lowBalanceEncouragementEnabled,
      lowBalanceThreshold: lowBalanceThreshold ?? this.lowBalanceThreshold,
      zenModeEnabled: zenModeEnabled ?? this.zenModeEnabled,
      dashboardCardOrder: dashboardCardOrder ?? this.dashboardCardOrder,
      hiddenDashboardCards: hiddenDashboardCards ?? this.hiddenDashboardCards,
      pinnedQuickActions: pinnedQuickActions ?? this.pinnedQuickActions,
      pinnedActionsShowLabel:
          pinnedActionsShowLabel ?? this.pinnedActionsShowLabel,
      pinnedActionsColumns: pinnedActionsColumns ?? this.pinnedActionsColumns,
      adaptiveCategorySort: adaptiveCategorySort ?? this.adaptiveCategorySort,
      categoryAsDrawer: categoryAsDrawer ?? this.categoryAsDrawer,
      manualCategoryOrder: manualCategoryOrder ?? this.manualCategoryOrder,
      dismissedCoachMarks: dismissedCoachMarks ?? this.dismissedCoachMarks,
      amountDisplayStyle: amountDisplayStyle ?? this.amountDisplayStyle,
      bottomNavItemIds: bottomNavItemIds ?? this.bottomNavItemIds,
      weekStartsOnMonday: weekStartsOnMonday ?? this.weekStartsOnMonday,
      outdoorContrastMode: outdoorContrastMode ?? this.outdoorContrastMode,
      language: language ?? this.language,
    );
  }

  /// Warm greeting based on time of day and active [language].
  String greetingFor(DateTime now) {
    final hour = now.hour;
    final name = nickname.trim();
    final suffix = name.isEmpty ? '' : ', $name';
    if (language.isEnglish) {
      if (hour >= 4 && hour < 12) {
        return 'Good morning$suffix!';
      } else if (hour >= 12 && hour < 17) {
        return 'Good afternoon$suffix!';
      } else if (hour >= 17 && hour < 21) {
        return 'Good evening$suffix!';
      } else {
        return 'Good night$suffix!';
      }
    }
    if (hour >= 4 && hour < 11) {
      return 'Selamat pagi$suffix!';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat siang$suffix!';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat sore$suffix!';
    } else {
      return 'Selamat malam$suffix!';
    }
  }

  String subGreetingFor(DateTime now) {
    final hour = now.hour;
    if (language.isEnglish) {
      if (hour >= 4 && hour < 12) {
        return 'Let\'s log today\'s spending.';
      } else if (hour >= 12 && hour < 17) {
        return 'What\'s for lunch? Log it here.';
      } else if (hour >= 17 && hour < 21) {
        return 'Check this evening\'s spending.';
      } else {
        return 'Spent anything today? Log it.';
      }
    }
    if (hour >= 4 && hour < 11) {
      return 'Yuk catat jajan hari ini.';
    } else if (hour >= 11 && hour < 15) {
      return 'Makan siang apa? Yuk catat.';
    } else if (hour >= 15 && hour < 18) {
      return 'Cek pengeluaran sore ini yuk.';
    } else {
      return 'Hari ini jajan apa? Yuk catat.';
    }
  }
}

class UserProfileNotifier extends Notifier<UserProfileState> {
  static const _kNickname = 'mihuu_user_nickname';
  static const _kReminderEnabled = 'mihuu_reminder_enabled';
  static const _kReminderHour = 'mihuu_reminder_hour';
  static const _kReminderMinute = 'mihuu_reminder_minute';
  static const _kBalanceHidden = 'mihuu_balance_hidden';
  static const _kRealityCheckEnabled = 'mihuu_reality_check_enabled';
  static const _kRealityCheckLabel = 'mihuu_reality_check_label';
  static const _kRealityCheckUnitPrice = 'mihuu_reality_check_unit_price';
  static const _kSoundEffectsEnabled = 'mihuu_sound_effects_enabled';
  static const _kAppIconKey = 'mihuu_app_icon_key';
  static const _kDateJarTitle = 'mihuu_date_jar_title';
  static const _kDateJarTarget = 'mihuu_date_jar_target';
  static const _kDateJarCurrent = 'mihuu_date_jar_current';
  static const _kSpecialDayLabel = 'mihuu_special_day_label';
  static const _kSpecialDayDate = 'mihuu_special_day_date';
  static const _kShakeToHideEnabled = 'mihuu_shake_to_hide_enabled';
  static const _kCompactDensity = 'mihuu_compact_density';
  static const _kCompletedQuestDate = 'mihuu_completed_quest_date';
  static const _kAutoBackupEnabled = 'mihuu_auto_backup_enabled';
  static const _kAutoBackupIntervalDays = 'mihuu_auto_backup_interval_days';
  static const _kAutoBackupDirectory = 'mihuu_auto_backup_directory';
  static const _kLastAutoBackupIso = 'mihuu_last_auto_backup_iso';
  static const _kPaydayDay = 'mihuu_payday_day';
  static const _kOnboardingCompleted = 'mihuu_onboarding_completed';
  static const _kAmountFontScale = 'mihuu_amount_font_scale';
  static const _kReduceMotion = 'mihuu_reduce_motion';
  static const _kAutoReduceMotionBattery = 'mihuu_auto_reduce_motion_battery';
  static const _kLowBalanceEncouragement = 'mihuu_low_balance_encouragement';
  static const _kLowBalanceThreshold = 'mihuu_low_balance_threshold';
  static const _kZenModeEnabled = 'mihuu_zen_mode_enabled';
  static const _kDashboardCardOrder = 'mihuu_dashboard_card_order';
  static const _kHiddenDashboardCards = 'mihuu_hidden_dashboard_cards';
  static const _kPinnedQuickActions = 'mihuu_pinned_quick_actions';
  static const _kAdaptiveCategorySort = 'mihuu_adaptive_category_sort';
  static const _kCategoryAsDrawer = 'mihuu_category_as_drawer';
  static const _kManualCategoryOrder = 'mihuu_manual_category_order';
  static const _kDismissedCoachMarks = 'mihuu_dismissed_coach_marks';
  static const _kAmountDisplayStyle = 'mihuu_amount_display_style';
  static const _kBottomNavItemIds = 'mihuu_bottom_nav_item_ids';
  static const _kWeekStartsOnMonday = 'mihuu_week_starts_on_monday';
  static const _kOutdoorContrastMode = 'mihuu_outdoor_contrast_mode';
  static const _kAppLanguage = 'mihuu_app_language';
  static const _kPinnedActionsShowLabel = 'mihuu_pinned_actions_show_label';
  static const _kPinnedActionsColumns = 'mihuu_pinned_actions_columns';

  @override
  UserProfileState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final storedOrder = prefs.getStringList(_kDashboardCardOrder);
    final storedHidden = prefs.getStringList(_kHiddenDashboardCards) ?? const [];
    final storedPinned = prefs.getStringList(_kPinnedQuickActions);
    final storedManualCats = prefs.getStringList(_kManualCategoryOrder) ?? const [];
    final storedDismissed = prefs.getStringList(_kDismissedCoachMarks) ?? const [];
    final storedNavIds = prefs.getStringList(_kBottomNavItemIds);
    return UserProfileState(
      nickname: prefs.getString(_kNickname) ?? '',
      reminderEnabled: prefs.getBool(_kReminderEnabled) ?? false,
      reminderHour: prefs.getInt(_kReminderHour) ?? 20,
      reminderMinute: prefs.getInt(_kReminderMinute) ?? 0,
      balanceHidden: prefs.getBool(_kBalanceHidden) ?? false,
      realityCheckEnabled: prefs.getBool(_kRealityCheckEnabled) ?? true,
      realityCheckLabel:
          prefs.getString(_kRealityCheckLabel) ?? RealityCheckHelper.defaultLabel,
      realityCheckUnitPrice: prefs.getInt(_kRealityCheckUnitPrice) ??
          RealityCheckHelper.defaultUnitPrice,
      soundEffectsEnabled: prefs.getBool(_kSoundEffectsEnabled) ?? true,
      appIconKey: prefs.getString(_kAppIconKey) ?? 'minimal',
      dateJarTitle:
          prefs.getString(_kDateJarTitle) ?? 'Nonton Bioskop + Dinner',
      dateJarTargetAmount: prefs.getInt(_kDateJarTarget) ?? 350000,
      dateJarCurrentAmount: prefs.getInt(_kDateJarCurrent) ?? 0,
      specialDayLabel: prefs.getString(_kSpecialDayLabel) ?? 'Anniversary',
      specialDayDateIso: prefs.getString(_kSpecialDayDate),
      shakeToHideEnabled: prefs.getBool(_kShakeToHideEnabled) ?? true,
      compactDensity: prefs.getBool(_kCompactDensity) ?? false,
      completedQuestDateIso: prefs.getString(_kCompletedQuestDate),
      autoBackupEnabled: prefs.getBool(_kAutoBackupEnabled) ?? true,
      autoBackupIntervalDays: prefs.getInt(_kAutoBackupIntervalDays) ?? 7,
      autoBackupDirectory: prefs.getString(_kAutoBackupDirectory),
      lastAutoBackupIso: prefs.getString(_kLastAutoBackupIso),
      paydayDay: (prefs.getInt(_kPaydayDay) ?? 25).clamp(1, 28),
      onboardingCompleted: prefs.getBool(_kOnboardingCompleted) ?? false,
      amountFontScale: (prefs.getDouble(_kAmountFontScale) ?? 1.0).clamp(1.0, 1.35),
      reduceMotion: prefs.getBool(_kReduceMotion) ?? false,
      autoReduceMotionOnLowBattery:
          prefs.getBool(_kAutoReduceMotionBattery) ?? true,
      lowBalanceEncouragementEnabled:
          prefs.getBool(_kLowBalanceEncouragement) ?? true,
      lowBalanceThreshold: prefs.getInt(_kLowBalanceThreshold) ?? 200000,
      zenModeEnabled: prefs.getBool(_kZenModeEnabled) ?? false,
      dashboardCardOrder: storedOrder == null
          ? DashboardModules.defaultCardOrder
          : DashboardModules.normalizeCardOrder(storedOrder),
      hiddenDashboardCards: storedHidden,
      pinnedQuickActions:
          (storedPinned != null && storedPinned.isNotEmpty)
              ? storedPinned
              : DashboardModules.defaultPinnedActions,
      pinnedActionsShowLabel: prefs.getBool(_kPinnedActionsShowLabel) ?? false,
      pinnedActionsColumns:
          (prefs.getInt(_kPinnedActionsColumns) ?? 2).clamp(1, 2),
      adaptiveCategorySort: prefs.getBool(_kAdaptiveCategorySort) ?? true,
      categoryAsDrawer: prefs.getBool(_kCategoryAsDrawer) ?? true,
      manualCategoryOrder: storedManualCats
          .map(int.tryParse)
          .whereType<int>()
          .toList(growable: false),
      dismissedCoachMarks: storedDismissed,
      amountDisplayStyle:
          AmountDisplayStyle.fromKey(prefs.getString(_kAmountDisplayStyle)),
      bottomNavItemIds: storedNavIds == null
          ? BottomNavConfig.defaultIds
          : BottomNavConfig.normalizeIds(storedNavIds),
      weekStartsOnMonday: prefs.getBool(_kWeekStartsOnMonday) ?? true,
      outdoorContrastMode: prefs.getBool(_kOutdoorContrastMode) ?? false,
      language: AppLanguage.fromStorageKey(prefs.getString(_kAppLanguage)),
    );
  }

  Future<void> toggleBalanceHidden() async {
    final next = !state.balanceHidden;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kBalanceHidden, next);
    state = state.copyWith(balanceHidden: next);
  }

  Future<void> setNickname(String nickname) async {
    final trimmed = nickname.trim();
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kNickname, trimmed);
    state = state.copyWith(nickname: trimmed);
  }

  Future<void> setReminder({
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    final nextHour = hour ?? state.reminderHour;
    final nextMinute = minute ?? state.reminderMinute;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kReminderEnabled, enabled);
    await prefs.setInt(_kReminderHour, nextHour);
    await prefs.setInt(_kReminderMinute, nextMinute);
    state = state.copyWith(
      reminderEnabled: enabled,
      reminderHour: nextHour,
      reminderMinute: nextMinute,
    );
  }

  Future<void> setRealityCheck({
    bool? enabled,
    String? label,
    int? unitPrice,
  }) async {
    final nextEnabled = enabled ?? state.realityCheckEnabled;
    final nextLabel = (label?.trim().isNotEmpty ?? false)
        ? label!.trim()
        : state.realityCheckLabel;
    final nextPrice = (unitPrice != null && unitPrice > 0)
        ? unitPrice
        : state.realityCheckUnitPrice;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kRealityCheckEnabled, nextEnabled);
    await prefs.setString(_kRealityCheckLabel, nextLabel);
    await prefs.setInt(_kRealityCheckUnitPrice, nextPrice);
    state = state.copyWith(
      realityCheckEnabled: nextEnabled,
      realityCheckLabel: nextLabel,
      realityCheckUnitPrice: nextPrice,
    );
  }

  Future<void> setSoundEffectsEnabled(bool enabled) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kSoundEffectsEnabled, enabled);
    state = state.copyWith(soundEffectsEnabled: enabled);
  }

  Future<void> setAppIconKey(String key) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kAppIconKey, key);
    state = state.copyWith(appIconKey: key);
  }

  Future<void> setShakeToHideEnabled(bool enabled) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kShakeToHideEnabled, enabled);
    state = state.copyWith(shakeToHideEnabled: enabled);
  }

  Future<void> setCompactDensity(bool compact) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kCompactDensity, compact);
    state = state.copyWith(compactDensity: compact);
  }

  Future<void> markQuestCompletedToday(DateTime now) async {
    final key =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kCompletedQuestDate, key);
    state = state.copyWith(completedQuestDateIso: key);
  }

  Future<void> setAutoBackupSettings({
    bool? enabled,
    int? intervalDays,
    String? directory,
    bool clearDirectory = false,
  }) async {
    final nextEnabled = enabled ?? state.autoBackupEnabled;
    final nextInterval =
        (intervalDays != null && intervalDays >= 1) ? intervalDays : state.autoBackupIntervalDays;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kAutoBackupEnabled, nextEnabled);
    await prefs.setInt(_kAutoBackupIntervalDays, nextInterval);
    if (clearDirectory) {
      await prefs.remove(_kAutoBackupDirectory);
    } else if (directory != null) {
      await prefs.setString(_kAutoBackupDirectory, directory);
    }
    state = state.copyWith(
      autoBackupEnabled: nextEnabled,
      autoBackupIntervalDays: nextInterval,
      autoBackupDirectory: directory,
      clearAutoBackupDirectory: clearDirectory,
    );
  }

  Future<void> recordLastAutoBackup(DateTime timestamp) async {
    final iso = timestamp.toUtc().toIso8601String();
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kLastAutoBackupIso, iso);
    state = state.copyWith(lastAutoBackupIso: iso);
  }

  Future<void> completeOnboarding({
    String? nickname,
    int? paydayDay,
  }) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final nextNickname = nickname?.trim() ?? state.nickname;
    final nextPayday = (paydayDay ?? state.paydayDay).clamp(1, 28);
    await prefs.setString(_kNickname, nextNickname);
    await prefs.setInt(_kPaydayDay, nextPayday);
    await prefs.setBool(_kOnboardingCompleted, true);
    state = state.copyWith(
      nickname: nextNickname,
      paydayDay: nextPayday,
      onboardingCompleted: true,
    );
  }

  Future<void> setPaydayDay(int day) async {
    final clamped = day.clamp(1, 28);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_kPaydayDay, clamped);
    state = state.copyWith(paydayDay: clamped);
  }

  Future<void> setAmountFontScale(double scale) async {
    final clamped = scale.clamp(1.0, 1.35);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setDouble(_kAmountFontScale, clamped);
    state = state.copyWith(amountFontScale: clamped);
  }

  Future<void> setReduceMotion({
    bool? reduceMotion,
    bool? autoReduceMotionOnLowBattery,
  }) async {
    final nextReduce = reduceMotion ?? state.reduceMotion;
    final nextAuto =
        autoReduceMotionOnLowBattery ?? state.autoReduceMotionOnLowBattery;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kReduceMotion, nextReduce);
    await prefs.setBool(_kAutoReduceMotionBattery, nextAuto);
    state = state.copyWith(
      reduceMotion: nextReduce,
      autoReduceMotionOnLowBattery: nextAuto,
    );
  }

  Future<void> setLowBalanceEncouragement({
    bool? enabled,
    int? threshold,
  }) async {
    final nextEnabled = enabled ?? state.lowBalanceEncouragementEnabled;
    final nextThreshold = (threshold != null && threshold >= 0)
        ? threshold
        : state.lowBalanceThreshold;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kLowBalanceEncouragement, nextEnabled);
    await prefs.setInt(_kLowBalanceThreshold, nextThreshold);
    state = state.copyWith(
      lowBalanceEncouragementEnabled: nextEnabled,
      lowBalanceThreshold: nextThreshold,
    );
  }

  Future<void> updateDateJar({
    String? title,
    int? targetAmount,
    int? currentAmount,
    String? specialDayLabel,
    DateTime? specialDayDate,
    bool clearSpecialDayDate = false,
  }) async {
    final nextTitle = (title?.trim().isNotEmpty ?? false)
        ? title!.trim()
        : state.dateJarTitle;
    final nextTarget = (targetAmount != null && targetAmount > 0)
        ? targetAmount
        : state.dateJarTargetAmount;
    final nextCurrent = (currentAmount != null && currentAmount >= 0)
        ? currentAmount
        : state.dateJarCurrentAmount;
    final nextSpecialLabel = (specialDayLabel?.trim().isNotEmpty ?? false)
        ? specialDayLabel!.trim()
        : state.specialDayLabel;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kDateJarTitle, nextTitle);
    await prefs.setInt(_kDateJarTarget, nextTarget);
    await prefs.setInt(_kDateJarCurrent, nextCurrent);
    await prefs.setString(_kSpecialDayLabel, nextSpecialLabel);
    String? nextIso = state.specialDayDateIso;
    if (clearSpecialDayDate) {
      await prefs.remove(_kSpecialDayDate);
      nextIso = null;
    } else if (specialDayDate != null) {
      nextIso = specialDayDate.toIso8601String();
      await prefs.setString(_kSpecialDayDate, nextIso);
    }
    state = state.copyWith(
      dateJarTitle: nextTitle,
      dateJarTargetAmount: nextTarget,
      dateJarCurrentAmount: nextCurrent,
      specialDayLabel: nextSpecialLabel,
      specialDayDateIso: nextIso,
      clearSpecialDayDate: clearSpecialDayDate,
    );
  }

  Future<void> setZenModeEnabled(bool enabled) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kZenModeEnabled, enabled);
    state = state.copyWith(zenModeEnabled: enabled);
  }

  Future<void> setDashboardCardOrder(List<String> order) async {
    final normalized = DashboardModules.normalizeCardOrder(order);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(_kDashboardCardOrder, normalized);
    state = state.copyWith(dashboardCardOrder: normalized);
  }

  Future<void> toggleDashboardCardHidden(String cardId) async {
    final next = List<String>.from(state.hiddenDashboardCards);
    if (next.contains(cardId)) {
      next.remove(cardId);
    } else {
      next.add(cardId);
    }
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(_kHiddenDashboardCards, next);
    state = state.copyWith(hiddenDashboardCards: next);
  }

  Future<void> resetDashboardLayout() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kDashboardCardOrder);
    await prefs.remove(_kHiddenDashboardCards);
    state = state.copyWith(
      dashboardCardOrder: DashboardModules.defaultCardOrder,
      hiddenDashboardCards: const [],
    );
  }

  Future<void> setPinnedQuickActions(List<String> actionIds) async {
    final normalized = actionIds.toSet().toList(growable: false);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(_kPinnedQuickActions, normalized);
    state = state.copyWith(pinnedQuickActions: normalized);
  }

  Future<void> setPinnedActionsShowLabel(bool showLabel) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kPinnedActionsShowLabel, showLabel);
    state = state.copyWith(pinnedActionsShowLabel: showLabel);
  }

  Future<void> setPinnedActionsColumns(int columns) async {
    final normalized = columns.clamp(1, 2);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_kPinnedActionsColumns, normalized);
    state = state.copyWith(pinnedActionsColumns: normalized);
  }

  Future<void> resetPinnedQuickActions() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kPinnedQuickActions);
    await prefs.remove(_kPinnedActionsShowLabel);
    await prefs.remove(_kPinnedActionsColumns);
    state = state.copyWith(
      pinnedQuickActions: DashboardModules.defaultPinnedActions,
      pinnedActionsShowLabel: false,
      pinnedActionsColumns: 2,
    );
  }

  Future<void> setAdaptiveCategorySort(bool adaptive) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kAdaptiveCategorySort, adaptive);
    state = state.copyWith(adaptiveCategorySort: adaptive);
  }

  Future<void> setCategoryAsDrawer(bool asDrawer) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kCategoryAsDrawer, asDrawer);
    state = state.copyWith(categoryAsDrawer: asDrawer);
  }

  Future<void> setManualCategoryOrder(List<int> categoryIds) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(
      _kManualCategoryOrder,
      categoryIds.map((e) => e.toString()).toList(growable: false),
    );
    state = state.copyWith(manualCategoryOrder: categoryIds);
  }

  Future<void> dismissCoachMark(String markKey) async {
    if (state.dismissedCoachMarks.contains(markKey)) return;
    final next = [...state.dismissedCoachMarks, markKey];
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(_kDismissedCoachMarks, next);
    state = state.copyWith(dismissedCoachMarks: next);
  }

  Future<void> resetCoachMarks() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kDismissedCoachMarks);
    state = state.copyWith(dismissedCoachMarks: const []);
  }

  Future<void> setAmountDisplayStyle(AmountDisplayStyle style) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kAmountDisplayStyle, style.storageKey);
    state = state.copyWith(amountDisplayStyle: style);
  }

  Future<void> setBottomNavItemIds(List<String> ids) async {
    final normalized = BottomNavConfig.normalizeIds(ids);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(_kBottomNavItemIds, normalized);
    state = state.copyWith(bottomNavItemIds: normalized);
  }

  Future<void> resetBottomNavLayout() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kBottomNavItemIds);
    state = state.copyWith(bottomNavItemIds: BottomNavConfig.defaultIds);
  }

  Future<void> setWeekStartsOnMonday(bool startsOnMonday) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kWeekStartsOnMonday, startsOnMonday);
    state = state.copyWith(weekStartsOnMonday: startsOnMonday);
  }

  Future<void> setOutdoorContrastMode(bool enabled) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kOutdoorContrastMode, enabled);
    state = state.copyWith(outdoorContrastMode: enabled);
  }

  Future<void> setLanguage(AppLanguage language) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kAppLanguage, language.storageKey);
    state = state.copyWith(language: language);
  }
}

final userProfileProvider =
    NotifierProvider<UserProfileNotifier, UserProfileState>(
  UserProfileNotifier.new,
);
