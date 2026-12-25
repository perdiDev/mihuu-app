import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme_state.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/mihuu_theme.dart';
import '../../../../core/theme/theme_preset.dart';
import '../../../../core/theme/widgets/mihuu_balance_frame.dart';
import '../../../../core/theme/widgets/mihuu_pattern_painter.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';

class ThemePreviewCard extends StatelessWidget {
  const ThemePreviewCard({
    super.key,
    required this.preset,
    required this.customization,
    required this.isActive,
    this.isSelected = false,
    this.isLarge = false,
    this.onTap,
    this.onTapAt,
  });

  final MihuuThemePreset preset;
  final ThemeCustomization customization;
  final bool isActive;
  final bool isSelected;
  final bool isLarge;
  final VoidCallback? onTap;
  final ValueChanged<Offset>? onTapAt;

  static const int _sampleBalance = 1250000;

  @override
  Widget build(BuildContext context) {
    final outerTheme = Theme.of(context);
    final outerScheme = outerTheme.colorScheme;
    final previewTheme = MihuuTheme.buildTheme(
      preset,
      customization: customization,
      brightness: outerTheme.brightness,
    );
    final previewDs = previewTheme.extension<MihuuDesignSystem>()!;
    final isHighlighted = isSelected || isActive;

    return Theme(
      data: previewTheme,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTapUp: onTapAt != null
            ? (details) => onTapAt!(details.globalPosition)
            : null,
        child: MihuuPressable(
          onTap: onTapAt != null ? null : onTap,
          pressedScale: 0.975,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: previewTheme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(isLarge ? 22 : 18),
              border: Border.all(
                color: isHighlighted
                    ? outerScheme.primary
                    : previewDs.cardBorder.withValues(alpha: 0.9),
                width: isHighlighted ? 2.2 : 1.1,
              ),
              boxShadow: isLarge
                  ? previewDs.cardShadows
                  : [
                      BoxShadow(
                        color: previewDs.shadowColor.withValues(alpha: 0.14),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(isLarge ? 20 : 16),
              child: Stack(
                children: [
                  if (previewDs.backgroundPattern !=
                      MihuuBackgroundPattern.none)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: MihuuPatternPainter(
                              pattern: previewDs.backgroundPattern,
                              color: previewDs.patternColor,
                              accentColor: previewDs.decorationPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      isLarge ? 14 : 8,
                      isLarge ? 14 : 8,
                      isLarge ? 14 : 8,
                      isLarge ? 14 : 10,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _MiniBalanceSection(
                          isLarge: isLarge,
                          sampleBalance: _sampleBalance,
                        ),
                        SizedBox(height: isLarge ? 12 : 8),
                        _MiniActionRow(isLarge: isLarge),
                        SizedBox(height: isLarge ? 12 : 8),
                        _PreviewFooter(
                          preset: preset,
                          isActive: isActive,
                          hasCustomColors: !customization.isEmpty,
                          isLarge: isLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniBalanceSection extends ConsumerWidget {
  const _MiniBalanceSection({
    required this.isLarge,
    required this.sampleBalance,
  });

  final bool isLarge;
  final int sampleBalance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);

    return MihuuBalanceFrame(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 14 : 9,
        vertical: isLarge ? 12 : 7,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            s.dashboardBalanceThisMonth,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (isLarge ? textTheme.labelMedium : textTheme.labelSmall)
                ?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: isLarge ? 11.5 : 8.5,
                  fontWeight: FontWeight.w500,
                ),
          ),
          SizedBox(height: isLarge ? 3 : 1),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.format(sampleBalance),
              maxLines: 1,
              style: (isLarge ? textTheme.headlineSmall : textTheme.titleSmall)
                  ?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w800,
                    fontSize: isLarge ? 22 : 12.5,
                    letterSpacing: -0.3,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniActionRow extends StatelessWidget {
  const _MiniActionRow({required this.isLarge});

  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);

    return Row(
      children: [
        Expanded(
          child: Container(
            height: isLarge ? 34 : 22,
            padding: EdgeInsets.symmetric(horizontal: isLarge ? 10 : 6),
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(ds.buttonRadius),
              border: Border.all(
                color: ds.shadowStyle == MihuuShadowStyle.hardOffset
                    ? ds.cardBorder
                    : colorScheme.primary,
                width: ds.shadowStyle == MihuuShadowStyle.hardOffset ? 1.5 : 0,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              isLarge ? 'Catat Manual' : 'Catat',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ds.onPrimarySafe,
                fontSize: isLarge ? 12 : 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SizedBox(width: isLarge ? 8 : 5),
        Container(
          width: isLarge ? 40 : 24,
          height: isLarge ? 34 : 22,
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: BorderRadius.circular(ds.buttonRadius),
            border: Border.all(color: ds.cardBorder, width: 1),
          ),
          child: Icon(
            LucideIcons.scanLine,
            size: isLarge ? 17 : 12,
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _PreviewFooter extends StatelessWidget {
  const _PreviewFooter({
    required this.preset,
    required this.isActive,
    required this.hasCustomColors,
    required this.isLarge,
  });

  final MihuuThemePreset preset;
  final bool isActive;
  final bool hasCustomColors;
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (ds.mascotCharacter != MihuuMascotCharacter.none) ...[
          MihuuAnimatedMascot(
            character: ds.mascotCharacter,
            pose: MihuuMascotPose.miniBadge,
            size: isLarge ? 26 : 20,
            animate: false,
            interactive: false,
          ),
          SizedBox(width: isLarge ? 6 : 4),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                preset.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (isLarge ? textTheme.titleSmall : textTheme.labelMedium)
                    ?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                      fontSize: isLarge ? 14 : 11,
                    ),
              ),
              if (isLarge)
                Text(
                  preset.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 11.5,
                  ),
                ),
            ],
          ),
        ),
        if (isActive) ...[
          const SizedBox(width: 4),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isLarge ? 10 : 6,
              vertical: isLarge ? 4 : 2,
            ),
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Dipakai',
              style: TextStyle(
                color: ds.onPrimarySafe,
                fontSize: isLarge ? 11 : 8.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ] else if (hasCustomColors) ...[
          const SizedBox(width: 4),
          Icon(
            LucideIcons.palette,
            size: isLarge ? 16 : 12,
            color: colorScheme.primary,
          ),
        ],
      ],
    );
  }
}
