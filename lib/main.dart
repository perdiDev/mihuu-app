import 'dart:async';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router/app_router.dart';
import 'core/services/error_log_service.dart';
import 'core/services/shake_detector_service.dart';
import 'core/theme/app_theme_provider.dart';
import 'core/theme/mihuu_theme.dart';
import 'core/theme/theme_preset.dart';
import 'core/theme/widgets/circular_theme_reveal.dart';
import 'features/security/presentation/widgets/app_lock_gate.dart';
import 'features/settings/presentation/providers/user_profile_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorLogHooks();
  await Future.wait([
    initializeDateFormatting('id_ID'),
    initializeDateFormatting('en_US'),
  ]);
  final prefs = await SharedPreferences.getInstance();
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

  @override
  void initState() {
    super.initState();
    _shakeSub = ref.read(shakeDetectorServiceProvider).onShake.listen((_) {
      final profile = ref.read(userProfileProvider);
      if (!profile.shakeToHideEnabled) return;
      HapticFeedback.mediumImpact();
      ref.read(userProfileProvider.notifier).toggleBalanceHidden();
    });
  }

  @override
  void dispose() {
    _shakeSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(appThemeProvider);
    final reduceMotion = ref.watch(
      userProfileProvider.select((s) => s.reduceMotion),
    );
    final language = ref.watch(
      userProfileProvider.select((s) => s.language),
    );
    final lightTheme = MihuuTheme.buildTheme(
      themeState.activePreset,
      customization: themeState.activeCustomization,
      brightness: Brightness.light,
      fontFamily: themeState.fontFamily,
    );
    final darkTheme = MihuuTheme.buildTheme(
      themeState.activePreset,
      customization: themeState.activeCustomization,
      brightness: Brightness.dark,
      fontFamily: themeState.fontFamily,
    );
    final themeMode = switch (themeState.appearanceMode) {
      MihuuAppearanceMode.system => ThemeMode.system,
      MihuuAppearanceMode.light => ThemeMode.light,
      MihuuAppearanceMode.dark => ThemeMode.dark,
    };

    return MaterialApp.router(
      title: 'Mihuu',
      debugShowCheckedModeBanner: false,
      locale: Locale(language.storageKey),
      theme: lightTheme,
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
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
