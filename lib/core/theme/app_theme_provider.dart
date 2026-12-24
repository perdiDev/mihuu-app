import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme_state.dart';
import 'theme_preset.dart';

part 'app_theme_provider.g.dart';

class ThemeStorage {
  const ThemeStorage(this._prefs);

  static const String storageKey = 'mihuu_app_theme_state_v1';

  final SharedPreferences _prefs;

  AppThemeState load() {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      return const AppThemeState();
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppThemeState.fromJson(decoded);
      }
    } on FormatException {
      return const AppThemeState();
    }

    return const AppThemeState();
  }

  Future<void> save(AppThemeState state) async {
    await _prefs.setString(storageKey, jsonEncode(state.toJson()));
  }
}

@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope.',
  );
}

@Riverpod(keepAlive: true)
ThemeStorage themeStorage(Ref ref) {
  return ThemeStorage(ref.watch(sharedPreferencesProvider));
}

@Riverpod(keepAlive: true)
class AppThemeNotifier extends _$AppThemeNotifier {
  @override
  AppThemeState build() {
    return ref.watch(themeStorageProvider).load();
  }

  Future<void> selectPreset(MihuuThemePreset preset) async {
    final next = state.copyWith(activePreset: preset);
    state = next;
    await ref.read(themeStorageProvider).save(next);
  }

  Future<void> selectAppearanceMode(MihuuAppearanceMode mode) async {
    final next = state.copyWith(appearanceMode: mode);
    state = next;
    await ref.read(themeStorageProvider).save(next);
  }

  Future<void> selectFontFamily(MihuuFontFamily fontFamily) async {
    final next = state.copyWith(fontFamily: fontFamily);
    state = next;
    await ref.read(themeStorageProvider).save(next);
  }

  Future<void> setShowNavLabels(bool show) async {
    final next = state.copyWith(showNavLabels: show);
    state = next;
    await ref.read(themeStorageProvider).save(next);
  }

  Future<void> updatePresetColors(
    MihuuThemePreset preset, {
    int? primaryHex,
    int? accentHex,
    int? surfaceBgHex,
  }) async {
    final current = state.customizationFor(preset);
    final updated = current.copyWith(
      primaryHex: primaryHex ?? current.primaryHex,
      accentHex: accentHex ?? current.accentHex,
      surfaceBgHex: surfaceBgHex ?? current.surfaceBgHex,
    );

    final nextOverrides = Map<MihuuThemePreset, ThemeCustomization>.from(
      state.overrides,
    );
    if (updated.isEmpty) {
      nextOverrides.remove(preset);
    } else {
      nextOverrides[preset] = updated;
    }

    final next = state.copyWith(overrides: nextOverrides);
    state = next;
    await ref.read(themeStorageProvider).save(next);
  }

  Future<void> resetPresetColors(MihuuThemePreset preset) async {
    if (!state.overrides.containsKey(preset)) return;

    final nextOverrides = Map<MihuuThemePreset, ThemeCustomization>.from(
      state.overrides,
    )..remove(preset);

    final next = state.copyWith(overrides: nextOverrides);
    state = next;
    await ref.read(themeStorageProvider).save(next);
  }
}
