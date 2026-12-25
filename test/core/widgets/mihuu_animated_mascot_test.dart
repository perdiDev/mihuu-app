import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mihuu/core/theme/mihuu_design_system.dart';
import 'package:mihuu/core/theme/mihuu_theme.dart';
import 'package:mihuu/core/theme/theme_preset.dart';
import 'package:mihuu/core/widgets/mihuu_animated_mascot.dart';
import 'package:mihuu/core/widgets/mihuu_ui.dart';

void main() {
  testWidgets('MihuuAnimatedMascot hides when character is none', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MihuuTheme.buildTheme(MihuuThemePreset.minimal),
        home: const Scaffold(
          body: MihuuAnimatedMascot(character: MihuuMascotCharacter.none),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byType(MihuuAnimatedMascot),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
  });

  testWidgets('renders all distinct cat and bear mascots and responds to tap', (
    tester,
  ) async {
    for (final entry in const [
      (MihuuThemePreset.mihuuPastel, MihuuMascotCharacter.pastelCat),
      (MihuuThemePreset.kucingMalam, MihuuMascotCharacter.moonCat),
      (MihuuThemePreset.kucingLucu, MihuuMascotCharacter.strawberryCat),
      (MihuuThemePreset.beruangMadu, MihuuMascotCharacter.bear),
    ]) {
      for (final pose in MihuuMascotPose.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: MihuuTheme.buildTheme(entry.$1),
            home: Scaffold(
              body: Center(
                child: MihuuAnimatedMascot(
                  character: entry.$2,
                  pose: pose,
                  size: 48,
                ),
              ),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 250));
        expect(find.byType(MihuuAnimatedMascot), findsOneWidget);
        await tester.tap(find.byType(MihuuAnimatedMascot));
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('MihuuBottomNav shows mascot only on mascot themes', (
    tester,
  ) async {
    final items = const [
      MihuuNavItem(
        icon: LucideIcons.home,
        activeIcon: LucideIcons.home,
        label: 'Beranda',
      ),
      MihuuNavItem(
        icon: LucideIcons.barChart3,
        activeIcon: LucideIcons.barChart3,
        label: 'Analitik',
      ),
      MihuuNavItem(
        icon: LucideIcons.settings,
        activeIcon: LucideIcons.settings,
        label: 'Pengaturan',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: MihuuTheme.buildTheme(MihuuThemePreset.minimal),
        home: Scaffold(
          bottomNavigationBar: MihuuBottomNav(
            currentIndex: 0,
            items: items,
            onTap: (_) {},
          ),
        ),
      ),
    );
    expect(find.byType(MihuuAnimatedMascot), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        theme: MihuuTheme.buildTheme(MihuuThemePreset.kucingLucu),
        home: Scaffold(
          bottomNavigationBar: MihuuBottomNav(
            currentIndex: 1,
            items: items,
            onTap: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.byType(MihuuAnimatedMascot), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
