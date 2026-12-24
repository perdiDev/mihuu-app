import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/router/bottom_nav_config.dart';
import '../../../../core/router/bottom_nav_visibility_provider.dart';
import '../../../../core/router/shell_retap_provider.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/gentle_coach_mark.dart';
import '../../../../core/widgets/jump_to_today_pill.dart';
import '../../../../core/widgets/mihuu_error_state.dart';
import '../../../../core/widgets/mihuu_skeleton.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/month_year_grid_picker.dart';
import '../../../budget/presentation/providers/budget_providers.dart';
import '../../../micro_leak/presentation/widgets/micro_leak_card.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/usecases/compute_financial_health_score.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/balance_summary_card.dart';
import '../widgets/calendar_heatmap_card.dart';
import '../widgets/category_breakdown_card.dart';
import '../widgets/daily_trend_scrub_chart.dart';
import '../widgets/financial_health_score_card.dart';
import '../widgets/month_compare_card.dart';
import '../widgets/mood_breakdown_card.dart';
import '../widgets/spending_clock_card.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  final ScrollController _scrollController = ScrollController();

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

    final selectedMonth = ref.watch(selectedMonthProvider);
    final now = DateTime.now();
    final isCurrentMonth =
        selectedMonth.year == now.year && selectedMonth.month == now.month;
    final profile = ref.watch(userProfileProvider);
    final hideAmount = profile.balanceHidden;
    final strings = AppStrings.of(profile.language);
    final monthFormat = DateFormat('MMMM yyyy', profile.language.localeCode);
    final analyticsAsync = ref.watch(
      monthlyDashboardAnalyticsProvider(
        year: selectedMonth.year,
        month: selectedMonth.month,
      ),
    );
    final budgetSummaryAsync = ref.watch(
      monthlyBudgetSummaryProvider(
        year: selectedMonth.year,
        month: selectedMonth.month,
      ),
    );
    final monthTxAsync = ref.watch(
      monthlyTransactionsProvider(
        year: selectedMonth.year,
        month: selectedMonth.month,
      ),
    );
    final yearTxAsync = ref.watch(
      transactionsInRangeProvider(
        start: DateTime(selectedMonth.year - 1, 1, 1),
        end: DateTime(selectedMonth.year + 2, 1, 1),
      ),
    );
    final monthsWithData = <String>{
      for (final tx in yearTxAsync.value ?? const [])
        '${tx.occurredAt.year}-${tx.occurredAt.month.toString().padLeft(2, '0')}',
    };
    final monthLabel = monthFormat.format(selectedMonth);

    return MihuuThemedScaffold(
      body: Stack(
        children: [
          Column(
        children: [
          MihuuHeader(
            title: strings.dashboardTitle,
            subtitle: strings.dashboardSubtitle,
          ),
          _AnalyticsMonthBar(
            label: monthLabel,
            previousTooltip: strings.previousMonth,
            nextTooltip: strings.nextMonth,
            onTapLabel: () async {
              final picked = await showMonthYearGridPicker(
                context,
                initialMonth: selectedMonth,
                monthsWithData: monthsWithData,
              );
              if (picked != null) {
                ref.read(selectedMonthProvider.notifier).setMonth(picked);
              }
            },
            onPrevious: () {
              HapticFeedback.selectionClick();
              ref.read(selectedMonthProvider.notifier).previousMonth();
            },
            onNext: () {
              HapticFeedback.selectionClick();
              ref.read(selectedMonthProvider.notifier).nextMonth();
            },
          ),
          GentleCoachMark(
            markKey: 'analytics_month_gestures',
            icon: LucideIcons.calendarRange,
            message: strings.analyticsMonthGestureTip,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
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
                    monthlyTransactionsProvider(
                      year: selectedMonth.year,
                      month: selectedMonth.month,
                    ),
                  );
                },
              ),
              data: (analytics) => MihuuHideOnScrollListener(
                child: ListView(
                key: const PageStorageKey<String>('analytics_scroll'),
                controller: _scrollController,
                padding: const EdgeInsets.only(top: 4, bottom: 140),
                children: [
                  GestureDetector(
                    onHorizontalDragEnd: (details) {
                      final vx = details.primaryVelocity ?? 0;
                      if (vx < -220) {
                        HapticFeedback.selectionClick();
                        ref.read(selectedMonthProvider.notifier).nextMonth();
                      } else if (vx > 220) {
                        HapticFeedback.selectionClick();
                        ref
                            .read(selectedMonthProvider.notifier)
                            .previousMonth();
                      }
                    },
                    child: BalanceSummaryCard(
                      monthLabel: monthLabel,
                      balance: analytics.netBalance,
                      totalIncome: analytics.totalIncome,
                      totalExpense: analytics.totalExpense,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (monthTxAsync.hasValue) ...[
                    FinancialHealthScoreCard(
                      score: FinancialHealthScoreCalculator.calculate(
                        totalIncome: analytics.totalIncome,
                        totalExpense: analytics.totalExpense,
                        totalBudgetLimit:
                            budgetSummaryAsync.value?.totalLimit ?? 0,
                        totalBudgetSpent:
                            budgetSummaryAsync.value?.totalSpent ?? 0,
                        overBudgetCount:
                            budgetSummaryAsync.value?.overBudgetCount ?? 0,
                        transactions: monthTxAsync.value ?? const [],
                      ),
                    ),
                    const SizedBox(height: 16),
                    MicroLeakCard(
                      transactions: monthTxAsync.value ?? const [],
                      hideAmount: ref.watch(
                        userProfileProvider.select((s) => s.balanceHidden),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _QuickStatsRow(
                    totalRecordsLabel: strings.totalRecords,
                    transactionCountLabel: strings.transactionCount(
                      analytics.incomeCount + analytics.expenseCount,
                    ),
                    topCategoryLabel: strings.topCategory,
                    topCategoryName:
                        analytics.topExpenseCategory?.categoryName ?? '-',
                  ),
                  const SizedBox(height: 16),
                  CategoryBreakdownCard(
                    breakdown: analytics.expenseBreakdown,
                    transactions: monthTxAsync.value ?? const [],
                    hideAmount: hideAmount,
                  ),
                  const SizedBox(height: 16),
                  monthTxAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (txs) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          DailyTrendScrubChart(
                            year: selectedMonth.year,
                            month: selectedMonth.month,
                            transactions: txs,
                            hideAmount: hideAmount,
                          ),
                          const SizedBox(height: 16),
                          MonthCompareCard(
                            initialBaseMonth: selectedMonth,
                            hideAmount: hideAmount,
                          ),
                          const SizedBox(height: 16),
                          CalendarHeatmapCard(
                            year: selectedMonth.year,
                            month: selectedMonth.month,
                            transactions: txs,
                            weekStartsOnMonday: ref.watch(
                              userProfileProvider
                                  .select((s) => s.weekStartsOnMonday),
                            ),
                          ),
                          const SizedBox(height: 16),
                          MoodBreakdownCard(transactions: txs),
                          const SizedBox(height: 16),
                          SpendingClockCard(transactions: txs),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _WrappedShortcutCard(
                    subtitle: strings.wrappedShortcutSubtitle(monthLabel),
                    onTap: () => context.push('/wrapped'),
                  ),
                  const SizedBox(height: 16),
                  budgetSummaryAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (budgetSummary) => _BudgetSnapshotCard(
                      title: strings.budgetStatus,
                      subtitle: budgetSummary.items.isNotEmpty
                          ? strings.budgetStatusUsed(
                              budgetSummary.overallPercent,
                              CurrencyFormatter.format(
                                budgetSummary.totalSpent,
                              ),
                              CurrencyFormatter.format(
                                budgetSummary.totalLimit,
                              ),
                            )
                          : strings.budgetStatusEmpty,
                      overBudgetCount: budgetSummary.overBudgetCount,
                      onOpenBudget: () => context.go('/budget'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _HistoryShortcutCard(
                    title: strings.historyShortcutTitle,
                    subtitle:
                        strings.historyShortcutSubtitle(analytics.totalCount),
                    onTap: () => context.push('/riwayat'),
                  ),
                ],
              ),
              ),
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
                visible: !isCurrentMonth,
                onTap: () {
                  ref
                      .read(selectedMonthProvider.notifier)
                      .setMonth(DateTime(now.year, now.month));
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

class _AnalyticsMonthBar extends StatelessWidget {
  const _AnalyticsMonthBar({
    required this.label,
    required this.previousTooltip,
    required this.nextTooltip,
    required this.onTapLabel,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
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
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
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
            MihuuIconButton(
              tooltip: previousTooltip,
              icon: LucideIcons.chevronLeft,
              size: 34,
              iconSize: 20,
              bordered: false,
              backgroundColor: Colors.transparent,
              onPressed: onPrevious,
            ),
            Expanded(
              child: MihuuPressable(
                onTap: onTapLabel,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Center(
                    child: Text(
                      label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            MihuuIconButton(
              tooltip: nextTooltip,
              icon: LucideIcons.chevronRight,
              size: 34,
              iconSize: 20,
              bordered: false,
              backgroundColor: Colors.transparent,
              onPressed: onNext,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickStatsRow extends StatelessWidget {
  const _QuickStatsRow({
    required this.totalRecordsLabel,
    required this.transactionCountLabel,
    required this.topCategoryLabel,
    required this.topCategoryName,
  });

  final String totalRecordsLabel;
  final String transactionCountLabel;
  final String topCategoryLabel;
  final String topCategoryName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: MihuuSurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    totalRecordsLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    transactionCountLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: MihuuSurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    topCategoryLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    topCategoryName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetSnapshotCard extends StatelessWidget {
  const _BudgetSnapshotCard({
    required this.title,
    required this.subtitle,
    required this.overBudgetCount,
    required this.onOpenBudget,
  });

  final String title;
  final String subtitle;
  final int overBudgetCount;
  final VoidCallback onOpenBudget;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isOver = overBudgetCount > 0;

    return MihuuPressable(
      onTap: onOpenBudget,
      pressedScale: 0.985,
      child: MihuuSurfaceCard(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: (isOver ? ds.expenseColor : theme.colorScheme.primary)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                LucideIcons.chartPie,
                size: 21,
                color: isOver ? ds.expenseColor : theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isOver
                          ? ds.expenseColor
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _WrappedShortcutCard extends StatelessWidget {
  const _WrappedShortcutCard({
    required this.subtitle,
    required this.onTap,
  });

  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.985,
      child: MihuuSurfaceCard(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                LucideIcons.sparkles,
                size: 20,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mihuu Wrapped',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryShortcutCard extends StatelessWidget {
  const _HistoryShortcutCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.985,
      child: MihuuSurfaceCard(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                LucideIcons.receipt,
                size: 20,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
