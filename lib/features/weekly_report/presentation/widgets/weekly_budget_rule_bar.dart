import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';

/// Proportional 50/30/20 bar with compact legends for the weekly tip section.
class WeeklyBudgetRuleBar extends StatelessWidget {
  const WeeklyBudgetRuleBar({
    super.key,
    required this.isEn,
    required this.secondaryTextColor,
  });

  final bool isEn;
  final Color secondaryTextColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    final needsColor = ds.incomeColor;
    final wantsColor = ds.expenseColor.withValues(alpha: 0.78);
    final savingsColor = theme.colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 10,
            child: Row(
              children: [
                Expanded(flex: 50, child: ColoredBox(color: needsColor)),
                const SizedBox(width: 2),
                Expanded(flex: 30, child: ColoredBox(color: wantsColor)),
                const SizedBox(width: 2),
                Expanded(flex: 20, child: ColoredBox(color: savingsColor)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            _RuleLegend(
              color: needsColor,
              label: isEn ? '50% Needs' : '50% Kebutuhan',
              textColor: secondaryTextColor,
            ),
            _RuleLegend(
              color: wantsColor,
              label: isEn ? '30% Wants' : '30% Keinginan',
              textColor: secondaryTextColor,
            ),
            _RuleLegend(
              color: savingsColor,
              label: isEn ? '20% Savings' : '20% Tabungan',
              textColor: secondaryTextColor,
            ),
          ],
        ),
      ],
    );
  }
}

class _RuleLegend extends StatelessWidget {
  const _RuleLegend({
    required this.color,
    required this.label,
    required this.textColor,
  });

  final Color color;
  final String label;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: textColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
