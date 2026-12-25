import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/theme/app_theme_provider.dart';
import 'package:mihuu/core/theme/mihuu_design_system.dart';
import 'package:mihuu/core/theme/mihuu_theme.dart';
import 'package:mihuu/core/theme/theme_preset.dart';
import 'package:mihuu/core/widgets/mihuu_animated_mascot.dart';
import 'package:mihuu/features/dashboard/presentation/widgets/mihuu_cat_mascot.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'MihuuCatMascotButton renders themed mascot when theme has character',
    (tester) async {
      for (final entry in const [
        (MihuuThemePreset.mihuuPastel, MihuuMascotCharacter.pastelCat),
        (MihuuThemePreset.kucingMalam, MihuuMascotCharacter.moonCat),
        (MihuuThemePreset.kucingLucu, MihuuMascotCharacter.strawberryCat),
        (MihuuThemePreset.beruangMadu, MihuuMascotCharacter.bear),
      ]) {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: MihuuTheme.buildTheme(entry.$1),
              themeAnimationDuration: Duration.zero,
              home: const Scaffold(
                body: Center(child: MihuuCatMascotButton()),
              ),
            ),
          ),
        );

        final mascotFinder = find.byType(MihuuAnimatedMascot);
        expect(mascotFinder, findsOneWidget);
        expect(
          tester.widget<MihuuAnimatedMascot>(mascotFinder).character,
          entry.$2,
        );
        expect(find.byType(Image), findsNothing);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'MihuuCatMascotButton falls back to selected app icon when theme has no character',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'mihuu_app_icon_key': 'night',
      });
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            theme: MihuuTheme.buildTheme(MihuuThemePreset.minimal),
            home: const Scaffold(
              body: Center(child: MihuuCatMascotButton()),
            ),
          ),
        ),
      );

      expect(find.byType(MihuuAnimatedMascot), findsNothing);
      final imageFinder = find.byType(Image);
      expect(imageFinder, findsOneWidget);
      final image = tester.widget<Image>(imageFinder).image as AssetImage;
      expect(image.assetName, 'assets/images/icon_night.jpg');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'MihuuCatMascotButton falls back to default app icon when none is saved',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            theme: MihuuTheme.buildTheme(MihuuThemePreset.minimal),
            home: const Scaffold(
              body: Center(child: MihuuCatMascotButton()),
            ),
          ),
        ),
      );

      expect(find.byType(MihuuAnimatedMascot), findsNothing);
      final imageFinder = find.byType(Image);
      expect(imageFinder, findsOneWidget);
      final image = tester.widget<Image>(imageFinder).image as AssetImage;
      expect(image.assetName, 'assets/images/app_icon.jpg');
      expect(tester.takeException(), isNull);
    },
  );
}
