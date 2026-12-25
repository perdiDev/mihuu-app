import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/services/app_icon_service.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/core/theme/mihuu_theme.dart';
import 'package:mihuu/core/theme/theme_preset.dart';
import 'package:mihuu/features/settings/presentation/screens/app_icon_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAppIconService extends AppIconService {
  String? lastIconKey;
  int callCount = 0;

  @override
  Future<bool> setIcon(String iconKey) async {
    lastIconKey = iconKey;
    callCount++;
    return true;
  }
}

void main() {
  testWidgets(
    'AppIconScreen shows confirmation dialog before changing icon and respects cancel',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'mihuu_app_icon_key': 'minimal',
      });
      final prefs = await SharedPreferences.getInstance();
      final fakeService = _FakeAppIconService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appIconServiceProvider.overrideWithValue(fakeService),
          ],
          child: MaterialApp(
            theme: MihuuTheme.buildTheme(MihuuThemePreset.minimal),
            home: const AppIconScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tapping the already-active icon does not open the dialog.
      await tester.tap(find.text('Mihuu Klasik'));
      await tester.pumpAndSettle();
      expect(find.text('Ganti Ikon Aplikasi?'), findsNothing);
      expect(fakeService.callCount, 0);

      // Tapping a different icon opens the confirmation dialog.
      await tester.tap(find.text('Kucing Bulan'));
      await tester.pumpAndSettle();
      expect(find.text('Ganti Ikon Aplikasi?'), findsOneWidget);
      expect(find.textContaining('ditutup dan dibuka kembali'), findsOneWidget);

      // Cancelling does not change the icon.
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(fakeService.callCount, 0);
      expect(prefs.getString('mihuu_app_icon_key'), 'minimal');

      // Confirming applies the icon change.
      await tester.tap(find.text('Kucing Bulan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ganti Ikon'));
      await tester.pumpAndSettle();
      expect(fakeService.callCount, 1);
      expect(fakeService.lastIconKey, 'night');
      expect(prefs.getString('mihuu_app_icon_key'), 'night');
      expect(tester.takeException(), isNull);
    },
  );
}
