import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/theme/currency_formatter.dart';
import '../../../../../core/widgets/mihuu_ui.dart';
import '../../../domain/entities/monthly_wrapped_data.dart';
import 'wrapped_decorations.dart';
import 'wrapped_scrapbook_theme.dart';

/// Slide 1: Monthly balance (Mint when positive, Peach "Tekor tipis" when minus).
class WrappedBalanceSlide extends StatelessWidget {
  const WrappedBalanceSlide({
    super.key,
    required this.s,
    required this.wrapped,
    required this.isActive,
  });

  final AppStrings s;
  final MonthlyWrappedData wrapped;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPositive = wrapped.netSaved >= 0;
    final bg = isPositive ? WrappedPalette.mintBg : WrappedPalette.peachBg;
    final titleColor =
        isPositive ? WrappedPalette.mintTitle : WrappedPalette.peachTitle;

    return _ScrapbookCardShell(
      background: bg,
      accent: titleColor,
      decorations: [
        Positioned(
          top: -6,
          left: 28,
          child: WashiTape(color: Colors.white, angle: -0.09),
        ),
        Positioned(
          top: 22,
          right: 22,
          child: SparkleSticker(color: titleColor, size: 22),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotSize = (constraints.maxHeight * 0.36).clamp(112.0, 168.0);
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                s.wrappedTabSavings.toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: titleColor,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 18),
              MihuuPoseSlot(
                accent: titleColor,
                size: slotSize,
                isActive: isActive,
                assetName: isPositive
                    ? 'mihuu_hug_piggybank.png'
                    : 'mihuu_peek_wallet.png',
                poseLabel: isPositive ? 'Peluk celengan' : 'Intip dompet',
              ),
              const SizedBox(height: 22),
              if (!isPositive) ...[
                Text(
                  s.wrappedSavingsNegTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              FittedBox(
                fit: BoxFit.scaleDown,
                child: CountUpAmountText(
                  target: wrapped.netSaved,
                  formatter: CurrencyFormatter.format,
                  isActive: isActive,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 38,
                    letterSpacing: -1.0,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  isPositive
                      ? s.wrappedSavingsPosSub(
                          CurrencyFormatter.format(wrapped.totalIncome),
                          CurrencyFormatter.format(wrapped.totalExpense),
                        )
                      : s.wrappedSavingsNegSub,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: WrappedPalette.bodyInk,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isPositive ? 'lumayan banget nih~' : 'pelan-pelan ya, kita coba lagi',
                style: WrappedPalette.handwritten(
                  color: titleColor,
                  fontSize: 19,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Slide 2: Top spending category (Peach).
class WrappedTopCategorySlide extends StatelessWidget {
  const WrappedTopCategorySlide({
    super.key,
    required this.s,
    required this.wrapped,
    required this.isActive,
  });

  final AppStrings s;
  final MonthlyWrappedData wrapped;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasData = wrapped.topCategoryAmount > 0 && wrapped.totalExpense > 0;
    final sharePercent = hasData
        ? ((wrapped.topCategoryAmount * 100) / wrapped.totalExpense)
            .round()
            .clamp(1, 100)
        : 0;
    final catIcon = WrappedPalette.iconForCategory(wrapped.topCategoryName);

    return _ScrapbookCardShell(
      background: WrappedPalette.peachBg,
      accent: WrappedPalette.peachTitle,
      decorations: [
        const Positioned(
          top: -6,
          right: 32,
          child: WashiTape(color: Colors.white, angle: 0.08),
        ),
        const Positioned(
          bottom: 22,
          left: 22,
          child: SparkleSticker(color: WrappedPalette.peachTitle, size: 20),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotSize = (constraints.maxHeight * 0.36).clamp(112.0, 168.0);
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                s.wrappedTopCatEyebrow.toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: WrappedPalette.peachTitle,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 16),
              MihuuPoseSlot(
                accent: WrappedPalette.peachTitle,
                size: slotSize,
                isActive: isActive,
                assetName: 'mihuu_crown.png',
                poseLabel: 'Mihuu bermahkota',
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: WrappedPalette.peachTitle.withValues(alpha: 0.22),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(catIcon, size: 17, color: WrappedPalette.peachTitle),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        wrapped.topCategoryName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: WrappedPalette.peachTitle,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (hasData) ...[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: CountUpAmountText(
                    target: wrapped.topCategoryAmount,
                    formatter: CurrencyFormatter.format,
                    isActive: isActive,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: WrappedPalette.peachTitle,
                      fontWeight: FontWeight.w900,
                      fontSize: 34,
                      letterSpacing: -0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  s.wrappedTopCatShare(sharePercent),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: WrappedPalette.bodyInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.wrappedTopCatSub(
                    CurrencyFormatter.format(wrapped.topCategoryAmount),
                    wrapped.monthLabel,
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: WrappedPalette.bodyInk,
                    height: 1.45,
                  ),
                ),
              ] else ...[
                Text(
                  s.wrappedTopCatEmpty,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: WrappedPalette.bodyInk,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Slide 3: Impulse spending ("Lapar Mata", Rose).
class WrappedImpulseSlide extends StatelessWidget {
  const WrappedImpulseSlide({
    super.key,
    required this.s,
    required this.wrapped,
    required this.isActive,
  });

  final AppStrings s;
  final MonthlyWrappedData wrapped;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isClean = wrapped.impulsiveCount == 0;

    return _ScrapbookCardShell(
      background: WrappedPalette.roseBg,
      accent: WrappedPalette.roseTitle,
      decorations: [
        const Positioned(
          top: -6,
          left: 0,
          right: 0,
          child: Center(
            child: WashiTape(color: Colors.white, angle: 0.03),
          ),
        ),
        const Positioned(
          top: 26,
          right: 24,
          child: SparkleSticker(color: WrappedPalette.roseTitle, size: 22),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotSize = (constraints.maxHeight * 0.36).clamp(112.0, 168.0);
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                s.wrappedImpulsiveEyebrow.toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: WrappedPalette.roseTitle,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 18),
              MihuuPoseSlot(
                accent: WrappedPalette.roseTitle,
                size: slotSize,
                isActive: isActive,
                assetName: isClean ? 'mihuu_medal.png' : 'mihuu_glance_snack.png',
                poseLabel: isClean ? 'Pakai medali' : 'Lirik camilan',
              ),
              const SizedBox(height: 22),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  isClean
                      ? s.wrappedImpulsiveZeroTitle
                      : s.wrappedImpulsiveValue(wrapped.impulsiveCount),
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: WrappedPalette.roseTitle,
                    fontWeight: FontWeight.w900,
                    fontSize: 32,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isClean
                    ? s.wrappedImpulsiveEmpty
                    : s.wrappedImpulsiveSub(
                        CurrencyFormatter.format(wrapped.impulsiveAmount),
                      ),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: WrappedPalette.bodyInk,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isClean ? 'hebat tahan godaan!' : 'sesekali self-reward boleh kok',
                style: WrappedPalette.handwritten(
                  color: WrappedPalette.roseTitle,
                  fontSize: 19,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Slide 4: Letter from Mihuu with user's nickname (Lilac).
class WrappedLetterSlide extends StatelessWidget {
  const WrappedLetterSlide({
    super.key,
    required this.s,
    required this.wrapped,
    required this.nickname,
    required this.isActive,
  });

  final AppStrings s;
  final MonthlyWrappedData wrapped;
  final String nickname;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName = nickname.trim().isEmpty ? 'kamu' : nickname.trim();

    return _ScrapbookCardShell(
      background: WrappedPalette.lilacBg,
      accent: WrappedPalette.lilacTitle,
      decorations: [
        const Positioned(
          top: -6,
          left: 30,
          child: WashiTape(color: Colors.white, angle: -0.06),
        ),
        const Positioned(
          bottom: 20,
          right: 22,
          child: SparkleSticker(color: WrappedPalette.lilacTitle, size: 20),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotSize = (constraints.maxHeight * 0.28).clamp(92.0, 134.0);
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                s.wrappedNoteEyebrow.toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: WrappedPalette.lilacTitle,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 14),
              MihuuPoseSlot(
                accent: WrappedPalette.lilacTitle,
                size: slotSize,
                isActive: isActive,
                assetName: 'mihuu_letter.png',
                poseLabel: 'Bawa surat',
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                decoration: BoxDecoration(
                  color: WrappedPalette.softSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: WrappedPalette.lilacTitle.withValues(alpha: 0.18),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.wrappedLetterSalutation(displayName),
                      style: WrappedPalette.handwritten(
                        color: WrappedPalette.lilacTitle,
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      wrapped.appreciationMessage,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: WrappedPalette.bodyInk,
                        height: 1.55,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        s.wrappedLetterSignOff,
                        style: WrappedPalette.handwritten(
                          color: WrappedPalette.lilacTitle,
                          fontSize: 19,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                s.wrappedNoteValue(wrapped.totalTransactions),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: WrappedPalette.lilacTitle,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Slide 5: 9:16 shareable collage with 2x2 sticker stats.
/// Buttons and hide-amounts toggle live outside [RepaintBoundary] so the
/// exported PNG matches the card cleanly.
class WrappedShareableRecapSlide extends StatelessWidget {
  const WrappedShareableRecapSlide({
    super.key,
    required this.boundaryKey,
    required this.s,
    required this.wrapped,
    required this.streakDays,
    required this.hideAmounts,
    required this.exporting,
    required this.isActive,
    required this.onToggleHide,
    required this.onSaveImage,
    required this.onShareText,
  });

  final GlobalKey boundaryKey;
  final AppStrings s;
  final MonthlyWrappedData wrapped;
  final int streakDays;
  final bool hideAmounts;
  final bool exporting;
  final bool isActive;
  final VoidCallback onToggleHide;
  final VoidCallback onSaveImage;
  final VoidCallback onShareText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final balanceText =
        hideAmounts ? s.wrappedHidden : CurrencyFormatter.format(wrapped.netSaved);

    return Column(
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: RepaintBoundary(
                key: boundaryKey,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                  decoration: BoxDecoration(
                    color: WrappedPalette.pageBg,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: WrappedPalette.roseTitle.withValues(alpha: 0.22),
                      width: 1.5,
                    ),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Positioned(
                        top: -28,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: WashiTape(
                            color: WrappedPalette.roseBg,
                            width: 72,
                            height: 18,
                            angle: -0.04,
                          ),
                        ),
                      ),
                      const Positioned(
                        top: 2,
                        right: 0,
                        child: SparkleSticker(
                          color: WrappedPalette.roseTitle,
                          size: 18,
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              Text(
                                s.wrappedRecapHeader(wrapped.monthLabel),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: WrappedPalette.roseTitle,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 10),
                              MihuuPoseSlot(
                                accent: WrappedPalette.roseTitle,
                                size: 78,
                                isActive: isActive,
                                assetName: 'mihuu_recap_mini.png',
                                poseLabel: 'Mihuu',
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _StickerStatTile(
                                      background: WrappedPalette.peachBg,
                                      accent: WrappedPalette.peachTitle,
                                      icon: LucideIcons.flame,
                                      label: s.wrappedStatStreak,
                                      value: s.wrappedDays(streakDays),
                                      angle: -0.025,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _StickerStatTile(
                                      background: WrappedPalette.mintBg,
                                      accent: WrappedPalette.mintTitle,
                                      icon: LucideIcons.leaf,
                                      label: s.wrappedStatNoSpend,
                                      value: s.wrappedDays(wrapped.noSpendDays),
                                      angle: 0.02,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: _StickerStatTile(
                                      background: WrappedPalette.lilacBg,
                                      accent: WrappedPalette.lilacTitle,
                                      icon: LucideIcons.trophy,
                                      label: s.wrappedStatTopCat,
                                      value: wrapped.topCategoryName,
                                      angle: 0.02,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _StickerStatTile(
                                      background: WrappedPalette.roseBg,
                                      accent: WrappedPalette.roseTitle,
                                      icon: LucideIcons.wallet,
                                      label: s.wrappedStatNetSaved,
                                      value: balanceText,
                                      angle: -0.025,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                'scrapbook bulan ini',
                                style: WrappedPalette.handwritten(
                                  color: WrappedPalette.roseTitle,
                                  fontSize: 17,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.wrappedFooter,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: WrappedPalette.bodyInk
                                      .withValues(alpha: 0.72),
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onToggleHide,
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: WrappedPalette.bodyInk.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  hideAmounts ? LucideIcons.eyeOff : LucideIcons.eye,
                  size: 18,
                  color: WrappedPalette.bodyInk,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.wrappedHideAmounts,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: WrappedPalette.bodyInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _MiniToggleSwitch(value: hideAmounts),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: MihuuButton(
                label: exporting ? s.wrappedSaving : s.wrappedSavePng,
                icon: LucideIcons.download,
                height: 44,
                onPressed: exporting ? null : onSaveImage,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MihuuButton(
                label: s.wrappedShare,
                icon: LucideIcons.share2,
                variant: MihuuButtonVariant.secondary,
                height: 44,
                onPressed: onShareText,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StickerStatTile extends StatelessWidget {
  const _StickerStatTile({
    required this.background,
    required this.accent,
    required this.icon,
    required this.label,
    required this.value,
    this.angle = 0,
  });

  final Color background;
  final Color accent;
  final IconData icon;
  final String label;
  final String value;
  final double angle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Transform.rotate(
      angle: angle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: accent),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
                fontSize: 10.5,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: WrappedPalette.bodyInk,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniToggleSwitch extends StatelessWidget {
  const _MiniToggleSwitch({required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 40,
      height: 24,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: value
            ? WrappedPalette.roseTitle
            : WrappedPalette.bodyInk.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 180),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _ScrapbookCardShell extends StatelessWidget {
  const _ScrapbookCardShell({
    required this.background,
    required this.accent,
    required this.child,
    this.decorations = const [],
  });

  final Color background;
  final Color accent;
  final Widget child;
  final List<Widget> decorations;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: accent.withValues(alpha: 0.18),
              width: 1.5,
            ),
          ),
          child: child,
        ),
        ...decorations,
      ],
    );
  }
}
