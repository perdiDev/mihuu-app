import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';
import '../../domain/entities/home_widget_config.dart';
import '../../domain/entities/shortcut_widget_config.dart';

IconData iconForShortcutKey(String iconKey) {
  return switch (iconKey) {
    'plus' => LucideIcons.plus,
    'camera' => LucideIcons.camera,
    'layers' => LucideIcons.layers,
    'inbox' => LucideIcons.inbox,
    'copy' => LucideIcons.copy,
    'cart' => LucideIcons.shoppingCart,
    'percent' => LucideIcons.percent,
    'tag' => LucideIcons.tag,
    'coins' => LucideIcons.coins,
    'clock' => LucideIcons.clock,
    'piggy' => LucideIcons.piggyBank,
    'repeat' => LucideIcons.repeat,
    'calendar' => LucideIcons.calendar,
    'check_square' => LucideIcons.squareCheck,
    'users' => LucideIcons.users,
    'shield' => LucideIcons.shield,
    'chart' => LucideIcons.chartNoAxesCombined,
    'trend' => LucideIcons.trendingUp,
    'sparkles' => LucideIcons.sparkles,
    'scale' => LucideIcons.scale,
    'compass' => LucideIcons.compass,
    'grid' => LucideIcons.layoutGrid,
    _ => LucideIcons.circleDot,
  };
}

class ShortcutWidgetLivePreview extends StatelessWidget {
  const ShortcutWidgetLivePreview({
    super.key,
    required this.shortcutConfig,
    required this.globalConfig,
    this.showFrame = true,
  });

  final ShortcutWidgetConfig shortcutConfig;
  final HomeWidgetConfig globalConfig;
  final bool showFrame;

  MihuuMascotCharacter _toMascot(HomeWidgetCharacter char) {
    return switch (char) {
      HomeWidgetCharacter.pastelCat => MihuuMascotCharacter.pastelCat,
      HomeWidgetCharacter.moonCat => MihuuMascotCharacter.moonCat,
      HomeWidgetCharacter.strawberryCat => MihuuMascotCharacter.strawberryCat,
      HomeWidgetCharacter.bear => MihuuMascotCharacter.bear,
    };
  }

  Color _softPillForeground(Color accent, Color cardBg) {
    if ((cardBg.computeLuminance() - accent.computeLuminance()).abs() < 0.25) {
      return cardBg.computeLuminance() > 0.5
          ? const Color(0xFF2A2426)
          : const Color(0xFFF5F5F7);
    }
    return accent;
  }

  bool _isLeft(HomeWidgetCharacterPosition pos) {
    return pos == HomeWidgetCharacterPosition.topLeft ||
        pos == HomeWidgetCharacterPosition.bottomLeft;
  }

