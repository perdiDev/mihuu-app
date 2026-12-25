import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../domain/usecases/compute_mihuu_insights_usecase.dart';

/// Displays expense distribution across cards (all-cards view only).
class CardDistributionCard extends StatelessWidget {
  const CardDistributionCard({
    super.key,
    required this.distributions,
    this.hideAmount = false,
  });

  final List<CardExpenseDistribution> distributions;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    if (distributions.length < 2) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuSurfaceCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.creditCard,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Distribusi per Kartu',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < distributions.length; i++) ...[
            _CardRow(
              item: distributions[i],
              hideAmount: hideAmount,
            ),
            if (i < distributions.length - 1)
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

class _CardRow extends StatelessWidget {
  const _CardRow({
    required this.item,
    required this.hideAmount,
  });

  final CardExpenseDistribution item;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final barColor = item.colorHex != null
        ? Color(item.colorHex!)
        : theme.colorScheme.primary;
    final ratio = (item.sharePercent / 100).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: barColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item.cardName,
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
                      item.totalExpense,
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
        Padding(
          padding: const EdgeInsets.only(left: 18),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 4,
              backgroundColor:
                  theme.colorScheme.onSurface.withValues(alpha: 0.08),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ),
      ],
    );
  }
}
