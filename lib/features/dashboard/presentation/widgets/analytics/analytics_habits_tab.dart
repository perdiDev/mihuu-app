import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../../core/widgets/mihuu_ui.dart';
import '../../../../micro_leak/presentation/widgets/micro_leak_card.dart';
import '../../../../transactions/domain/entities/transaction_entity.dart';
import '../../../domain/entities/dashboard_analytics.dart';
import '../../../domain/usecases/compute_financial_health_score.dart';
import '../../../domain/usecases/compute_mihuu_insights_usecase.dart';
import '../../../domain/usecases/compute_period_comparison_usecase.dart';
import '../../../domain/usecases/generate_dashboard_insights_usecase.dart';
import '../card_distribution_card.dart';
import '../financial_health_score_card.dart';
import '../insight_highlights_card.dart';
import '../mood_breakdown_card.dart';
import '../spending_clock_card.dart';
import '../tag_breakdown_card.dart';
import '../top_merchants_card.dart';
import '../worth_it_summary_card.dart';

/// Habits & insights tab ("Pola"): answers "Why am I spending like this?"
/// with niche metrics tucked inside a collapsed progressive-disclosure section.
class AnalyticsHabitsTab extends StatelessWidget {
  const AnalyticsHabitsTab({
    super.key,
    required this.scrollController,
    required this.healthScore,
    required this.analytics,
    required this.transactions,
    required this.periodAllTransactions,
    required this.selectedCardId,
    required this.hideAmount,
    required this.advancedTitle,
    required this.advancedSubtitle,
    this.periodComparison,
  });

  final ScrollController scrollController;
  final FinancialHealthScore healthScore;
  final DashboardAnalytics analytics;
  final List<TransactionEntity> transactions;
  final List<TransactionEntity> periodAllTransactions;
  final int? selectedCardId;
  final bool hideAmount;
  final String advancedTitle;
  final String advancedSubtitle;
  final PeriodComparisonResult? periodComparison;

  @override
  Widget build(BuildContext context) {
    final insights = const GenerateDashboardInsightsUseCase().call(
      analytics: analytics,
      transactions: transactions,
      comparison: periodComparison,
    );
    final topMerchants = const GenerateDashboardInsightsUseCase()
        .computeTopMerchants(transactions);
    final cardDistributions = const ComputeMihuuInsightsUseCase()
        .computeCardDistribution(periodAllTransactions);

    return ListView(
      key: const PageStorageKey<String>('analytics_habits_scroll'),
      controller: scrollController,
      padding: const EdgeInsets.only(top: 4, bottom: 140),
      children: [
        FinancialHealthScoreCard(score: healthScore),
        const SizedBox(height: 16),
        InsightHighlightsCard(insights: insights),
        const SizedBox(height: 16),
        MicroLeakCard(
          transactions: transactions,
          hideAmount: hideAmount,
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              TopMerchantsCard(
                merchants: topMerchants,
                hideAmount: hideAmount,
              ),
              if (selectedCardId == null) ...[
                const SizedBox(height: 16),
                CardDistributionCard(
                  distributions: cardDistributions,
                  hideAmount: hideAmount,
                ),
              ],
              const SizedBox(height: 16),
              _CollapsibleAdvancedInsights(
                title: advancedTitle,
                subtitle: advancedSubtitle,
                transactions: transactions,
                hideAmount: hideAmount,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CollapsibleAdvancedInsights extends StatefulWidget {
  const _CollapsibleAdvancedInsights({
    required this.title,
    required this.subtitle,
    required this.transactions,
    required this.hideAmount,
  });

  final String title;
  final String subtitle;
  final List<TransactionEntity> transactions;
  final bool hideAmount;

  @override
  State<_CollapsibleAdvancedInsights> createState() =>
      _CollapsibleAdvancedInsightsState();
}

class _CollapsibleAdvancedInsightsState
    extends State<_CollapsibleAdvancedInsights> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const mihuuInsights = ComputeMihuuInsightsUseCase();

    return Column(
      children: [
        MihuuPressable(
          onTap: () => setState(() => _expanded = !_expanded),
          pressedScale: 0.985,
          child: MihuuSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    LucideIcons.sparkles,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    LucideIcons.chevronDown,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _expanded
              ? Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Column(
                    children: [
                      MoodBreakdownCard(transactions: widget.transactions),
                      const SizedBox(height: 16),
                      WorthItSummaryCard(
                        summary: mihuuInsights
                            .computeWorthIt(widget.transactions),
                        hideAmount: widget.hideAmount,
                      ),
                      const SizedBox(height: 16),
                      TagBreakdownCard(
                        tags: mihuuInsights
                            .computeTagBreakdown(widget.transactions),
                        hideAmount: widget.hideAmount,
                      ),
                      const SizedBox(height: 16),
                      SpendingClockCard(transactions: widget.transactions),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
