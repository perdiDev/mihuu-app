import 'package:flutter_test/flutter_test.dart';
import 'package:mihuu/features/home_widget/domain/entities/home_widget_config.dart';
import 'package:mihuu/features/home_widget/domain/entities/shortcut_widget_config.dart';

void main() {
  group('ShortcutWidgetConfig', () {
    test('defaults match the 4 distinct widget kinds and 4 valid slots', () {
      final all = AllShortcutWidgetsConfig.defaults();
      for (final kind in HomeShortcutWidgetKind.values) {
        final cfg = all.forKind(kind);
        expect(cfg.useGlobalStyle, isTrue);
        expect(cfg.slotIds.length, 4);
        expect(cfg.resolvedItems.length, 4);
      }
      expect(
        all.forKind(HomeShortcutWidgetKind.dailyActions).showHeader,
        isFalse,
      );
      expect(
        all.forKind(HomeShortcutWidgetKind.walletGuard).showHeader,
        isTrue,
      );
    });

    test('resolveStyle returns global when useGlobalStyle is true and custom when false', () {
      const global = HomeWidgetConfig(
        backgroundColorValue: 0xFF111111,
        character: HomeWidgetCharacter.moonCat,
      );
      const custom = HomeWidgetConfig(
        backgroundColorValue: 0xFFFFFFFF,
        character: HomeWidgetCharacter.bear,
      );
      final base = ShortcutWidgetConfig.defaults(
        HomeShortcutWidgetKind.shoppingTools,
      ).copyWith(customStyle: custom);

      expect(base.resolveStyle(global).backgroundColorValue, 0xFF111111);
      expect(base.resolveStyle(global).character, HomeWidgetCharacter.moonCat);

      final overridden = base.copyWith(useGlobalStyle: false);
      expect(overridden.resolveStyle(global).backgroundColorValue, 0xFFFFFFFF);
      expect(overridden.resolveStyle(global).character, HomeWidgetCharacter.bear);
    });

    test('JSON round-trip preserves all shortcut widget settings', () {
      final original = AllShortcutWidgetsConfig.defaults().withUpdated(
        ShortcutWidgetConfig.defaults(HomeShortcutWidgetKind.mihuuCorner)
            .copyWith(
              useGlobalStyle: false,
              showHeader: false,
              showLabels: false,
              buttonStyle: ShortcutButtonStyle.outline,
              customStyle: const HomeWidgetConfig(
                character: HomeWidgetCharacter.strawberryCat,
                characterPosition: HomeWidgetCharacterPosition.topLeft,
                cornerRadius: 28,
              ),
            )
            .withSlot(0, 'arisan')
            .withSlot(3, 'warranty'),
      );

      final restored = AllShortcutWidgetsConfig.fromJson(original.toJson());
      final corner = restored.forKind(HomeShortcutWidgetKind.mihuuCorner);
      expect(corner.useGlobalStyle, isFalse);
      expect(corner.showHeader, isFalse);
      expect(corner.showLabels, isFalse);
      expect(corner.buttonStyle, ShortcutButtonStyle.outline);
      expect(corner.slotIds[0], 'arisan');
      expect(corner.slotIds[3], 'warranty');
      expect(
        corner.customStyle.character,
        HomeWidgetCharacter.strawberryCat,
      );
      expect(
        corner.customStyle.characterPosition,
        HomeWidgetCharacterPosition.topLeft,
      );
    });
  });
}
