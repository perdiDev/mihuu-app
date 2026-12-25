import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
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
  });

  final BudgetProgressItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final isEn = language.isEnglish;
    final outdoorMode = ref.watch(
      userProfileProvider.select((s) => s.outdoorContrastMode),
    );
    final budget = item.budget;
    final fallbackColor = budget.categories.isNotEmpty
        ? budget.categories.first.colorHex
        : theme.colorScheme.primary.toARGB32();
    final budgetColor = Color(budget.colorHex ?? fallbackColor);
    final isOver = item.isOverBudget;
    final isNear = item.isNearLimit;
    final isActive = item.status == BudgetLifecycleStatus.active;
    final barColor = isOver
        ? ds.expenseColor
        : (isNear ? const Color(0xFFD97706) : budgetColor);
    final badgeBg = isOver
        ? ds.expenseColor
        : (isNear ? const Color(0xFFD97706) : theme.colorScheme.primary);
    final factor = (item.usagePercent.clamp(0, 100)) / 100.0;

    final statusText = isOver
        ? s.budgetOverBy(CurrencyFormatter.format(item.remainingAmount.abs()))
        : s.budgetLeft(CurrencyFormatter.format(item.remainingAmount));

    final subtitleText = _buildSubtitle(language.localeCode, item, statusText);
    final lifecycleLabel = _lifecycleLabel(item.status, isEn: isEn);

    return Opacity(
      opacity: isActive ? 1.0 : 0.72,
      child: MihuuPressable(
        onTap: onTap,
        pressedScale: 0.985,
        child: MihuuSurfaceCard(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: budgetColor.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      categoryIconFromKey(budget.iconKey),
                      size: 20,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                budget.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (lifecycleLabel != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  lifecycleLabel,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitleText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isOver
                                ? ds.expenseColor
                                : (isNear
                                    ? const Color(0xFFB45309)
                                    : theme.colorScheme.onSurfaceVariant),
                            fontWeight: (isOver || isNear)
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeBg.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${item.usagePercent}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: badgeBg,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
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
                    s.budgetLimit(CurrencyFormatter.format(budget.limitAmount)),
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
      ),
    );
  }

  String? _lifecycleLabel(BudgetLifecycleStatus status, {required bool isEn}) {
    return switch (status) {
      BudgetLifecycleStatus.active => null,
      BudgetLifecycleStatus.paused => isEn ? 'Paused' : 'Dijeda',
      BudgetLifecycleStatus.ended => isEn ? 'Ended' : 'Berakhir',
      BudgetLifecycleStatus.upcoming => isEn ? 'Upcoming' : 'Akan datang',
    };
  }

  String _buildSubtitle(
    String localeCode,
    BudgetProgressItem item,
    String statusText,
  ) {
    final budget = item.budget;
    if (budget.isRange || budget.periodKind == BudgetPeriodKind.customDays) {
      final df = DateFormat('d MMM', localeCode);
      final range =
          '${df.format(item.window.effectiveStart)}–${df.format(item.window.inclusiveEnd)}';
      return '$statusText • $range';
    }
    if (budget.categories.length > 1) {
      return '$statusText • ${budget.categories.map((c) => c.name).join(', ')}';
    }
    return statusText;
  }
}
