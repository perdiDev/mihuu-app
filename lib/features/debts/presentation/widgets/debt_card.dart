import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../domain/entities/debt_entity.dart';

class DebtCard extends StatelessWidget {
  const DebtCard({
    super.key,
    required this.debt,
    required this.onTap,
    required this.onQuickPay,
  });

  final DebtEntity debt;
  final VoidCallback onTap;
  final VoidCallback onQuickPay;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);
    final isDebt = debt.type == DebtType.debt;
    final accentColor = debt.isSettled
        ? ds.incomeColor
        : (isDebt ? ds.expenseColor : cs.primary);
    final surfaceColor = debt.isSettled
        ? ds.incomeSurface
        : (isDebt ? ds.expenseSurface : cs.primary.withValues(alpha: 0.12));
    final dateFmt = DateFormat('d MMM yyyy', 'id_ID');
    final interestText = debt.interestRateBps > 0
        ? '${(debt.interestRateBps / 100).toStringAsFixed(debt.interestRateBps % 100 == 0 ? 0 : 2)}%/thn'
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MihuuPressable(
        onTap: onTap,
        pressedScale: 0.985,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: BorderRadius.circular(ds.cardRadius),
            border: Border.all(
              color: debt.isOverdue
                  ? ds.expenseColor.withValues(alpha: 0.5)
                  : ds.cardBorder.withValues(alpha: 0.72),
              width: ds.borderWidth,
            ),
            boxShadow: ds.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      debt.isSettled
                          ? LucideIcons.circleCheck
                          : (isDebt
                              ? LucideIcons.arrowUpFromLine
                              : LucideIcons.arrowDownToLine),
                      color: accentColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          debt.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          debt.counterparty,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (!debt.isSettled)
                    MihuuPressable(
                      onTap: onQuickPay,
                      pressedScale: 0.93,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          isDebt ? 'Cicil' : 'Terima',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: ds.incomeSurface,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Lunas',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ds.incomeColor,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    debt.isSettled
                        ? 'Total ${CurrencyFormatter.format(debt.totalPayableAmount)}'
                        : 'Sisa ${CurrencyFormatter.format(debt.remainingAmount)}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: cs.onSurface,
                    ),
                  ),
                  Text(
                    '${(debt.progressRatio * 100).round()}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _MinimalProgressBar(
                value: debt.progressRatio,
                color: accentColor,
                trackColor: cs.surfaceContainerHighest,
              ),
              if (debt.dueDate != null || interestText != null) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (debt.dueDate != null)
                      _InfoChip(
                        icon: LucideIcons.calendar,
                        label: debt.isOverdue
                            ? 'Terlewat ${dateFmt.format(debt.dueDate!)}'
                            : 'Jatuh tempo ${dateFmt.format(debt.dueDate!)}',
                        color: debt.isOverdue
                            ? ds.expenseColor
                            : cs.onSurfaceVariant,
                        bgColor: debt.isOverdue
                            ? ds.expenseSurface
                            : cs.surfaceContainerHighest,
                      ),
                    if (interestText != null)
                      _InfoChip(
                        icon: LucideIcons.percent,
                        label: interestText,
                        color: cs.onSurfaceVariant,
                        bgColor: cs.surfaceContainerHighest,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MinimalProgressBar extends StatelessWidget {
  const _MinimalProgressBar({
    required this.value,
    required this.color,
    required this.trackColor,
  });

  final double value;
  final Color color;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return Container(
      height: 7,
      width: double.infinity,
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.centerLeft,
      child: AnimatedFractionallySizedBox(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        widthFactor: clamped,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
