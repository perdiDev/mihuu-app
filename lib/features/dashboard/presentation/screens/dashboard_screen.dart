import 'dart:async';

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
import '../../../home_widget/presentation/providers/home_widget_provider.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_container_transform.dart';
import '../../../../core/widgets/mihuu_error_state.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/radial_swipe_fab.dart';
import '../../../backup/data/backup_repository.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../cards/presentation/providers/paylater_providers.dart';
import '../../../cards/presentation/widgets/card_icon_helper.dart';
import '../../../cards/presentation/widgets/dashboard_cards_strip.dart';
import '../../../cards/presentation/widgets/wallet_transfer_sheet.dart';
import '../../../post_purchase/presentation/widgets/post_purchase_checkin_card.dart';
import '../../../quick_inbox/presentation/providers/quick_inbox_provider.dart';
import '../../../receipt_scanner/domain/entities/parsed_receipt.dart';
import '../../../receipt_scanner/presentation/providers/receipt_scanner_providers.dart';
import '../../../recurring/presentation/providers/recurring_providers.dart';
import '../../../security/presentation/providers/app_lock_provider.dart';
import '../../../settings/presentation/providers/demo_mode_provider.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../templates/presentation/widgets/dashboard_templates_strip.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/domain/entities/transaction_filter.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/screens/transactions_history_screen.dart';
import '../../../transactions/presentation/widgets/transaction_detail_sheet.dart';
import '../../../transactions/presentation/widgets/transaction_form_sheet.dart';
import '../../domain/entities/dashboard_module_config.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/cashflow_runway_card.dart';
import '../widgets/command_palette_sheet.dart';
import '../widgets/daily_quest_card.dart';
import '../widgets/dashboard_header_section.dart';
import '../widgets/dashboard_layout_tokens.dart';
import '../widgets/dashboard_module_renderer.dart';
import '../widgets/dashboard_notice_strip.dart';
import '../widgets/low_balance_encouragement_card.dart';
import '../widgets/mascot_greeting_overlay.dart';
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
  bool _pullSearchTriggered = false;
  DateTime? _lastBackPressedAt;
  bool _showCollapsedBalance = false;
  int? _lastObservedBalance;
  int? _floatingDelta;
  bool _deltaVisible = false;
  Timer? _recurringTimer;
  Timer? _maintenanceTimer;
  Timer? _deltaTimer;
  ProviderSubscription<bool>? _appLockSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_onDashboardScroll);
    _appLockSub = ref.listenManual<bool>(
      appLockProvider.select((s) => s.isLocked),
      (prev, next) {
        if (prev == true && next == false) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _maybeShowColdStartGreeting();
          });
        }
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final profile = ref.read(userProfileProvider);
      if (!profile.onboardingCompleted) {
        context.go('/welcome-story');
        return;
      }
      _handleWidgetLaunchAction();
      _maybeShowColdStartGreeting();
      // Defer background DB writes and auto-backup so initial frame renders
      // without competing for SQLite or disk I/O.
      _recurringTimer = Timer(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        _processDueRecurring();
      });
      _maintenanceTimer = Timer(const Duration(seconds: 2), () {
        if (!mounted) return;
        _runMaintenanceTasks();
      });
    });
  }

  @override
  void dispose() {
    _appLockSub?.close();
    _recurringTimer?.cancel();
    _maintenanceTimer?.cancel();
    _deltaTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.removeListener(_onDashboardScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _maybeShowColdStartGreeting() {
    if (!mounted) return;
    final profile = ref.read(userProfileProvider);
    if (!profile.onboardingCompleted) return;
    final ds = MihuuDesignSystem.of(context);
    final isLocked = ref.read(appLockProvider).isLocked;
    unawaited(
      MascotGreetingOverlay.showIfEligible(
        context,
        character: ds.mascotCharacter,
        zenModeEnabled: profile.zenModeEnabled,
        isLocked: isLocked,
        nickname: profile.nickname,
      ),
    );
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
    _deltaTimer?.cancel();
    _deltaTimer = Timer(const Duration(milliseconds: 2400), () {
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
    if (!mounted) return;
    final syncedCount = await drainPendingWidgetTransactions(ref);
    if (mounted && syncedCount > 0) {
      showMihuuToast(
        context,
        '$syncedCount catatan dari widget berhasil disinkronkan',
      );
    }
    if (!mounted || action == null) return;
    if (action == 'add_transaction') {
      await showTransactionFormSheet(context);
    } else if (action == 'scan_receipt') {
      await _scanReceipt(context, ref);
    } else if (action == 'quick_inbox') {
      context.push('/antrean');
    } else if (action.startsWith('route:/')) {
      final targetRoute = action.substring('route:'.length);
      if (targetRoute == '/analytics' ||
          targetRoute == '/beranda' ||
          targetRoute == '/riwayat' ||
          targetRoute == '/kartu' ||
          targetRoute == '/budget' ||
          targetRoute == '/pengaturan') {
        context.go(targetRoute);
      } else if (targetRoute.isNotEmpty) {
        context.push(targetRoute);
      }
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

    ref.listen<bool>(demoModeProvider, (previous, next) {
      if (previous != next) {
        ref.read(selectedDashboardCardProvider.notifier).select(null);
      }
    });

    final now = DateTime.now();
    final summaryAsync = ref.watch(currentMonthDashboardSummaryProvider);
    final monthlyTxAsync = ref.watch(
      monthlyTransactionsProvider(year: now.year, month: now.month),
    );
    final cardSummaries =
        ref.watch(cardBalanceSummariesProvider).value ?? const [];
    final paylaterSummaries = ref.watch(paylaterAccountSummariesProvider);
    final selectedCardId = ref.watch(selectedDashboardCardProvider);
    final computeSummary = ref.watch(computeDashboardSummaryUseCaseProvider);
    final profile = ref.watch(userProfileProvider);
    final isEn = profile.language == AppLanguage.en;
    final s = AppStrings.of(profile.language);
    final quickDraftsCount = ref.watch(
      quickInboxProvider.select((list) => list.length),
    );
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
            onTransfer: () => showWalletTransferSheet(context),
            incomeLabel: isEn ? 'Income' : 'Masuk',
            semanticsLabel: isEn
                ? 'Tap for expense, hold and swipe for quick actions'
                : 'Ketuk untuk pengeluaran, tahan dan geser untuk aksi cepat',
          ),
        ),
        body: summaryAsync.when(
          loading: () => const Center(child: MihuuLoader()),
          error: (error, stackTrace) => MihuuErrorState(
            message: isEn
                ? 'Sorry, this month summary could not be loaded. Please try again.'
                : 'Maaf, ringkasan bulan ini belum bisa dimuat. Coba lagi nanti ya.',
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
            final allMonthlyTransactions =
                monthlyTxAsync.value ?? const <TransactionEntity>[];
            final monthlyBillPayments = allMonthlyTransactions
                .where(
                  (tx) =>
                      tx.type == TransactionKind.expense &&
                      tx.isPaylaterPayment,
                )
                .fold<int>(0, (sum, tx) => sum + tx.amount);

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
                  if (cs.card.isPaylater) {
                    final pl = paylaterSummaries
                        .where((p) => p.cardId == cs.card.id)
                        .firstOrNull;
                    var totalUsage = 0;
                    var totalPaid = 0;
                    if (pl != null) {
                      for (final st in pl.statements) {
                        totalUsage += st.grossBillAmount;
                        totalPaid += st.paidTotal;
                      }
                    }
                    return BalanceDeckItem(
                      id: cs.card.id,
                      title: cs.card.name,
                      monthLabel: s.dashPaylaterPeriodBadge,
                      balance: pl?.totalUnpaidBill ?? 0,
                      totalIncome: totalUsage,
                      totalExpense: totalPaid,
                      badgeIcon: cardIconFromKey(cs.card.iconKey),
                      accentColor: Color(cs.card.colorHex),
                      incomeLabel: s.dashPaylaterUsage,
                      expenseLabel: s.dashPaylaterPaid,
                      incomeIcon: LucideIcons.arrowUpRight,
                      expenseIcon: LucideIcons.check,
                      showFlowSigns: false,
                      swapFlowColors: true,
                    );
                  }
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
                    incomeLabel: s.dashMoneyIn,
                    expenseLabel: s.dashMoneyOut,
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
              final nowDate = DateTime.now();
              final todayExpense = allMonthlyTransactions
                  .where(
                    (tx) =>
                        tx.occurredAt.year == nowDate.year &&
                        tx.occurredAt.month == nowDate.month &&
                        tx.occurredAt.day == nowDate.day &&
                        tx.type.name == 'expense',
                  )
                  .fold<int>(0, (sum, tx) => sum + tx.amount);
              _homeWidgetService.updateFinancialSnapshot(
                balance: summary.balance,
                totalIncome: summary.totalIncome,
                totalExpense: summary.totalExpense,
                todayExpense: todayExpense,
                hidden: profile.balanceHidden,
              );
              _triggerBalanceDelta(summary.balance);
            });

            Widget? moduleFor(String id) {
              final meta = DashboardModules.findCard(id);
              if (meta == null) return null;
              if (profile.hiddenDashboardCards.contains(id)) return null;
              if (isZen && !meta.isZenEssential) return null;

              return switch (id) {
                DashboardModules.cardBalance => Padding(
                    padding: const EdgeInsets.only(
                      bottom: DashboardLayoutTokens.sectionGap,
                    ),
                    child: Column(
                      children: [
                        Builder(
                          builder: (cardCtx) => StackedBalanceCardDeck(
                            items: deckItems,
                            selectedIndex: activeDeckIndex,
                            reduceMotion: profile.reduceMotion,
                            onSelectedIndexChanged: (nextIndex) {
                              if (nextIndex < 0 ||
                                  nextIndex >= deckItems.length) {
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
                                ref
                                    .read(historyFilterProvider.notifier)
                                    .clear();
                              }
                              pushMihuuContainerTransform<void>(
                                cardCtx,
                                builder: (_) =>
                                    const TransactionsHistoryScreen(),
                              );
                            },
                            onTapIncome: () {
                              ref
                                  .read(historyFilterProvider.notifier)
                                  .setFilter(
                                    TransactionFilter(
                                      cardId: activeCardId,
                                      type: TransactionKind.income,
                                    ),
                                  );
                              pushMihuuContainerTransform<void>(
                                cardCtx,
                                builder: (_) =>
                                    const TransactionsHistoryScreen(),
                              );
                            },
                            onTapExpense: () {
                              ref
                                  .read(historyFilterProvider.notifier)
                                  .setFilter(
                                    TransactionFilter(
                                      cardId: activeCardId,
                                      type: TransactionKind.expense,
                                    ),
                                  );
                              pushMihuuContainerTransform<void>(
                                cardCtx,
                                builder: (_) =>
                                    const TransactionsHistoryScreen(),
                              );
                            },
                          ),
                        ),
                        if (activeCardId == null && monthlyBillPayments > 0) ...[
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                            ),
                            child: MihuuPressable(
                              onTap: () => context.push('/utang-piutang'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.045),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      LucideIcons.arrowLeftRight,
                                      size: 14,
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        isEn
                                            ? 'Bill payments'
                                            : 'Pelunasan tagihan',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      profile.balanceHidden
                                          ? 'Rp ••••'
                                          : CurrencyFormatter.format(
                                              monthlyBillPayments,
                                            ),
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: theme.colorScheme.onSurface,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      LucideIcons.chevronRight,
                                      size: 14,
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                DashboardModules.cardQuickInbox => QuickInboxBannerCard(
                    draftCount: quickDraftsCount,
                    isEn: isEn,
                    onTap: () => context.push('/antrean'),
                  ),
                DashboardModules.cardStreakBar => StreakStatusBar(
                    isEn: isEn,
                    onOpenCommandPalette: _openCommandPalette,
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
                    padding: const EdgeInsets.only(
                      bottom: DashboardLayoutTokens.sectionGap,
                    ),
                    child: CashflowRunwayCard(currentBalance: summary.balance),
                  ),
                DashboardModules.cardDailyQuest => const Padding(
                    padding: EdgeInsets.only(
                      bottom: DashboardLayoutTokens.sectionGap,
                    ),
                    child: DailyQuestCard(),
                  ),
                DashboardModules.cardPinnedActions => PinnedQuickActionsBar(
                    actionIds: profile.pinnedQuickActions,
                    showLabel: profile.pinnedActionsShowLabel,
                    columns: profile.pinnedActionsColumns,
                    isEn: isEn,
                    onCustomize: () => context.push('/pengaturan/beranda'),
                  ),
                DashboardModules.cardTemplates => const Padding(
                    padding: EdgeInsets.only(
                      bottom: DashboardLayoutTokens.sectionGap,
                    ),
                    child: DashboardTemplatesStrip(),
                  ),
                DashboardModules.cardCardsStrip => const Padding(
                    padding: EdgeInsets.only(
                      bottom: DashboardLayoutTokens.majorGap,
                    ),
                    child: DashboardCardsStrip(),
                  ),
                DashboardModules.cardRecentTx => RecentTransactionsModule(
                    activeCardId: activeCardId,
                    activeDeckItem: activeDeckItem,
                    transactions: visibleRecentTransactions,
                    compact: profile.compactDensity,
                    hideAmount: profile.balanceHidden,
                    reduceMotion: profile.reduceMotion,
                    isEn: isEn,
                    onAddFirst: () => showTransactionFormSheet(context),
                    onSeeAll: () {
                      if (activeCardId != null) {
                        ref
                            .read(historyFilterProvider.notifier)
                            .filterByCard(activeCardId);
                      } else {
                        ref.read(historyFilterProvider.notifier).clear();
                      }
                      context.push('/riwayat');
                    },
                    onTapTransaction: (tx) => showTransactionDetailSheet(
                      context,
                      transaction: tx,
                    ),
                    onDeleteTransaction: (tx) =>
                        _confirmDelete(context, ref, tx),
                  ),
                _ => null,
              };
            }

            final orderedIds = profile.dashboardCardOrder;
            final showHeroFirst = orderedIds.firstOrNull ==
                DashboardModules.cardBalance;

            return MihuuHideOnScrollListener(
              child: Stack(
                children: [
                  NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification is ScrollStartNotification) {
                        _pullSearchTriggered = false;
                      } else if (notification is ScrollEndNotification) {
                        _pullSearchTriggered = false;
                      } else if (!_pullSearchTriggered &&
                          !_commandPaletteOpening) {
                        final isBouncePull = notification
                                is ScrollUpdateNotification &&
                            notification.dragDetails != null &&
                            notification.metrics.pixels < -56;
                        final isClampPull = notification
                                is OverscrollNotification &&
                            notification.overscroll < -18 &&
                            notification.metrics.pixels <= 0;
                        if (isBouncePull || isClampPull) {
                          _pullSearchTriggered = true;
                          _openCommandPalette();
                        }
                      }
                      return false;
                    },
                    child: ListView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.only(
                        bottom: DashboardLayoutTokens.bottomScrollPadding,
                      ),
                      children: [
                        DashboardHeaderSection(now: now),
                        if (showHeroFirst) ...[
                          ?moduleFor(DashboardModules.cardBalance),
                          DashboardNoticeStrip(
                            now: now,
                            isZen: isZen,
                          ),
                          for (final moduleId in orderedIds)
                            if (moduleId != DashboardModules.cardBalance)
                              ?moduleFor(moduleId),
                        ] else ...[
                          DashboardNoticeStrip(
                            now: now,
                            isZen: isZen,
                          ),
                          for (final moduleId in orderedIds)
                            ?moduleFor(moduleId),
                        ],
                      ],
                    ),
                  ),
                  _CollapsedBalanceBar(
                    visible: _showCollapsedBalance,
                    label: activeCardId == null
                        ? (isEn ? 'Balance' : 'Saldo')
                        : activeDeckItem.title,
                    balanceText: profile.balanceHidden
                        ? 'Rp ••••'
                        : CurrencyFormatter.format(activeDeckItem.balance),
                    tooltip: isEn ? 'Back to top' : 'Kembali ke atas',
                    onTapTop: _scrollToTop,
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
    try {
      await repository.deleteTransaction(transaction.id);
    } on Exception catch (_) {
      if (!context.mounted) return;
      showMihuuToast(context, 'Gagal menghapus transaksi. Coba lagi.');
      return;
    }

    if (!context.mounted) return;
    showMihuuToast(
      context,
      'Transaksi "${transaction.title}" dipindahkan ke Tong Sampah.',
      actionLabel: 'Batalkan',
      onAction: () async {
        try {
          await repository.restoreTransaction(transaction.id);
        } on Exception catch (_) {
          if (context.mounted) {
            showMihuuToast(context, 'Gagal memulihkan transaksi.');
          }
        }
      },
    );
  }
}

class _CollapsedBalanceBar extends StatelessWidget {
  const _CollapsedBalanceBar({
    required this.visible,
    required this.label,
    required this.balanceText,
    required this.tooltip,
    required this.onTapTop,
  });

  final bool visible;
  final String label;
  final String balanceText;
  final String tooltip;
  final VoidCallback onTapTop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedSlide(
          offset: visible ? Offset.zero : const Offset(0, -1.2),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: visible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 180),
            child: Container(
              padding: EdgeInsets.fromLTRB(
                DashboardLayoutTokens.horizontalPadding,
                MediaQuery.viewPaddingOf(context).top + 8,
                DashboardLayoutTokens.horizontalPadding,
                10,
              ),
              decoration: BoxDecoration(
                color: ds.cardBackground.withValues(alpha: 0.94),
                border: Border(
                  bottom: BorderSide(
                    color: ds.cardBorder.withValues(alpha: 0.65),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      balanceText,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  MihuuIconButton(
                    icon: LucideIcons.arrowUp,
                    tooltip: tooltip,
                    size: 32,
                    iconSize: 15,
                    onPressed: onTapTop,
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
