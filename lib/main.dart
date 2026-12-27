import 'dart:async';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/l10n/app_language.dart';
import 'core/router/app_router.dart';
import 'core/services/error_log_service.dart';
import 'core/services/shake_detector_service.dart';
import 'core/theme/app_theme_provider.dart';
import 'core/theme/app_theme_state.dart';
import 'core/theme/mihuu_theme.dart';
import 'core/theme/theme_preset.dart';
import 'core/theme/widgets/circular_theme_reveal.dart';
import 'core/widgets/demo_mode_banner_host.dart';
import 'features/security/presentation/widgets/app_lock_gate.dart';
import 'features/settings/presentation/providers/user_profile_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorLogHooks();
  final results = await Future.wait<Object?>([
    SharedPreferences.getInstance(),
    initializeDateFormatting('id_ID'),
    initializeDateFormatting('en_US'),
  ]);
  final prefs = results[0]! as SharedPreferences;
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MihuuApp(),
    ),
  );
}

void _installErrorLogHooks() {
  final previousFlutterError = FlutterError.onError;
  FlutterError.onError = (details) {
    unawaited(
      ErrorLogService.instance.record(
        details.exception,
        details.stack,
        contextLabel: details.context?.toDescription(),
      ),
    );
    if (previousFlutterError != null) {
      previousFlutterError(details);
    } else {
      FlutterError.presentError(details);
    }
  };

  final previousPlatformError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(
      ErrorLogService.instance.record(
        error,
        stack,
        contextLabel: 'PlatformDispatcher.onError',
      ),
    );
    return previousPlatformError?.call(error, stack) ?? false;
  };
}

class MihuuApp extends ConsumerStatefulWidget {
  const MihuuApp({super.key});

  @override
  ConsumerState<MihuuApp> createState() => _MihuuAppState();
}

class _MihuuAppState extends ConsumerState<MihuuApp> {
  StreamSubscription<int>? _shakeSub;
  _ThemeCacheKey? _lightCacheKey;
  ThemeData? _cachedLightTheme;
  _ThemeCacheKey? _darkCacheKey;
  ThemeData? _cachedDarkTheme;

  @override
  void initState() {
    super.initState();
    // Defer accelerometer registration off the critical first-frame path.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncShakeListener(ref.read(userProfileProvider).shakeToHideEnabled);
    });
  }

  void _syncShakeListener(bool enabled) {
    if (enabled && _shakeSub == null) {
      _shakeSub = ref.read(shakeDetectorServiceProvider).onShake.listen((_) {
        final profile = ref.read(userProfileProvider);
        if (!profile.shakeToHideEnabled || profile.balanceHidden) return;
        HapticFeedback.mediumImpact();
        ref.read(userProfileProvider.notifier).toggleBalanceHidden();
      });
    } else if (!enabled && _shakeSub != null) {
      _shakeSub?.cancel();
      _shakeSub = null;
    }
  }

  ThemeData _getLightTheme(AppThemeState themeState) {
    final key = _ThemeCacheKey(
      themeState.activePreset,
      themeState.activeCustomization,
      themeState.fontFamily,
    );
    if (_cachedLightTheme != null && _lightCacheKey == key) {
      return _cachedLightTheme!;
    }
    _lightCacheKey = key;
    return _cachedLightTheme = MihuuTheme.buildTheme(
      key.preset,
      customization: key.customization,
      brightness: Brightness.light,
      fontFamily: key.fontFamily,
    );
  }

  ThemeData _getDarkTheme(AppThemeState themeState) {
    final key = _ThemeCacheKey(
      themeState.activePreset,
      themeState.activeCustomization,
      themeState.fontFamily,
    );
    if (_cachedDarkTheme != null && _darkCacheKey == key) {
      return _cachedDarkTheme!;
    }
    _darkCacheKey = key;
    return _cachedDarkTheme = MihuuTheme.buildTheme(
      key.preset,
      customization: key.customization,
      brightness: Brightness.dark,
      fontFamily: key.fontFamily,
    );
  }

  @override
  void dispose() {
    _shakeSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(
      userProfileProvider.select((s) => s.shakeToHideEnabled),
      (_, enabled) => _syncShakeListener(enabled),
    );

    final themeState = ref.watch(appThemeProvider);
    final reduceMotion = ref.watch(
      userProfileProvider.select((s) => s.reduceMotion),
    );
    final language = ref.watch(
      userProfileProvider.select((s) => s.language),
    );
    final mode = themeState.appearanceMode;
    final lightTheme = mode == MihuuAppearanceMode.dark
        ? null
        : _getLightTheme(themeState);
    final darkTheme = mode == MihuuAppearanceMode.light
        ? null
        : _getDarkTheme(themeState);
    final themeMode = switch (mode) {
      MihuuAppearanceMode.system => ThemeMode.system,
      MihuuAppearanceMode.light => ThemeMode.light,
      MihuuAppearanceMode.dark => ThemeMode.dark,
    };

    return MaterialApp.router(
      title: 'Mihuu',
      debugShowCheckedModeBanner: false,
      locale: Locale(language.storageKey),
      theme: lightTheme ?? darkTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      themeAnimationDuration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
      themeAnimationCurve: Curves.easeInOut,
      routerConfig: appRouter,
      builder: (context, child) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: CircularThemeRevealScope(
          reduceMotion: reduceMotion,
          child: AppLockGate(
            child: DemoModeBannerHost(
              isEnglish: language == AppLanguage.en,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeCacheKey {
  const _ThemeCacheKey(this.preset, this.customization, this.fontFamily);

  final MihuuThemePreset preset;
  final ThemeCustomization customization;
  final MihuuFontFamily fontFamily;

  @override
  bool operator ==(Object other) {
    return other is _ThemeCacheKey &&
        other.preset == preset &&
        other.customization == customization &&
        other.fontFamily == fontFamily;
  }

  @override
  int get hashCode => Object.hash(preset, customization, fontFamily);
}
