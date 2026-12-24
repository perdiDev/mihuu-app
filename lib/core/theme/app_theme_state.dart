import 'package:freezed_annotation/freezed_annotation.dart';

import 'theme_preset.dart';

part 'app_theme_state.freezed.dart';

@freezed
abstract class ThemeCustomization with _$ThemeCustomization {
  const ThemeCustomization._();

  const factory ThemeCustomization({
    int? primaryHex,
    int? accentHex,
    int? surfaceBgHex,
  }) = _ThemeCustomization;

  bool get isEmpty =>
      primaryHex == null && accentHex == null && surfaceBgHex == null;

  Map<String, dynamic> toJson() {
    return {
      if (primaryHex != null) 'primaryHex': primaryHex,
      if (accentHex != null) 'accentHex': accentHex,
      if (surfaceBgHex != null) 'surfaceBgHex': surfaceBgHex,
    };
  }

  factory ThemeCustomization.fromJson(Map<String, dynamic> json) {
    return ThemeCustomization(
      primaryHex: json['primaryHex'] is int ? json['primaryHex'] as int : null,
      accentHex: json['accentHex'] is int ? json['accentHex'] as int : null,
      surfaceBgHex:
          json['surfaceBgHex'] is int ? json['surfaceBgHex'] as int : null,
    );
  }
}

@freezed
abstract class AppThemeState with _$AppThemeState {
  const AppThemeState._();

  const factory AppThemeState({
    @Default(MihuuThemePreset.minimal) MihuuThemePreset activePreset,
    @Default(MihuuAppearanceMode.system) MihuuAppearanceMode appearanceMode,
    @Default(MihuuFontFamily.plusJakartaSans) MihuuFontFamily fontFamily,
    @Default(false) bool showNavLabels,
    @Default(<MihuuThemePreset, ThemeCustomization>{})
    Map<MihuuThemePreset, ThemeCustomization> overrides,
  }) = _AppThemeState;

  ThemeCustomization get activeCustomization =>
      overrides[activePreset] ?? const ThemeCustomization();

  ThemeCustomization customizationFor(MihuuThemePreset preset) =>
      overrides[preset] ?? const ThemeCustomization();

  Map<String, dynamic> toJson() {
    return {
      'activePreset': activePreset.name,
      'appearanceMode': appearanceMode.name,
      'fontFamily': fontFamily.name,
      'showNavLabels': showNavLabels,
      'overrides': {
        for (final entry in overrides.entries)
          if (!entry.value.isEmpty) entry.key.name: entry.value.toJson(),
      },
    };
  }

  factory AppThemeState.fromJson(Map<String, dynamic> json) {
    final activePreset = MihuuThemePreset.fromName(
      json['activePreset'] as String?,
    );
    final appearanceMode = MihuuAppearanceMode.fromName(
      json['appearanceMode'] as String?,
    );
    final fontFamily = MihuuFontFamily.fromName(
      json['fontFamily'] as String?,
    );
    final showNavLabels = json['showNavLabels'] is bool
        ? json['showNavLabels'] as bool
        : false;
    final rawOverrides = json['overrides'];
    final parsedOverrides = <MihuuThemePreset, ThemeCustomization>{};

    if (rawOverrides is Map<String, dynamic>) {
      for (final entry in rawOverrides.entries) {
        final rawValue = entry.value;
        if (rawValue is Map<String, dynamic>) {
          final customization = ThemeCustomization.fromJson(rawValue);
          if (!customization.isEmpty) {
            parsedOverrides[MihuuThemePreset.fromName(entry.key)] =
                customization;
          }
        }
      }
    }

    return AppThemeState(
      activePreset: activePreset,
      appearanceMode: appearanceMode,
      fontFamily: fontFamily,
      showNavLabels: showNavLabels,
      overrides: parsedOverrides,
    );
  }
}
