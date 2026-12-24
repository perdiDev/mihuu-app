import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_error_state.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/entities/monthly_wrapped_data.dart';

class MihuuWrappedScreen extends ConsumerStatefulWidget {
  const MihuuWrappedScreen({super.key});

  @override
  ConsumerState<MihuuWrappedScreen> createState() => _MihuuWrappedScreenState();
}

class _MihuuWrappedScreenState extends ConsumerState<MihuuWrappedScreen> {
  static const _shareChannel = MethodChannel('com.perdi.mihuu/share');
  final PageController _pageController = PageController();
  final GlobalKey _cardBoundaryKey = GlobalKey();
  int _pageIndex = 0;
  bool _hideAmounts = true;
  bool _exporting = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _exportCardPng(AppStrings s) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final boundary = _cardBoundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'mihuu_rekap_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      if (mounted) {
        showMihuuToast(context, s.wrappedSavedPng(fileName));
      }
    } on Exception catch (_) {
      if (mounted) {
        showMihuuToast(context, s.wrappedSaveFailed);
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _shareSummaryText({
    required AppStrings s,
    required MonthlyWrappedData wrapped,
    required int streakDays,
  }) async {
    final text = s.wrappedShareText(
      monthLabel: wrapped.monthLabel,
      streakDays: streakDays,
      noSpendDays: wrapped.noSpendDays,
      topCategoryName: wrapped.topCategoryName,
      hideAmounts: _hideAmounts,
      formattedNetSaved: CurrencyFormatter.format(wrapped.netSaved),
    );
    try {
      await _shareChannel.invokeMethod<bool>('shareText', {'text': text});
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) {
        showMihuuToast(context, s.wrappedCopied);
      }
    } on PlatformException {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) {
        showMihuuToast(context, s.wrappedCopied);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    final profile = ref.watch(userProfileProvider);
    final s = AppStrings.of(profile.language);
    final monthFormat = DateFormat('MMMM yyyy', profile.language.localeCode);
    final monthLabel = monthFormat.format(selectedMonth);
    final streakAsync = ref.watch(streakBadgeSummaryProvider);
    final streakDays = streakAsync.asData?.value.currentStreak ?? 0;
    final txAsync = ref.watch(
      monthlyTransactionsProvider(
        year: selectedMonth.year,
        month: selectedMonth.month,
      ),
    );
    final theme = Theme.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: 'Mihuu Wrapped',
            subtitle: s.wrappedSubtitle(monthLabel),
            showBack: true,
          ),
          Expanded(
            child: txAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (error, stackTrace) => MihuuErrorState(
                message: s.wrappedLoadError,
                error: error,
                stackTrace: stackTrace,
                contextLabel: 'while loading monthly wrapped',
                onRetry: () {
                  ref.invalidate(
                    monthlyTransactionsProvider(
                      year: selectedMonth.year,
                      month: selectedMonth.month,
                    ),
                  );
                },
              ),
              data: (transactions) {
                final wrapped = buildMonthlyWrapped(
                  monthLabel: monthLabel,
                  transactions: transactions,
                  nickname: profile.nickname,
                  isEn: profile.language == AppLanguage.en,
                );
                final cards = <Widget>[
                  _WrappedSlideCard(
                    background: const Color(0xFFDDF3E6),
                    accent: const Color(0xFF1F6F4F),
                    icon: LucideIcons.coins,
                    eyebrow: s.wrappedTabSavings,
                    bigValue: CurrencyFormatter.format(wrapped.netSaved),
                    subtitle: wrapped.netSaved >= 0
                        ? s.wrappedSavingsPosSub(
                            CurrencyFormatter.format(wrapped.totalIncome),
                            CurrencyFormatter.format(wrapped.totalExpense),
                          )
                        : s.wrappedSavingsNegSub,
                  ),
                  _WrappedSlideCard(
                    background: const Color(0xFFFDE8D4),
                    accent: const Color(0xFFA0531A),
                    icon: LucideIcons.trophy,
                    eyebrow: s.wrappedTopCatEyebrow,
                    bigValue: wrapped.topCategoryName,
                    subtitle: wrapped.topCategoryAmount > 0
                        ? s.wrappedTopCatSub(
                            CurrencyFormatter.format(wrapped.topCategoryAmount),
                            monthLabel,
                          )
                        : s.wrappedTopCatEmpty,
                  ),
                  _WrappedSlideCard(
                    background: const Color(0xFFFCE2EB),
                    accent: const Color(0xFF9F1239),
                    icon: LucideIcons.cookie,
                    eyebrow: s.wrappedImpulsiveEyebrow,
                    bigValue: s.wrappedImpulsiveValue(wrapped.impulsiveCount),
                    subtitle: wrapped.impulsiveCount > 0
                        ? s.wrappedImpulsiveSub(
                            CurrencyFormatter.format(wrapped.impulsiveAmount),
                          )
                        : s.wrappedImpulsiveEmpty,
                  ),
                  _WrappedSlideCard(
                    background: const Color(0xFFE6E1F9),
                    accent: const Color(0xFF4F3B8F),
                    icon: LucideIcons.heart,
                    eyebrow: s.wrappedNoteEyebrow,
                    bigValue: s.wrappedNoteValue(wrapped.totalTransactions),
                    subtitle: wrapped.appreciationMessage,
                  ),
                  _ShareableRecapSlide(
                    boundaryKey: _cardBoundaryKey,
                    s: s,
                    wrapped: wrapped,
                    streakDays: streakDays,
                    hideAmounts: _hideAmounts,
                    exporting: _exporting,
                    onToggleHide: () =>
                        setState(() => _hideAmounts = !_hideAmounts),
                    onSaveImage: () => _exportCardPng(s),
                    onShareText: () => _shareSummaryText(
                      s: s,
                      wrapped: wrapped,
                      streakDays: streakDays,
                    ),
                  ),
                ];

                return Column(
                  children: [
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: cards.length,
                        onPageChanged: (i) => setState(() => _pageIndex = i),
                        itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                          child: cards[index],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < cards.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              height: 8,
                              width: _pageIndex == i ? 24 : 8,
                              decoration: BoxDecoration(
                                color: _pageIndex == i
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface
                                        .withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareableRecapSlide extends StatelessWidget {
  const _ShareableRecapSlide({
    required this.boundaryKey,
    required this.s,
    required this.wrapped,
    required this.streakDays,
    required this.hideAmounts,
    required this.exporting,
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
  final VoidCallback onToggleHide;
  final VoidCallback onSaveImage;
  final VoidCallback onShareText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: RepaintBoundary(
            key: boundaryKey,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFF0F5), Color(0xFFEAF6F0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: const Color(0xFFE5A4B8).withValues(alpha: 0.45),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.cat,
                        size: 22,
                        color: Color(0xFF9F4A65),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        s.wrappedRecapHeader(wrapped.monthLabel),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF9F4A65),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _RecapStatRow(
                    icon: LucideIcons.flame,
                    color: const Color(0xFFD9822B),
                    label: s.wrappedStatStreak,
                    value: s.wrappedDays(streakDays),
                  ),
                  const SizedBox(height: 12),
                  _RecapStatRow(
                    icon: LucideIcons.leaf,
                    color: const Color(0xFF2E7D5B),
                    label: s.wrappedStatNoSpend,
                    value: s.wrappedDays(wrapped.noSpendDays),
                  ),
                  const SizedBox(height: 12),
                  _RecapStatRow(
                    icon: LucideIcons.trophy,
                    color: const Color(0xFF7B5EA7),
                    label: s.wrappedStatTopCat,
                    value: wrapped.topCategoryName,
                  ),
                  const SizedBox(height: 12),
                  _RecapStatRow(
                    icon: LucideIcons.wallet,
                    color: const Color(0xFF9F4A65),
                    label: s.wrappedStatNetSaved,
                    value: hideAmounts
                        ? s.wrappedHidden
                        : CurrencyFormatter.format(wrapped.netSaved),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.wrappedFooter,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF5F5B66),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            MihuuChip(
              label: hideAmounts ? s.wrappedHideAmounts : s.wrappedShowAmounts,
              icon: hideAmounts ? LucideIcons.eyeOff : LucideIcons.eye,
              selected: hideAmounts,
              onTap: onToggleHide,
            ),
          ],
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
            const SizedBox(width: 8),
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

class _RecapStatRow extends StatelessWidget {
  const _RecapStatRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: const Color(0xFF5A5660),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              color: const Color(0xFF2B2B2E),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _WrappedSlideCard extends StatelessWidget {
  const _WrappedSlideCard({
    required this.background,
    required this.accent,
    required this.icon,
    required this.eyebrow,
    required this.bigValue,
    required this.subtitle,
  });

  final Color background;
  final Color accent;
  final IconData icon;
  final String eyebrow;
  final String bigValue;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: accent.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, size: 30, color: accent),
          ),
          const SizedBox(height: 26),
          Text(
            eyebrow.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: accent.withValues(alpha: 0.85),
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            bigValue,
            style: theme.textTheme.headlineLarge?.copyWith(
              color: accent,
              fontWeight: FontWeight.w900,
              fontSize: 32,
              letterSpacing: -0.8,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            subtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: const Color(0xFF2B2B2E),
              height: 1.55,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
