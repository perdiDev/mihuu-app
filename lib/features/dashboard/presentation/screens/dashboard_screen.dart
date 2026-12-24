import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/router/bottom_nav_config.dart';
import '../../../../core/router/bottom_nav_visibility_provider.dart';
import '../../../../core/router/shell_retap_provider.dart';
import '../../../../core/services/device_integration_service.dart';
import '../../../../core/services/home_widget_service.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/gentle_coach_mark.dart';
import '../../../../core/widgets/mihuu_container_transform.dart';
import '../../../../core/widgets/mihuu_error_state.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/radial_swipe_fab.dart';
import '../../../backup/data/backup_repository.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../cards/presentation/widgets/card_icon_helper.dart';
import '../../../cards/presentation/widgets/dashboard_cards_strip.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../../post_purchase/presentation/widgets/post_purchase_checkin_card.dart';
import '../../../quick_inbox/presentation/providers/quick_inbox_provider.dart';
import '../../../receipt_scanner/domain/entities/parsed_receipt.dart';
import '../../../receipt_scanner/presentation/providers/receipt_scanner_providers.dart';
import '../../../recurring/presentation/providers/recurring_providers.dart';
import '../../../settings/presentation/providers/demo_mode_provider.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../settings/presentation/widgets/whats_new_card.dart';
import '../../../special_dates/presentation/widgets/special_date_banner.dart';
import '../../../subscriptions/presentation/providers/subscriptions_providers.dart';
import '../../../templates/presentation/widgets/dashboard_templates_strip.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/domain/entities/transaction_filter.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/screens/transactions_history_screen.dart';
import '../../../transactions/presentation/widgets/transaction_detail_sheet.dart';
import '../../../transactions/presentation/widgets/transaction_form_sheet.dart';
import '../../../weekly_report/domain/weekly_report_calculator.dart';
import '../../domain/entities/dashboard_module_config.dart';
import '../../domain/entities/monthly_wrapped_data.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/cashflow_runway_card.dart';
import '../widgets/command_palette_sheet.dart';
import '../widgets/daily_quest_card.dart';
import '../widgets/dashboard_empty_state.dart';
import '../widgets/low_balance_encouragement_card.dart';
import '../widgets/mihuu_cat_mascot.dart';
import '../widgets/recent_transactions_section.dart';
import '../widgets/stacked_balance_card_deck.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with WidgetsBindingObserver {
  static const _homeWidgetService = HomeWidgetService();
  static const _deviceIntegrationService = DeviceIntegrationService();
  final ScrollController _scrollController = ScrollController();
  bool _commandPaletteOpening = false;
  DateTime? _lastBackPressedAt;
  bool _showCollapsedBalance = false;
  int? _lastObservedBalance;
  int? _floatingDelta;
  bool _deltaVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onDashboardScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = ref.read(userProfileProvider);
      if (!profile.onboardingCompleted && mounted) {
        context.go('/welcome-story');
        return;
      }
      _processDueRecurring();
      _handleWidgetLaunchAction();
      _runMaintenanceTasks();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.removeListener(_onDashboardScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onDashboardScroll() {
    if (!_scrollController.hasClients) return;
    final shouldShow = _scrollController.offset > 220;
    if (shouldShow != _showCollapsedBalance) {
      setState(() => _showCollapsedBalance = shouldShow);
    }
  }

  void _triggerBalanceDelta(int newBalance) {
    final prev = _lastObservedBalance;
    _lastObservedBalance = newBalance;
    if (prev == null || prev == newBalance) return;
    final delta = newBalance - prev;
    if (delta == 0) return;
    setState(() {
      _floatingDelta = delta;
      _deltaVisible = true;
    });
    Future<void>.delayed(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      setState(() => _deltaVisible = false);
    });
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _handleWidgetLaunchAction();
    }
  }

  Future<void> _handleWidgetLaunchAction() async {
    final sharedPath =
        await _deviceIntegrationService.consumeSharedImagePath();
    if (mounted && sharedPath != null) {
      await _openSharedImageScan(sharedPath);
      return;
    }

    final action = await _homeWidgetService.consumeLaunchAction();
    if (!mounted || action == null) return;
    if (action == 'add_transaction') {
      await showTransactionFormSheet(context);
    } else if (action == 'scan_receipt') {
      await _scanReceipt(context, ref);
    } else if (action == 'quick_inbox') {
      context.push('/antrean');
    }
  }

  Future<void> _openSharedImageScan(String imagePath) async {
    showMihuuToast(context, 'Membaca gambar yang dibagikan...');
    try {
      final parsed = await ref
          .read(receiptScannerRepositoryProvider)
          .scanImageFile(imagePath);
      if (!mounted) return;
      final noteLines = <String>[
        if (parsed.items.isNotEmpty) 'Item terdeteksi: ${parsed.items.length}',
        'Sumber: Share ke Mihuu',
      ];
      await showTransactionFormSheet(
        context,
        initialType: TransactionKind.expense,
        initialTitle: parsed.merchantName,
        initialAmount: parsed.totalAmount,
        initialNote: noteLines.join(' · '),
      );
    } on Exception {
      if (!mounted) return;
      showMihuuToast(
        context,
        'Teks bukti transfer belum terbaca jelas, silakan isi manual ya.',
      );
      await showTransactionFormSheet(
        context,
        initialType: TransactionKind.expense,
      );
    }
  }

  Future<void> _processDueRecurring() async {
    try {
      final count =
          await ref.read(recurringRepositoryProvider).processDueItems();
      if (count > 0 && mounted) {
        showMihuuToast(
          context,
          '$count transaksi berulang jatuh tempo berhasil dicatat.',
        );
      }
    } on Exception catch (_) {
      // Ignore quietly during initial render.
    }
  }

  Future<void> _runMaintenanceTasks() async {
    try {
      await ref.read(transactionRepositoryProvider).purgeExpiredTrash();
      final profile = ref.read(userProfileProvider);
      if (!profile.autoBackupEnabled) return;
      final last = profile.lastAutoBackupAt;
      final now = DateTime.now().toUtc();
      final isDue = last == null ||
          now.difference(last).inDays >= profile.autoBackupIntervalDays;
      if (isDue) {
        final res = await ref
            .read(backupRepositoryProvider)
            .performLocalAutoBackup(
              customDirectory: profile.autoBackupDirectory,
            );
        if (res.success && mounted) {
          await ref
              .read(userProfileProvider.notifier)
              .recordLastAutoBackup(now);
        }
      }
    } on Exception catch (_) {
      // Keep startup resilient if storage is temporarily unavailable.
    }
  }

  Future<void> _openCommandPalette() async {
    if (_commandPaletteOpening || !mounted) return;
    _commandPaletteOpening = true;
    await showCommandPaletteSheet(context);
    _commandPaletteOpening = false;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(shellTabRetapProvider, (_, next) {
      if (next.tabId == BottomNavTabId.beranda) {
        _scrollToTop();
      }
    });

    final demoMode = ref.watch(demoModeProvider);
    final realSummaryAsync = ref.watch(currentMonthDashboardSummaryProvider);
    final monthlyTxAsync = ref.watch(
      monthlyTransactionsProvider(
        year: DateTime.now().year,
        month: DateTime.now().month,
      ),
    );
    final cardSummaries = demoMode
        ? const []
        : (ref.watch(cardBalanceSummariesProvider).value ?? const []);
    final selectedCardId = ref.watch(selectedDashboardCardProvider);
    final computeSummary = ref.watch(computeDashboardSummaryUseCaseProvider);
    final profile = ref.watch(userProfileProvider);
    final isEn = profile.language == AppLanguage.en;
    final s = AppStrings.of(profile.language);
    final streakAsync = ref.watch(streakBadgeSummaryProvider);
    final endingTrials = ref.watch(endingSoonTrialsProvider);
    final quickDrafts = ref.watch(quickInboxProvider);
    final now = DateTime.now();
    final summaryAsync = demoMode
        ? AsyncValue.data(DemoSampleData.buildSummary(now))
        : realSummaryAsync;
    final monthLabel = '${s.monthName(now.month)} ${now.year}';
    final theme = Theme.of(context);
    final isZen = profile.zenModeEnabled;

    final bottomSafeArea = MediaQuery.viewPaddingOf(context).bottom;
    final fabBottomOffset = MihuuBottomNav.visualHeight + bottomSafeArea + 4;
    final fabHiddenOffset = bottomSafeArea + 12;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final current = DateTime.now();
        if (_lastBackPressedAt == null ||
            current.difference(_lastBackPressedAt!) >
                const Duration(seconds: 2)) {
          _lastBackPressedAt = current;
          showMihuuToast(context, s.pressBackAgainToExit);
          return;
        }
        SystemNavigator.pop();
      },
      child: MihuuThemedScaffold(
      floatingActionButton: MihuuDynamicFabPosition(
        visibleBottom: fabBottomOffset,
        hiddenBottom: fabHiddenOffset,
        child: RadialSwipeFab(
          onTapExpense: () => showTransactionFormSheet(
            context,
            initialType: TransactionKind.expense,
          ),
          onScanReceipt: () => _scanReceipt(context, ref),
          onAddIncome: () => showTransactionFormSheet(
            context,
            initialType: TransactionKind.income,
          ),
          onTransfer: () => context.push('/kartu'),
          incomeLabel: isEn ? 'Income' : 'Masuk',
          semanticsLabel: isEn
              ? 'Tap for expense, hold and swipe for quick actions'
              : 'Ketuk untuk pengeluaran, tahan dan geser untuk aksi cepat',
        ),
      ),
      body: summaryAsync.when(
        loading: () => const Center(child: MihuuLoader()),
        error: (error, stackTrace) => MihuuErrorState(
          message:
              'Maaf, ringkasan bulan ini belum bisa dimuat. Coba lagi nanti ya.',
          error: error,
          stackTrace: stackTrace,
          contextLabel: 'while loading dashboard summary',
          onRetry: () {
            ref.invalidate(
              monthlyTransactionsProvider(year: now.year, month: now.month),
            );
          },
        ),
        data: (summary) {
          final allMonthlyTransactions = demoMode
              ? summary.recentTransactions
              : (monthlyTxAsync.value ?? const <TransactionEntity>[]);

          final deckItems = <BalanceDeckItem>[
            BalanceDeckItem(
              id: null,
              title: s.dashboardBalanceThisMonth,
              monthLabel: monthLabel,
              balance: summary.balance,
              totalIncome: summary.totalIncome,
              totalExpense: summary.totalExpense,
              badgeIcon: LucideIcons.layers,
            ),
            for (final cs in cardSummaries)
              () {
                var cardIncome = 0;
                var cardExpense = 0;
                for (final tx in allMonthlyTransactions) {
                  if (tx.cardId != cs.card.id) continue;
                  if (tx.type == TransactionKind.income) {
                    cardIncome += tx.amount;
                  } else {
                    cardExpense += tx.amount;
                  }
                }
                return BalanceDeckItem(
                  id: cs.card.id,
                  title: cs.card.name,
                  monthLabel: monthLabel,
                  balance: cs.currentBalance,
                  totalIncome: cardIncome,
                  totalExpense: cardExpense,
                  badgeIcon: cardIconFromKey(cs.card.iconKey),
                  accentColor: Color(cs.card.colorHex),
                );
              }(),
          ];

          final matchedIndex = selectedCardId == null
              ? 0
              : deckItems.indexWhere((item) => item.id == selectedCardId);
          final activeDeckIndex = matchedIndex >= 0 ? matchedIndex : 0;
          final activeDeckItem = deckItems[activeDeckIndex];
          final activeCardId = activeDeckItem.id;

          final visibleRecentTransactions = activeCardId == null
              ? summary.recentTransactions
              : computeSummary(
                  allMonthlyTransactions
                      .where((tx) => tx.cardId == activeCardId)
                      .toList(growable: false),
                ).recentTransactions;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _homeWidgetService.updateBalanceWidget(
              balance: summary.balance,
              hidden: profile.balanceHidden,
            );
            _triggerBalanceDelta(summary.balance);
          });

          Widget? buildModule(String id) {
            final meta = DashboardModules.findCard(id);
            if (meta == null) return null;
            if (profile.hiddenDashboardCards.contains(id)) return null;
            if (isZen && !meta.isZenEssential) return null;

            return switch (id) {
              DashboardModules.cardQuickInbox => quickDrafts.isEmpty
                  ? null
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: MihuuPressable(
                        onTap: () => context.push('/antrean'),
                        child: MihuuSurfaceCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.inbox,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${quickDrafts.length} draf cepat menunggu dirapikan',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Icon(
                                LucideIcons.chevronRight,
                                size: 16,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              DashboardModules.cardStreakBar => streakAsync.when(
                  loading: () => null,
                  error: (_, _) => null,
                  data: (streak) => Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: MihuuPressable(
                            onTap: () => context.push('/lencana'),
                            child: MihuuSurfaceCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    LucideIcons.flame,
                                    size: 17,
                                    color: Color(0xFFD9822B),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      isEn
                                          ? '${streak.currentStreak}-day streak'
                                          : '${streak.currentStreak} hari streak',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${streak.unlockedCount}/${streak.badges.length}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        MihuuIconButton(
                          icon: LucideIcons.coins,
                          tooltip: 'Celengan Target',
                          size: 38,
                          iconSize: 18,
                          color: theme.colorScheme.primary,
                          onPressed: () => context.push('/tabungan'),
                        ),
                        const SizedBox(width: 8),
                        MihuuIconButton(
                          icon: LucideIcons.repeat,
                          tooltip: 'Transaksi Berulang',
                          size: 38,
                          iconSize: 18,
                          color: theme.colorScheme.primary,
                          onPressed: () => context.push('/berulang'),
                        ),
                        const SizedBox(width: 8),
                        MihuuIconButton(
                          icon: LucideIcons.search,
                          tooltip: 'Pencarian Universal',
                          size: 38,
                          iconSize: 18,
                          color: theme.colorScheme.primary,
                          onPressed: _openCommandPalette,
                        ),
                      ],
                    ),
                  ),
                ),
              DashboardModules.cardBalance => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Builder(
                    builder: (cardCtx) => StackedBalanceCardDeck(
                      items: deckItems,
                      selectedIndex: activeDeckIndex,
                      reduceMotion: profile.reduceMotion,
                      onSelectedIndexChanged: (nextIndex) {
                        if (nextIndex < 0 || nextIndex >= deckItems.length) {
                          return;
                        }
                        ref
                            .read(selectedDashboardCardProvider.notifier)
                            .select(deckItems[nextIndex].id);
                      },
                      onTapCard: () {
                        if (activeCardId != null) {
                          ref
                              .read(historyFilterProvider.notifier)
                              .filterByCard(activeCardId);
                        } else {
                          ref.read(historyFilterProvider.notifier).clear();
                        }
                        pushMihuuContainerTransform<void>(
                          cardCtx,
                          builder: (_) => const TransactionsHistoryScreen(),
                        );
                      },
                      onTapIncome: () {
                        ref.read(historyFilterProvider.notifier).setFilter(
                              TransactionFilter(
                                cardId: activeCardId,
                                type: TransactionKind.income,
                              ),
                            );
                        pushMihuuContainerTransform<void>(
                          cardCtx,
                          builder: (_) => const TransactionsHistoryScreen(),
                        );
                      },
                      onTapExpense: () {
                        ref.read(historyFilterProvider.notifier).setFilter(
                              TransactionFilter(
                                cardId: activeCardId,
                                type: TransactionKind.expense,
                              ),
                            );
                        pushMihuuContainerTransform<void>(
                          cardCtx,
                          builder: (_) => const TransactionsHistoryScreen(),
                        );
                      },
                    ),
                  ),
                ),
              DashboardModules.cardLowBalance => LowBalanceEncouragementCard(
                  balance: summary.balance,
                  threshold: profile.lowBalanceThreshold,
                  paydayDay: profile.paydayDay,
                  enabled: profile.lowBalanceEncouragementEnabled,
                ),
              DashboardModules.cardPostPurchase =>
                const PostPurchaseCheckInCard(),
              DashboardModules.cardRunway => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CashflowRunwayCard(currentBalance: summary.balance),
                ),
              DashboardModules.cardDailyQuest => const Padding(
                  padding: EdgeInsets.only(bottom: 14),
                  child: DailyQuestCard(),
                ),
              DashboardModules.cardPinnedActions => _PinnedQuickActionsBar(
                  actionIds: profile.pinnedQuickActions,
                  isEn: profile.language == AppLanguage.en,
                  onCustomize: () => context.push('/pengaturan/beranda'),
                ),
              DashboardModules.cardTemplates => const Padding(
                  padding: EdgeInsets.only(bottom: 20),
                  child: DashboardTemplatesStrip(),
                ),
              DashboardModules.cardCardsStrip => const Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: DashboardCardsStrip(),
                ),
              DashboardModules.cardRecentTx => AnimatedSize(
                  duration: profile.reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: AnimatedSwitcher(
                    duration: profile.reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 240),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.04),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: activeCardId == null &&
                            visibleRecentTransactions.isEmpty
                        ? KeyedSubtree(
                            key: const ValueKey<int?>(null),
                            child: DashboardEmptyState(
                              onAddFirst: () =>
                                  showTransactionFormSheet(context),
                            ),
                          )
                        : visibleRecentTransactions.isEmpty
                            ? KeyedSubtree(
                                key: ValueKey<int?>(activeCardId),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: MihuuSurfaceCard(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 22,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          activeDeckItem.badgeIcon ??
                                              LucideIcons.creditCard,
                                          size: 20,
                                          color: activeDeckItem.accentColor ??
                                              theme.colorScheme.primary,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            isEn
                                                ? 'No transactions on ${activeDeckItem.title} this month.'
                                                : 'Belum ada transaksi di kartu ${activeDeckItem.title} bulan ini.',
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: theme.colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            : KeyedSubtree(
                                key: ValueKey<int?>(activeCardId),
                                child: RecentTransactionsSection(
                                  transactions: visibleRecentTransactions,
                                  compact: profile.compactDensity,
                                  hideAmount: profile.balanceHidden,
                                  onSeeAll: () {
                                    if (activeCardId != null) {
                                      ref
                                          .read(historyFilterProvider.notifier)
                                          .filterByCard(activeCardId);
                                    } else {
                                      ref
                                          .read(historyFilterProvider.notifier)
                                          .clear();
                                    }
                                    context.push('/riwayat');
                                  },
                                  onTapTransaction: (tx) =>
                                      showTransactionDetailSheet(
                                    context,
                                    transaction: tx,
                                  ),
                                  onDeleteTransaction: (tx) =>
                                      _confirmDelete(context, ref, tx),
                                ),
                              ),
                  ),
                ),
              _ => null,
            };
          }

          return MihuuHideOnScrollListener(
            child: Stack(
              children: [
                NotificationListener<OverscrollNotification>(
            onNotification: (notification) {
              if (notification.overscroll < -18 && notification.metrics.pixels <= 0) {
                _openCommandPalette();
              }
              return false;
            },
            child: ListView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.only(bottom: 220),
              children: [
                MihuuHeader(
                  title: profile.greetingFor(now),
                  subtitle: isZen
                      ? (isEn ? 'Calm Mode active' : 'Mode Tenang aktif')
                      : profile.subGreetingFor(now),
                  titleFontSize: 18,
                  subtitleFontSize: 11.5,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  leading: const MihuuCatMascotButton(),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MihuuIconButton(
                        icon: LucideIcons.layoutGrid,
                        tooltip: isEn
                            ? 'All Features & Tools'
                            : 'Semua Fitur & Alat',
                        size: 38,
                        iconSize: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                        onPressed: () => context.push('/fitur'),
                      ),
                      const SizedBox(width: 6),
                      MihuuIconButton(
                        icon: LucideIcons.feather,
                        tooltip: isZen
                            ? (isEn
                                  ? 'Turn off Calm Mode'
                                  : 'Matikan Mode Tenang')
                            : (isEn ? 'Calm Mode (Zen)' : 'Mode Tenang (Zen)'),
                        size: 38,
                        iconSize: 18,
                        color: isZen
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          ref
                              .read(userProfileProvider.notifier)
                              .setZenModeEnabled(!isZen);
                        },
                      ),
                    ],
                  ),
                ),
                const GentleCoachMark(
                  markKey: 'dashboard_hidden_gestures',
                  icon: LucideIcons.sparkles,
                  message:
                      'Tip: Goyang HP untuk sensor saldo, tarik ke bawah atau ketuk ikon cari untuk Command Palette, dan elus kucing Mihuu!',
                ),
                const WhatsNewCard(),
                if (demoMode)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: MihuuPressable(
                      onTap: () {
                        ref.read(demoModeProvider.notifier).setEnabled(false);
                        showMihuuToast(
                          context,
                          'Kembali ke data catatan aslimu.',
                        );
                      },
                      child: MihuuSurfaceCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.flaskConical,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Mode Pamer aktif — menampilkan data contoh. Ketuk untuk kembali.',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Icon(
                              LucideIcons.x,
                              size: 15,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (!isZen) const SpecialDateBanner(),
                if (!isZen &&
                    WeeklyReportCalculator.shouldShowBanner(
                      now,
                      weekStartsOnMonday: ref.watch(
                        userProfileProvider.select((s) => s.weekStartsOnMonday),
                      ),
                    ))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: MihuuPressable(
                      onTap: () => context.push('/rapor-mingguan'),
                      child: MihuuSurfaceCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.award,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Rapor Mingguan sudah siap! Lihat stempel kucing Mihuu minggu ini.',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Icon(
                              LucideIcons.chevronRight,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (!isZen &&
                    shouldShowMonthlyWrappedBanner(
                      now,
                      transactionCount: ref
                              .watch(
                                monthlyTransactionsProvider(
                                  year: now.year,
                                  month: now.month,
                                ),
                              )
                              .asData
                              ?.value
                              .length ??
                          0,
                    ))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: MihuuPressable(
                      onTap: () => context.push('/wrapped'),
                      child: MihuuSurfaceCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.sparkles,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Mihuu Wrapped sudah siap! Lihat rekap keuanganmu.',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Icon(
                              LucideIcons.chevronRight,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (!isZen && endingTrials.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: MihuuPressable(
                      onTap: () => context.push('/langganan'),
                      child: MihuuSurfaceCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.triangleAlert,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${endingTrials.length} free trial berakhir dalam ≤ 2 hari. Ketuk untuk cek.',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Icon(
                              LucideIcons.chevronRight,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                for (final moduleId in profile.dashboardCardOrder)
                  ?buildModule(moduleId),
              ],
            ),
            ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    ignoring: !_showCollapsedBalance,
                    child: AnimatedSlide(
                      offset: _showCollapsedBalance
                          ? Offset.zero
                          : const Offset(0, -1.2),
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: AnimatedOpacity(
                        opacity: _showCollapsedBalance ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 180),
                        child: Container(
                          padding: EdgeInsets.fromLTRB(
                            20,
                            MediaQuery.viewPaddingOf(context).top + 8,
                            20,
                            10,
                          ),
                          decoration: BoxDecoration(
                            color: MihuuDesignSystem.of(context)
                                .cardBackground
                                .withValues(alpha: 0.94),
                            border: Border(
                              bottom: BorderSide(
                                color: MihuuDesignSystem.of(context)
                                    .cardBorder
                                    .withValues(alpha: 0.65),
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                activeCardId == null
                                    ? (profile.language == AppLanguage.en
                                          ? 'Balance'
                                          : 'Saldo')
                                    : activeDeckItem.title,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  profile.balanceHidden
                                      ? 'Rp ••••'
                                      : CurrencyFormatter.format(
                                          activeDeckItem.balance,
                                        ),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              MihuuIconButton(
                                icon: LucideIcons.arrowUp,
                                tooltip: profile.language == AppLanguage.en
                                    ? 'Back to top'
                                    : 'Kembali ke atas',
                                size: 32,
                                iconSize: 15,
                                onPressed: _scrollToTop,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (_floatingDelta != null && !profile.balanceHidden)
                  Positioned(
                    top: MediaQuery.viewPaddingOf(context).top + 64,
                    right: 22,
                    child: IgnorePointer(
                      child: AnimatedSlide(
                        offset: _deltaVisible
                            ? Offset.zero
                            : const Offset(0, -0.5),
                        duration: const Duration(milliseconds: 360),
                        curve: Curves.easeOutCubic,
                        child: AnimatedOpacity(
                          opacity: _deltaVisible ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 320),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: (_floatingDelta! >= 0
                                      ? MihuuDesignSystem.of(context)
                                          .incomeColor
                                      : MihuuDesignSystem.of(context)
                                          .expenseColor)
                                  .withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              CurrencyFormatter.formatSigned(
                                _floatingDelta!.abs(),
                                isIncome: _floatingDelta! >= 0,
                              ),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ),
    );
  }

  Future<void> _scanReceipt(BuildContext context, WidgetRef ref) async {
    final parsed = await context.push<ParsedReceipt>('/scan-struk');
    if (parsed == null || !context.mounted) return;

    showMihuuToast(context, parsed.confidenceNote);

    await showTransactionFormSheet(
      context,
      initialTitle: parsed.merchantName,
      initialAmount: parsed.totalAmount,
      initialOccurredAt: parsed.occurredAt,
      initialNote:
          parsed.items.isEmpty ? null : parsed.items.take(3).join('\n'),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TransactionEntity transaction,
  ) async {
    final confirmed = await showMihuuConfirmDialog(
      context,
      title: 'Pindahkan ke Tong Sampah?',
      message:
          'Transaksi "${transaction.title}" akan disimpan di Baru Dihapus selama 30 hari agar bisa dipulihkan.',
    );

    if (!confirmed || !context.mounted) return;

    final repository = ref.read(transactionRepositoryProvider);
    await repository.deleteTransaction(transaction.id);

    if (!context.mounted) return;
    showMihuuToast(
      context,
      'Transaksi "${transaction.title}" dipindahkan ke Tong Sampah.',
      actionLabel: 'Batalkan',
      onAction: () => repository.restoreTransaction(transaction.id),
    );
  }
}

class _PinnedQuickActionsBar extends StatelessWidget {
  const _PinnedQuickActionsBar({
    required this.actionIds,
    required this.isEn,
    required this.onCustomize,
  });

  final List<String> actionIds;
  final bool isEn;
  final VoidCallback onCustomize;

  IconData _iconFor(String id) => switch (id) {
        'top_merchant' => LucideIcons.store,
        'tips' => LucideIcons.lightbulb,
        'weekly_report' => LucideIcons.award,
        'promo' => LucideIcons.calculator,
        'cash_counter' => LucideIcons.banknote,
        'date_jar' => LucideIcons.heart,
        'shopping' => LucideIcons.shoppingCart,
        'vault' => LucideIcons.vault,
        'capsule' => LucideIcons.lock,
        'quick_inbox' => LucideIcons.inbox,
        'arisan' => LucideIcons.users,
        'savings' => LucideIcons.coins,
        'reconcile' => LucideIcons.scale,
        'price_book' => LucideIcons.tag,
        _ => LucideIcons.zap,
      };

  @override
  Widget build(BuildContext context) {
    final actions = actionIds
        .map(DashboardModules.findAction)
        .whereType<QuickActionMeta>()
        .toList(growable: false);
    if (actions.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: SizedBox(
        height: 42,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: actions.length + 1,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            if (index == actions.length) {
              return MihuuIconButton(
                icon: LucideIcons.slidersHorizontal,
                tooltip: isEn ? 'Customize shortcuts' : 'Atur pintasan',
                size: 40,
                iconSize: 16,
                onPressed: onCustomize,
              );
            }
            final action = actions[index];
            return MihuuButton(
              label: action.localizedLabel(isEn: isEn),
              icon: _iconFor(action.id),
              variant: MihuuButtonVariant.secondary,
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 13),
              onPressed: () => context.push(action.route),
            );
          },
        ),
      ),
    );
  }
}
