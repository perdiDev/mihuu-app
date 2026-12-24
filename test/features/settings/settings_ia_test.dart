import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/core/theme/mihuu_theme.dart';
import 'package:mihuu/core/theme/theme_preset.dart';
import 'package:mihuu/features/settings/presentation/screens/feature_hub_screen.dart';
import 'package:mihuu/features/settings/presentation/screens/settings_about_screen.dart';
import 'package:mihuu/features/settings/presentation/screens/settings_accessibility_screen.dart';
import 'package:mihuu/features/settings/presentation/screens/settings_appearance_screen.dart';
import 'package:mihuu/features/settings/presentation/screens/settings_data_screen.dart';
import 'package:mihuu/features/settings/presentation/screens/settings_general_screen.dart';
import 'package:mihuu/features/settings/presentation/screens/settings_reminders_screen.dart';
import 'package:mihuu/features/settings/presentation/screens/settings_screen.dart';
import 'package:mihuu/features/settings/presentation/screens/settings_system_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  setUp(() async {
    await prefs.clear();
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        theme: MihuuTheme.buildTheme(MihuuThemePreset.minimal),
        home: child,
      ),
    );
  }

  testWidgets('SettingsScreen shows concise 7-entry IA and live search',
      (tester) async {
    await tester.pumpWidget(wrap(const SettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Semua Fitur & Alat Mihuu'), findsOneWidget);
    expect(find.text('Profil & Umum'), findsOneWidget);
    expect(find.text('Tampilan & Tata Letak'), findsOneWidget);
    expect(find.text('Aksesibilitas & Kenyamanan'), findsOneWidget);
    expect(find.text('Pengingat & Notifikasi'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Bantuan & Tentang'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Kategori & Data Transaksi'), findsOneWidget);
    expect(find.text('Keamanan, Backup & Sistem'), findsOneWidget);
    expect(find.text('Bantuan & Tentang'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byType(TextField),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextField), 'suara');
    await tester.pumpAndSettle();
    expect(find.text('Efek Suara & Haptic'), findsOneWidget);
    expect(find.text('Profil & Umum'), findsWidgets);
  });

  testWidgets('FeatureHubScreen filters by category and search query',
      (tester) async {
    await tester.pumpWidget(wrap(const FeatureHubScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Semua Fitur & Alat'), findsOneWidget);
    expect(find.text('Kartu & Dompet'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'arisan');
    await tester.pumpAndSettle();
    expect(find.text('Pelacak Arisan & Iuran'), findsOneWidget);
    expect(find.text('Kartu & Dompet'), findsNothing);
  });

  testWidgets('All 7 settings sub-screens render cleanly', (tester) async {
    final screens = <Widget>[
      const SettingsGeneralScreen(),
      const SettingsAppearanceScreen(),
      const SettingsAccessibilityScreen(),
      const SettingsRemindersScreen(),
      const SettingsDataScreen(),
      const SettingsSystemScreen(),
      const SettingsAboutScreen(),
    ];

    for (final screen in screens) {
      await tester.pumpWidget(wrap(screen));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
