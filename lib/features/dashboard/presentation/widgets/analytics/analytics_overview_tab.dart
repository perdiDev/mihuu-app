import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/mihuu_design_system.dart';
import '../../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../../core/widgets/mihuu_ui.dart';
import '../../../../transactions/domain/entities/transaction_entity.dart';
import '../../../domain/entities/dashboard_analytics.dart';
import '../../../domain/usecases/compute_period_comparison_usecase.dart';
import '../cashflow_bar_chart_card.dart';
import '../category_breakdown_card.dart';
import '../key_metrics_grid.dart';
import '../period_comparison_card.dart';
import '../stacked_balance_card_deck.dart';

/// Overview tab ("Ringkasan"): answers "How am I doing?" in 5 seconds.
class AnalyticsOverviewTab extends StatelessWidget {
  const AnalyticsOverviewTab({
    super.key,
    required this.scrollController,
    required this.deckItems,
    required this.activeDeckIndex,
    required this.reduceMotion,
    required this.onSelectedDeckIndexChanged,
    required this.onTapCard,
    required this.onTapIncome,
    required this.onTapExpense,
    required this.analytics,
    required this.transactions,
    required this.anchorMonth,
    this.selectedCardId,
    required this.periodStart,
    required this.periodEndInclusive,
    required this.hideAmount,
    required this.isSingleMonth,
    required this.budgetLabel,
    required this.budgetOverCount,
    required this.wrappedLabel,
    required this.historyLabel,
    required this.onOpenBudget,
    required this.onOpenWrapped,
    required this.onOpenHistory,
    this.periodComparison,
    this.previousPeriodLabel,
  });

  final ScrollController scrollController;
  final List<BalanceDeckItem> deckItems;
  final int activeDeckIndex;
  final bool reduceMotion;
  final ValueChanged<int> onSelectedDeckIndexChanged;
  final VoidCallback onTapCard;
  final VoidCallback onTapIncome;
  final VoidCallback onTapExpense;
  final DashboardAnalytics analytics;
  final List<TransactionEntity> transactions;
  final DateTime anchorMonth;
  final int? selectedCardId;
  final DateTime periodStart;
  final DateTime periodEndInclusive;
  final bool hideAmount;
  final bool isSingleMonth;
  final String budgetLabel;
  final int budgetOverCount;
  final String wrappedLabel;
  final String historyLabel;
  final VoidCallback onOpenBudget;
  final VoidCallback onOpenWrapped;
  final VoidCallback onOpenHistory;
  final PeriodComparisonResult? periodComparison;
  final String? previousPeriodLabel;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const PageStorageKey<String>('analytics_overview_scroll'),
      controller: scrollController,
      padding: const EdgeInsets.only(top: 4, bottom: 140),
      children: [
        StackedBalanceCardDeck(
          items: deckItems,
          selectedIndex: activeDeckIndex,
          reduceMotion: reduceMotion,
          onSelectedIndexChanged: onSelectedDeckIndexChanged,
          onTapCard: onTapCard,
          onTapIncome: onTapIncome,
          onTapExpense: onTapExpense,
        ),
        const SizedBox(height: 16),
        KeyMetricsGrid(
          totalIncome: analytics.totalIncome,
          totalExpense: analytics.totalExpense,
          transactions: transactions,
          periodStart: periodStart,
          periodEndInclusive: periodEndInclusive,
          hideAmount: hideAmount,
        ),
        const SizedBox(height: 16),
        CashflowBarChartCard(
          anchorMonth: anchorMonth,
          selectedCardId: selectedCardId,
          hideAmount: hideAmount,
          margin: const EdgeInsets.symmetric(horizontal: 16),
        ),
        const SizedBox(height: 16),
        CategoryBreakdownCard(
          breakdown: analytics.expenseBreakdown,
          incomeBreakdown: analytics.incomeBreakdown,
          transactions: transactions,
          hideAmount: hideAmount,
        ),
        if (periodComparison != null &&
            previousPeriodLabel != null &&
            periodComparison!.hasPreviousData) ...[
          const SizedBox(height: 16),
          PeriodComparisonCard(
            comparison: periodComparison!,
            previousPeriodLabel: previousPeriodLabel!,
            hideAmount: hideAmount,
          ),
        ],
        const SizedBox(height: 16),
        _AnalyticsShortcutStrip(
          showWrapped: isSingleMonth,
          budgetLabel: budgetLabel,
          budgetOverCount: budgetOverCount,
          wrappedLabel: wrappedLabel,
          historyLabel: historyLabel,
          onOpenBudget: onOpenBudget,
          onOpenWrapped: onOpenWrapped,
          onOpenHistory: onOpenHistory,
        ),
      ],
    );
  }
}

class _AnalyticsShortcutStrip extends StatelessWidget {
  const _AnalyticsShortcutStrip({
    required this.showWrapped,
    required this.budgetLabel,
    required this.budgetOverCount,
    required this.wrappedLabel,
    required this.historyLabel,
    required this.onOpenBudget,
    required this.onOpenWrapped,
    required this.onOpenHistory,
  });

  final bool showWrapped;
  final String budgetLabel;
  final int budgetOverCount;
  final String wrappedLabel;
  final String historyLabel;
  final VoidCallback onOpenBudget;
  final VoidCallback onOpenWrapped;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (showWrapped) ...[
            Expanded(
              child: _ShortcutTile(
                icon: LucideIcons.chartPie,
                iconColor:
                    budgetOverCount > 0 ? ds.expenseColor : theme.colorScheme.primary,
                label: budgetLabel,
                onTap: onOpenBudget,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ShortcutTile(
                icon: LucideIcons.sparkles,
                iconColor: theme.colorScheme.primary,
                label: wrappedLabel,
                onTap: onOpenWrapped,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: _ShortcutTile(
              icon: LucideIcons.scrollText,
              iconColor: theme.colorScheme.primary,
              label: historyLabel,
              onTap: onOpenHistory,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.97,
      child: MihuuSurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
