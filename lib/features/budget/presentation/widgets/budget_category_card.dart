import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/patterned_bar.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/presentation/widgets/category_icon_helper.dart';
import '../../domain/entities/budget_entity.dart';

class BudgetCategoryCard extends ConsumerWidget {
  const BudgetCategoryCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  final BudgetProgressItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final outdoorMode = ref.watch(
      userProfileProvider.select((s) => s.outdoorContrastMode),
    );
    final category = item.budget.category;
    final categoryColor = Color(category.colorHex);
    final isOver = item.isOverBudget;
    final barColor = isOver
        ? ds.expenseColor
        : (item.usagePercent >= 80 ? ds.expenseColor.withValues(alpha: 0.78) : categoryColor);
    final factor = (item.usagePercent.clamp(0, 100)) / 100.0;

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.985,
      child: MihuuSurfaceCard(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    categoryIconFromKey(category.iconKey),
                    size: 20,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isOver
                            ? 'Lewat ${CurrencyFormatter.format(item.remainingAmount.abs())}'
                            : 'Sisa ${CurrencyFormatter.format(item.remainingAmount)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isOver
                              ? ds.expenseColor
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: isOver ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isOver ? ds.expenseColor : theme.colorScheme.primary)
                        .withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${item.usagePercent}%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isOver ? ds.expenseColor : theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                MihuuIconButton(
                  icon: LucideIcons.trash2,
                  tooltip: 'Hapus budget',
                  size: 32,
                  iconSize: 17,
                  bordered: false,
                  backgroundColor: Colors.transparent,
                  color: theme.colorScheme.onSurfaceVariant,
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: outdoorMode ? 10 : 7,
                width: double.infinity,
                color: theme.colorScheme.onSurface.withValues(
                  alpha: outdoorMode ? 0.16 : 0.08,
                ),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: factor,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(color: barColor),
                      DiagonalHatchOverlay(enabled: outdoorMode),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  CurrencyFormatter.format(item.spentAmount),
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  'Batas ${CurrencyFormatter.format(item.budget.limitAmount)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
