import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/widgets/mihuu_error_state.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../weekly_report/presentation/providers/weekly_report_reminder_provider.dart';
import '../../domain/entities/monthly_wrapped_data.dart';
import '../widgets/wrapped/wrapped_decorations.dart';
import '../widgets/wrapped/wrapped_scrapbook_theme.dart';
import '../widgets/wrapped/wrapped_slides.dart';

class MihuuWrappedScreen extends ConsumerStatefulWidget {
  const MihuuWrappedScreen({
    super.key,
    this.targetMonth,
  });

  /// Optional month to display when opened from the report notification list.
  final DateTime? targetMonth;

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
  String? _archivedWrappedKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final selectedMonth =
          widget.targetMonth ?? ref.read(selectedMonthProvider) ?? DateTime.now();
      final key =
          formatMonthlyWrappedKey(selectedMonth.year, selectedMonth.month);
      if (_archivedWrappedKey == key) return;
      _archivedWrappedKey = key;
      ref
          .read(weeklyReportReminderProvider.notifier)
          .markMonthlyWrappedSeen(key);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    final target = index.clamp(0, 4);
    if (target == _pageIndex) return;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _pageController.jumpToPage(target);
    } else {
      _pageController.animateToPage(
        target,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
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

  Color _accentForPage(int index, MonthlyWrappedData wrapped) {
    return switch (index) {
      0 => wrapped.netSaved >= 0
          ? WrappedPalette.mintTitle
          : WrappedPalette.peachTitle,
      1 => WrappedPalette.peachTitle,
      2 => WrappedPalette.roseTitle,
      3 => WrappedPalette.lilacTitle,
      _ => WrappedPalette.roseTitle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final selectedMonth =
        widget.targetMonth ?? ref.watch(selectedMonthProvider) ?? DateTime.now();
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

    return Scaffold(
      backgroundColor: WrappedPalette.pageBg,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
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
                        year: selectedMonth.year,
                        month: selectedMonth.month,
                        nickname: profile.nickname,
                        isEn: profile.language == AppLanguage.en,
                      );
                      final slides = <Widget>[
                        WrappedBalanceSlide(
                          s: s,
                          wrapped: wrapped,
                          isActive: _pageIndex == 0,
                        ),
                        WrappedTopCategorySlide(
                          s: s,
                          wrapped: wrapped,
                          isActive: _pageIndex == 1,
                        ),
                        WrappedImpulseSlide(
                          s: s,
                          wrapped: wrapped,
                          isActive: _pageIndex == 2,
                        ),
                        WrappedLetterSlide(
                          s: s,
                          wrapped: wrapped,
                          nickname: profile.nickname,
                          isActive: _pageIndex == 3,
                        ),
                        WrappedShareableRecapSlide(
                          boundaryKey: _cardBoundaryKey,
                          s: s,
                          wrapped: wrapped,
                          streakDays: streakDays,
                          hideAmounts: _hideAmounts,
                          exporting: _exporting,
                          isActive: _pageIndex == 4,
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
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                            child: WrappedStoryProgressBar(
                              count: slides.length,
                              currentIndex: _pageIndex,
                              activeColor: _accentForPage(_pageIndex, wrapped),
                              onTapSegment: _goToPage,
                            ),
                          ),
                          Expanded(
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: slides.length,
                              onPageChanged: (i) =>
                                  setState(() => _pageIndex = i),
                              itemBuilder: (context, index) {
                                final content = Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 12, 20, 24),
                                  child: slides[index],
                                );
                                if (index == slides.length - 1) {
                                  return content;
                                }
                                return GestureDetector(
                                  behavior: HitTestBehavior.translucent,
                                  onTapUp: (details) {
                                    final width =
                                        MediaQuery.sizeOf(context).width;
                                    if (details.globalPosition.dx <
                                        width * 0.3) {
                                      _goToPage(_pageIndex - 1);
                                    } else if (details.globalPosition.dx >
                                        width * 0.7) {
                                      _goToPage(_pageIndex + 1);
                                    }
                                  },
                                  child: content,
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
            Positioned.fill(
              child: WrappedConfettiOverlay(play: _pageIndex == 4),
            ),
          ],
        ),
      ),
    );
  }
}
