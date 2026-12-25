import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../domain/usecases/compute_mihuu_insights_usecase.dart';

/// Displays worth-it spending share and post-purchase rating counts.
class WorthItSummaryCard extends StatelessWidget {
  const WorthItSummaryCard({
    super.key,
    required this.summary,
    this.hideAmount = false,
  });

  final WorthItSummary summary;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    if (!summary.hasData) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final worthRatio = summary.totalExpenseAmount <= 0
        ? 0.0
        : (summary.worthItAmount / summary.totalExpenseAmount).clamp(0.0, 1.0);
    final sortedRatings = summary.ratingCounts.entries.toList(growable: false)
      ..sort((a, b) => b.value.compareTo(a.value));

    return MihuuSurfaceCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.sparkles,
                size: 18,
                color: ds.incomeColor,
              ),
              const SizedBox(width: 8),
              Text(
                'Pengeluaran Worth It',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (summary.worthItCount > 0) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${summary.worthItPercent}%',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: ds.incomeColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hideAmount
                        ? '${summary.worthItCount} dari ${summary.totalExpenseCount} transaksi'
                        : '${CurrencyFormatter.formatWithStyle(summary.worthItAmount, AmountDisplayStyle.compact)} (${summary.worthItCount}x)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: worthRatio,
                minHeight: 6,
                backgroundColor:
                    theme.colorScheme.onSurface.withValues(alpha: 0.08),
                valueColor: AlwaysStoppedAnimation<Color>(ds.incomeColor),
              ),
            ),
          ],
          if (sortedRatings.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Penilaian Pasca-Beli',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in sortedRatings)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${entry.key} · ${entry.value}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