  @override
  Widget build(BuildContext context) {
    final style = shortcutConfig.resolveStyle(globalConfig);
    final bgColor = Color(style.backgroundColorValue)
        .withValues(alpha: style.widgetOpacity);
    final textColor = Color(style.textColorValue);
    final accentColor = Color(style.accentColorValue);
    final iconColor = shortcutConfig.buttonStyle == ShortcutButtonStyle.transparent
        ? textColor
        : _softPillForeground(accentColor, bgColor);
    final fontFamily =
        style.fontFamilyName.isEmpty ? null : style.fontFamilyName;
    final items = shortcutConfig.resolvedItems;
    final isLeft = _isLeft(style.characterPosition);
    final kind = shortcutConfig.kind;

    final mascotWidget = style.characterEnabled
        ? Opacity(
            opacity: style.characterOpacity,
            child: SizedBox(
              width: kind == HomeShortcutWidgetKind.shoppingTools ? 28 : 34,
              height: kind == HomeShortcutWidgetKind.shoppingTools ? 26 : 30,
              child: MihuuAnimatedMascot(
                character: _toMascot(style.character),
                size: kind == HomeShortcutWidgetKind.shoppingTools ? 26 : 30,
              ),
            ),
          )
        : null;

    final cardWidth = switch (kind) {
      HomeShortcutWidgetKind.dailyActions => 316.0,
      HomeShortcutWidgetKind.shoppingTools => 176.0,
      HomeShortcutWidgetKind.walletGuard => 316.0,
      HomeShortcutWidgetKind.mihuuCorner => 188.0,
    };
    final cardHeight = switch (kind) {
      HomeShortcutWidgetKind.dailyActions => 76.0,
      HomeShortcutWidgetKind.shoppingTools => 168.0,
      HomeShortcutWidgetKind.walletGuard => 152.0,
      HomeShortcutWidgetKind.mihuuCorner => 242.0,
    };

    BoxDecoration slotDecoration() {
      final radius = (style.cornerRadius * 0.7).clamp(10.0, 20.0);
      return switch (shortcutConfig.buttonStyle) {
        ShortcutButtonStyle.softPill => BoxDecoration(
            color: accentColor.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.24),
              width: 1,
            ),
          ),
        ShortcutButtonStyle.outline => BoxDecoration(
            color: accentColor.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: textColor.withValues(alpha: 0.28),
              width: 1,
            ),
          ),
        ShortcutButtonStyle.transparent => BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
          ),
      };
    }

    Widget buildVerticalSlot(HomeShortcutItem item, {bool compact = false}) {
      return Expanded(
        child: Container(
          decoration: slotDecoration(),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                iconForShortcutKey(item.iconKey),
                size: compact ? 18 : 19,
                color: iconColor,
              ),
              if (shortcutConfig.showLabels) ...[
                const SizedBox(height: 2),
                Text(
                  item.shortLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: compact ? 9.5 : 10,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    Widget buildHorizontalSlot(HomeShortcutItem item) {
      return Expanded(
        child: Container(
          decoration: slotDecoration(),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Icon(
                iconForShortcutKey(item.iconKey),
                size: 18,
                color: iconColor,
              ),
              if (shortcutConfig.showLabels) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    Widget buildHeader() {
      if (!shortcutConfig.showHeader && mascotWidget == null) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            if (isLeft && mascotWidget != null) ...[
              mascotWidget,
              const SizedBox(width: 6),
            ],
            if (shortcutConfig.showHeader)
              Expanded(
                child: Text(
                  kind.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: kind == HomeShortcutWidgetKind.walletGuard
                        ? 13
                        : 11.5,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              )
            else
              const Spacer(),
            if (!isLeft && mascotWidget != null) ...[
              const SizedBox(width: 6),
              mascotWidget,
            ],
          ],
        ),
      );
    }

    Widget content;
    switch (kind) {
      case HomeShortcutWidgetKind.dailyActions:
        content = Row(
          children: [
            if (isLeft && mascotWidget != null) ...[
              mascotWidget,
              const SizedBox(width: 6),
            ],
            buildVerticalSlot(items[0], compact: true),
            const SizedBox(width: 5),
            buildVerticalSlot(items[1], compact: true),
            const SizedBox(width: 5),
            buildVerticalSlot(items[2], compact: true),
            const SizedBox(width: 5),
            buildVerticalSlot(items[3], compact: true),
            if (!isLeft && mascotWidget != null) ...[
              const SizedBox(width: 6),
              mascotWidget,
            ],
          ],
        );
      case HomeShortcutWidgetKind.shoppingTools:
        content = Column(
          children: [
            buildHeader(),
            Expanded(
              child: Row(
                children: [
                  buildVerticalSlot(items[0]),
                  const SizedBox(width: 6),
                  buildVerticalSlot(items[1]),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Row(
                children: [
                  buildVerticalSlot(items[2]),
                  const SizedBox(width: 6),
                  buildVerticalSlot(items[3]),
                ],
              ),
            ),
          ],
        );
      case HomeShortcutWidgetKind.walletGuard:
        content = Column(
          children: [
            buildHeader(),
            Expanded(
              child: Row(
                children: [
                  buildHorizontalSlot(items[0]),
                  const SizedBox(width: 6),
                  buildHorizontalSlot(items[1]),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Row(
                children: [
                  buildHorizontalSlot(items[2]),
                  const SizedBox(width: 6),
                  buildHorizontalSlot(items[3]),
                ],
              ),
            ),
          ],
        );
      case HomeShortcutWidgetKind.mihuuCorner:
        content = Column(
          children: [
            buildHeader(),
            buildHorizontalSlot(items[0]),
            const SizedBox(height: 6),
            buildHorizontalSlot(items[1]),
            const SizedBox(height: 6),
            buildHorizontalSlot(items[2]),
            const SizedBox(height: 6),
            buildHorizontalSlot(items[3]),
          ],
        );
    }

    final card = Container(
      width: cardWidth,
      height: cardHeight,
      padding: EdgeInsets.all(
        kind == HomeShortcutWidgetKind.dailyActions ? 8 : 11,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(style.cornerRadius),
        border: style.showBorder
            ? Border.all(
                color: textColor.withValues(alpha: 0.16),
                width: 1.2,
              )
            : null,
      ),
      child: content,
    );

    if (!showFrame) return card;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1F2436), Color(0xFF2D3550), Color(0xFF1A2A34)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            card,
            const SizedBox(height: 10),
            Text(
              '${kind.displayName} · ${kind.sizeLabel} · '
              '${shortcutConfig.useGlobalStyle ? 'Ikuti Gaya Global' : 'Gaya Khusus'}',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
