import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../domain/usecases/compute_mihuu_insights_usecase.dart';

/// Displays expense breakdown grouped by custom transaction tags.
class TagBreakdownCard extends StatelessWidget {
  const TagBreakdownCard({
    super.key,
    required this.tags,
    this.hideAmount = false,
  });

  final List<TagExpenseBreakdown> tags;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final maxAmount = tags.first.totalAmount;

    return MihuuSurfaceCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.tag,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Pengeluaran per Tag',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < tags.length; i++) ...[
            _TagRow(
              item: tags[i],
              maxAmount: maxAmount,
              hideAmount: hideAmount,
            ),
            if (i < tags.length - 1)
              Divider(
                height: 14,
                thickness: 1,
                color: ds.cardBorder.withValues(alpha: 0.4),
              ),
          ],
        ],
      ),
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({
    required this.item,
    required this.maxAmount,
    required this.hideAmount,
  });

  final TagExpenseBreakdown item;
  final int maxAmount;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = maxAmount <= 0 ? 0.0 : item.totalAmount / maxAmount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '#${item.tag}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${item.sharePercent}%',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              hideAmount
                  ? '•••'
                  : CurrencyFormatter.formatWithStyle(
                      item.totalAmount,
                      AmountDisplayStyle.compact,
                    ),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 4,
            backgroundColor:
                theme.colorScheme.onSurface.withValues(alpha: 0.08),
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
