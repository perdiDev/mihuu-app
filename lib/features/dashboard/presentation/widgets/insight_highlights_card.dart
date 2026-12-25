import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../domain/usecases/generate_dashboard_insights_usecase.dart';

/// Displays concise, rule-based highlights derived from local transactions.
class InsightHighlightsCard extends StatelessWidget {
  const InsightHighlightsCard({
    super.key,
    required this.insights,
  });

  final List<DashboardInsightItem> insights;

  @override
  Widget build(BuildContext context) {
    if (insights.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuSurfaceCard(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.sparkles,
                size: 16,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Sorotan Pola',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < insights.length; i++) ...[
            _InsightRow(
              item: insights[i],
              positiveColor: ds.incomeColor,
              warningColor: ds.expenseColor,
              neutralColor: theme.colorScheme.primary,
            ),
            if (i < insights.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.item,
    required this.positiveColor,
    required this.warningColor,
    required this.neutralColor,
  });

  final DashboardInsightItem item;
  final Color positiveColor;
  final Color warningColor;
  final Color neutralColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (Color color, IconData icon) = switch (item.tone) {
      DashboardInsightTone.positive => (
          positiveColor,
          LucideIcons.trendingDown,
        ),
      DashboardInsightTone.warning => (
          warningColor,
          LucideIcons.triangleAlert,
        ),
      DashboardInsightTone.neutral => (
          neutralColor,
          LucideIcons.lightbulb,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 15, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.body,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
