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
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/jump_to_today_pill.dart';
import '../../../../core/widgets/mihuu_error_state.dart';
import '../../../../core/widgets/mihuu_skeleton.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../budget/presentation/providers/budget_providers.dart';
import '../../../cards/domain/entities/card_entity.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../cards/presentation/widgets/card_icon_helper.dart';
import '../../../recurring/domain/entities/recurring_entity.dart';
import '../../../recurring/presentation/providers/recurring_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../subscriptions/domain/entities/subscription_entity.dart';
import '../../../subscriptions/presentation/providers/subscriptions_providers.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/domain/entities/transaction_filter.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/widgets/transaction_form_sheet.dart';
import '../../../weekly_report/presentation/providers/weekly_report_reminder_provider.dart';
import '../../../weekly_report/presentation/widgets/weekly_report_intro_overlay.dart';
import '../../domain/usecases/compute_financial_health_score.dart';
import '../../domain/usecases/compute_period_comparison_usecase.dart';
import '../../domain/usecases/compute_spend_projection_usecase.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/analytics/analytics_empty_state.dart';
import '../widgets/analytics/analytics_habits_tab.dart';
import '../widgets/analytics/analytics_overview_tab.dart';
import '../widgets/analytics/analytics_segmented_tabs.dart';
import '../widgets/analytics/analytics_trends_tab.dart';
import '../widgets/analytics_period_sheet.dart';
import '../widgets/stacked_balance_card_deck.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  final ScrollController _scrollController = ScrollController();
  AnalyticsTab _activeTab = AnalyticsTab.overview;
  bool _introPromptInFlight = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeShowWeeklyReportIntro();
  }

  void _maybeShowWeeklyReportIntro() {
    if (_introPromptInFlight || !mounted) return;
    final isVisible = TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true);
    if (!isVisible) return;

    final reminder = ref.read(weeklyReportReminderProvider);
    if (!reminder.hasUnseenReport) return;

    _introPromptInFlight = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _introPromptInFlight = false;
        return;
      }
      final stillVisible = TickerMode.valuesOf(context).enabled &&
          (ModalRoute.of(context)?.isCurrent ?? true);
      if (!stillVisible) {
        _introPromptInFlight = false;
        return;
      }
      final latestReminder = ref.read(weeklyReportReminderProvider);
      if (!latestReminder.hasUnseenReport) {
        _introPromptInFlight = false;
        return;
      }

      final ds = MihuuDesignSystem.of(context);
      final isEn =
          ref.read(userProfileProvider).language == AppLanguage.en;
      final shouldOpenReport = await showWeeklyReportIntroOverlay(
        context,
        character: ds.mascotCharacter,
        isEn: isEn,
      );
      final reportKey = latestReminder.activeReportKey;
      await ref.read(weeklyReportReminderProvider.notifier).markSeen();
      _introPromptInFlight = false;
      if (shouldOpenReport && mounted) {
        final route = reportKey != null
            ? '/rapor-mingguan?date=$reportKey'
            : '/rapor-mingguan';
        await context.push(route);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
  Widget build(BuildContext context) {
    ref.listen(shellTabRetapProvider, (_, next) {
      if (next.tabId == BottomNavTabId.dashboard) {
        _scrollToTop();
      }
    });
    ref.listen(weeklyReportReminderProvider, (previous, next) {
      if (next.hasUnseenReport && !(previous?.hasUnseenReport ?? false)) {
        _maybeShowWeeklyReportIntro();
      }
    });

    final showWeeklyReportBadge = ref.watch(
      weeklyReportReminderProvider.select((s) => s.showTopRightBadge),
    );
    final hasUnreadReport = ref.watch(
      weeklyReportReminderProvider.select((s) => s.hasAnyUnread),
    );

    final period = ref.watch(analyticsPeriodFilterProvider);
    final selectedCardId = ref.watch(selectedAnalyticsCardProvider);
    final cards = ref.watch(cardsListProvider).value ?? const <CardEntity>[];
    final selectedCard = selectedCardId == null
        ? null
        : cards.where((c) => c.id == selectedCardId).firstOrNull;

    final now = DateTime.now();
    final isCurrentPeriod = period.isCurrentPeriod(now);
    final periodStart = period.startDate(now);
    final periodEndInclusive = period.endDateInclusive(now);
    final periodEndExclusive = period.endExclusive(now);
    final anchorMonth = DateTime(period.anchorDate.year, period.anchorDate.month);

    final hideAmount = ref.watch(
      userProfileProvider.select((p) => p.balanceHidden),
    );
    final reduceMotion = ref.watch(
      userProfileProvider.select((p) => p.reduceMotion),
    );
    final weekStartsOnMonday = ref.watch(
      userProfileProvider.select((p) => p.weekStartsOnMonday),
    );
    final language = ref.watch(
      userProfileProvider.select((p) => p.language),
    );
    final strings = AppStrings.of(language);
    final periodLabel = formatAnalyticsPeriodLabel(
      period: period,
      strings: strings,
      localeCode: language.localeCode,
    );

    final analyticsAsync = ref.watch(dashboardFilteredAnalyticsProvider);
    final filteredTxAsync = ref.watch(dashboardFilteredTransactionsProvider);
    final periodAllTxAsync = ref.watch(
      transactionsInRangeProvider(
        start: periodStart,
        end: periodEndExclusive,
      ),
    );
    final periodAllTx =
        periodAllTxAsync.value ?? const <TransactionEntity>[];

    final previousPeriod = period.canStep ? period.previous() : null;
    final previousPeriodLabel = previousPeriod == null
        ? null
        : formatAnalyticsPeriodLabel(
            period: previousPeriod,
            strings: strings,
            localeCode: language.localeCode,
          );
    final previousTxAsync = previousPeriod == null
        ? null
        : ref.watch(
            transactionsInRangeProvider(
              start: previousPeriod.startDate(now),
              end: previousPeriod.endExclusive(now),
            ),
          );
    final previousFilteredTx = previousTxAsync?.value
            ?.where(
              (tx) => selectedCardId == null || tx.cardId == selectedCardId,
            )
            .toList(growable: false) ??
        const <TransactionEntity>[];
    final periodComparison = previousPeriod == null
        ? null
        : const ComputePeriodComparisonUseCase().call(
            currentTransactions:
                filteredTxAsync.value ?? const <TransactionEntity>[],
            previousTransactions: previousFilteredTx,
          );

    DateTime? allTimeEarliest;
    DateTime? allTimeLatest;
    if (periodAllTx.isNotEmpty) {
      allTimeEarliest = periodAllTx.first.occurredAt;
      allTimeLatest = periodAllTx.first.occurredAt;
      for (final tx in periodAllTx) {
        if (tx.occurredAt.isBefore(allTimeEarliest!)) {
          allTimeEarliest = tx.occurredAt;
        }
        if (tx.occurredAt.isAfter(allTimeLatest!)) {
          allTimeLatest = tx.occurredAt;
        }
      }
    }

    final periodRangeSubtitle = formatAnalyticsPeriodRangeSubtitle(
      period: period,
      localeCode: language.localeCode,
      now: now,
      allTimeEarliest: allTimeEarliest,
      allTimeLatest: allTimeLatest,
    );

    final budgetSummaryAsync = ref.watch(
      analyticsBudgetSummaryProvider(
        year: anchorMonth.year,
        month: anchorMonth.month,
      ),
    );
    final yearTxAsync = ref.watch(
      transactionsInRangeProvider(
        start: DateTime(anchorMonth.year - 1, 1, 1),
        end: DateTime(anchorMonth.year + 2, 1, 1),
      ),
    );
    final monthsWithData = <String>{
      for (final tx in yearTxAsync.value ?? const [])
        '${tx.occurredAt.year}-${tx.occurredAt.month.toString().padLeft(2, '0')}',
    };

    var allIncome = 0;
    var allExpense = 0;
    final cardIncome = <int, int>{};
    final cardExpense = <int, int>{};
    for (final tx in periodAllTx) {
      final cid = tx.cardId;
      if (tx.type == TransactionKind.income) {
        if (!tx.nature.countsAsIncome) continue;
        allIncome += tx.amount;
        cardIncome[cid] = (cardIncome[cid] ?? 0) + tx.amount;
      } else {
        if (!tx.nature.countsAsSpending) continue;
        allExpense += tx.amount;
        cardExpense[cid] = (cardExpense[cid] ?? 0) + tx.amount;
      }
    }

    final deckItems = <BalanceDeckItem>[
      BalanceDeckItem(
        id: null,
        title: strings.analyticsAllCards,
        monthLabel: periodLabel,
        balance: allIncome - allExpense,
        totalIncome: allIncome,
        totalExpense: allExpense,
        badgeIcon: LucideIcons.layers,
      ),
      for (final card in cards)
        () {
          final inc = cardIncome[card.id] ?? 0;
          final exp = cardExpense[card.id] ?? 0;
          return BalanceDeckItem(
            id: card.id,
            title: card.name,
            monthLabel: periodLabel,
            balance: inc - exp,
            totalIncome: inc,
            totalExpense: exp,
            badgeIcon: cardIconFromKey(card.iconKey),
            accentColor: Color(card.colorHex),
          );
        }(),
    ];
    final activeDeckIndex = () {
      if (selectedCardId == null) return 0;
      final idx = deckItems.indexWhere((item) => item.id == selectedCardId);
      return idx >= 0 ? idx : 0;
    }();

    void openHistory({TransactionKind? type}) {
      ref.read(historyFilterProvider.notifier).setFilter(
            TransactionFilter(
              cardId: selectedCardId,
              type: type,
              startDate: periodStart,
              endDate: periodEndInclusive,
            ),
          );
      context.push('/riwayat');
    }

    return MihuuThemedScaffold(
      body: Stack(
        children: [
          Column(
            children: [
              MihuuHeader(
                title: strings.dashboardTitle,
                subtitle: strings.dashboardSubtitle,
                trailing: showWeeklyReportBadge
                    ? _WeeklyReportNotificationButton(
                        tooltip: language == AppLanguage.en
                            ? 'Notifications'
                            : 'Notifikasi',
                        showDot: hasUnreadReport,
                        onTap: () => context.push('/notifikasi-laporan'),
                      )
                    : null,
              ),
              _AnalyticsPeriodBar(
                label: periodLabel,
                subtitle: periodRangeSubtitle,
                canStep: period.canStep,
                previousTooltip: strings.previousMonth,
                nextTooltip: strings.nextMonth,
                onTapLabel: () async {
                  final picked = await showAnalyticsPeriodSheet(
                    context,
                    initialPeriod: period,
                    monthsWithData: monthsWithData,
                  );
                  if (picked != null) {
                    ref
                        .read(analyticsPeriodFilterProvider.notifier)
                        .setPeriod(picked);
                  }
                },
                onPrevious: () {
                  HapticFeedback.selectionClick();
                  ref.read(analyticsPeriodFilterProvider.notifier).previous();
                },
                onNext: () {
                  HapticFeedback.selectionClick();
                  ref.read(analyticsPeriodFilterProvider.notifier).next();
                },
              ),
              AnalyticsSegmentedTabs(
                activeTab: _activeTab,
                overviewLabel: strings.analyticsTabOverview,
                trendsLabel: strings.analyticsTabTrends,
                habitsLabel: strings.analyticsTabHabits,
                onChanged: (nextTab) {
                  setState(() => _activeTab = nextTab);
                  _scrollToTop();
                },
              ),
              Expanded(
                child: analyticsAsync.when(
                  loading: () => const MihuuAnalyticsSkeleton(),
                  error: (error, stackTrace) => MihuuErrorState(
                    message: strings.analyticsLoadError,
                    error: error,
                    stackTrace: stackTrace,
                    contextLabel: 'while loading analytics summary',
                    onRetry: () {
                      ref.invalidate(
                        transactionsInRangeProvider(
                          start: periodStart,
                          end: periodEndExclusive,
                        ),
                      );
                    },
                  ),
                  data: (analytics) {
                    final filteredTxs =
                        filteredTxAsync.value ?? const <TransactionEntity>[];

                    if (analytics.totalCount == 0 && periodAllTx.isEmpty) {
                      return AnalyticsEmptyState(
                        title: strings.analyticsEmptyTitle,
                        subtitle: strings.analyticsEmptySubtitle,
                        recordLabel: strings.analyticsActionRecord,
                        onRecord: () => showTransactionFormSheet(context),
                        resetPeriodLabel:
                            isCurrentPeriod ? null : strings.analyticsResetToday,
                        onResetPeriod: isCurrentPeriod
                            ? null
                            : () {
                                ref
                                    .read(analyticsPeriodFilterProvider.notifier)
                                    .resetToCurrentMonth();
                              },
                      );
                    }

                    final recurring =
                        ref.watch(recurringListProvider).value ??
                            const <RecurringTransactionEntity>[];
                    final subscriptions =
                        ref.watch(subscriptionsProvider).value ??
                            const <SubscriptionEntity>[];
                    final projection = filteredTxAsync.hasValue
                        ? const ComputeSpendProjectionUseCase().call(
                            period: period,
                            transactions: filteredTxs,
                            now: now,
                            budgetLimit:
                                period.isSingleMonth && selectedCard == null
                                    ? budgetSummaryAsync.value?.totalLimit
                                    : null,
                            recurring: recurring,
                            subscriptions: subscriptions,
                            filterCardId: selectedCardId,
                          )
                        : null;
                    final healthScore =
                        FinancialHealthScoreCalculator.calculate(
                      totalIncome: analytics.totalIncome,
                      totalExpense: analytics.totalExpense,
                      totalBudgetLimit:
                          period.isSingleMonth && selectedCard == null
                              ? (budgetSummaryAsync.value?.totalLimit ?? 0)
                              : 0,
                      totalBudgetSpent:
                          period.isSingleMonth && selectedCard == null
                              ? (budgetSummaryAsync.value?.totalSpent ?? 0)
                              : 0,
                      overBudgetCount:
                          period.isSingleMonth && selectedCard == null
                              ? (budgetSummaryAsync.value?.overBudgetCount ?? 0)
                              : 0,
                      transactions: filteredTxs,
                    );

                    return MihuuHideOnScrollListener(
                      child: AnimatedSwitcher(
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        child: switch (_activeTab) {
                          AnalyticsTab.overview => AnalyticsOverviewTab(
                              key: const ValueKey('tab_overview'),
                              scrollController: _scrollController,
                              deckItems: deckItems,
                              activeDeckIndex: activeDeckIndex,
                              reduceMotion: reduceMotion,
                              onSelectedDeckIndexChanged: (nextIndex) {
                                if (nextIndex < 0 ||
                                    nextIndex >= deckItems.length) {
                                  return;
                                }
                                ref
                                    .read(
                                      selectedAnalyticsCardProvider.notifier,
                                    )
                                    .select(deckItems[nextIndex].id);
                              },
                              onTapCard: () => openHistory(),
                              onTapIncome: () =>
                                  openHistory(type: TransactionKind.income),
                              onTapExpense: () =>
                                  openHistory(type: TransactionKind.expense),
                              analytics: analytics,
                              transactions: filteredTxs,
                              anchorMonth: anchorMonth,
                              selectedCardId: selectedCardId,
                              periodStart: periodStart,
                              periodEndInclusive: periodEndInclusive,
                              hideAmount: hideAmount,
                              isSingleMonth: period.isSingleMonth,
                              budgetLabel: strings.budgetStatus,
                              budgetOverCount:
                                  budgetSummaryAsync.value?.overBudgetCount ??
                                      0,
                              wrappedLabel: 'Wrapped',
                              historyLabel: strings.historyShortcutTitle,
                              onOpenBudget: () => context.go('/budget'),
                              onOpenWrapped: () => context.push('/wrapped'),
                              onOpenHistory: () => openHistory(),
                              periodComparison: periodComparison,
                              previousPeriodLabel: previousPeriodLabel,
                            ),
                          AnalyticsTab.trends => AnalyticsTrendsTab(
                              key: const ValueKey('tab_trends'),
                              scrollController: _scrollController,
                              anchorMonth: anchorMonth,
                              isSingleMonth: period.isSingleMonth,
                              periodStart: periodStart,
                              periodEndInclusive: periodEndInclusive,
                              selectedCardId: selectedCardId,
                              transactions: filteredTxs,
                              hideAmount: hideAmount,
                              weekStartsOnMonday: weekStartsOnMonday,
                              projection: projection,
                            ),
                          AnalyticsTab.habits => AnalyticsHabitsTab(
                              key: const ValueKey('tab_habits'),
                              scrollController: _scrollController,
                              healthScore: healthScore,
                              analytics: analytics,
                              transactions: filteredTxs,
                              periodAllTransactions: periodAllTx,
                              selectedCardId: selectedCardId,
                              hideAmount: hideAmount,
                              advancedTitle: strings.analyticsAdvancedToggle,
                              advancedSubtitle:
                                  strings.analyticsAdvancedSubtitle,
                              periodComparison: periodComparison,
                            ),
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          Positioned(
            bottom: MihuuBottomNav.visualHeight +
                MediaQuery.viewPaddingOf(context).bottom +
                12,
            left: 0,
            right: 0,
            child: Center(
              child: JumpToTodayPill(
                visible: !isCurrentPeriod,
                onTap: () {
                  ref
                      .read(analyticsPeriodFilterProvider.notifier)
                      .resetToCurrentMonth();
                  _scrollToTop();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsPeriodBar extends StatelessWidget {
  const _AnalyticsPeriodBar({
    required this.label,
    required this.canStep,
    required this.previousTooltip,
    required this.nextTooltip,
    required this.onTapLabel,
    required this.onPrevious,
    required this.onNext,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool canStep;
  final String previousTooltip;
  final String nextTooltip;
  final VoidCallback onTapLabel;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.72),
            width: ds.borderWidth,
          ),
        ),
        child: Row(
          children: [
            if (canStep)
              MihuuIconButton(
                tooltip: previousTooltip,
                icon: LucideIcons.chevronLeft,
                size: 34,
                iconSize: 20,
                bordered: false,
                backgroundColor: Colors.transparent,
                onPressed: onPrevious,
              )
            else
              const SizedBox(width: 34, height: 34),
            Expanded(
              child: MihuuPressable(
                onTap: onTapLabel,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 1),
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (canStep)
              MihuuIconButton(
                tooltip: nextTooltip,
                icon: LucideIcons.chevronRight,
                size: 34,
                iconSize: 20,
                bordered: false,
                backgroundColor: Colors.transparent,
                onPressed: onNext,
              )
            else
              const SizedBox(width: 34, height: 34),
          ],
        ),
      ),
    );
  }
}

class _WeeklyReportNotificationButton extends StatelessWidget {
  const _WeeklyReportNotificationButton({
    required this.tooltip,
    required this.showDot,
    required this.onTap,
  });

  final String tooltip;
  final bool showDot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        MihuuIconButton(
          tooltip: tooltip,
          icon: LucideIcons.bell,
          size: 40,
          iconSize: 19,
          onPressed: onTap,
        ),
        if (showDot)
          Positioned(
            top: 5,
            right: 5,
            child: IgnorePointer(
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: ds.expenseColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ds.cardBackground,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
