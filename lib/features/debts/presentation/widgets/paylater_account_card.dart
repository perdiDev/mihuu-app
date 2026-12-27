import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/domain/entities/paylater_entities.dart';
import '../../../cards/presentation/widgets/card_icon_helper.dart';

class PaylaterAccountCard extends StatelessWidget {
  const PaylaterAccountCard({
    super.key,
    required this.account,
    required this.onTap,
    this.onQuickPay,
  });

  final PaylaterAccountSummary account;
  final VoidCallback onTap;
  final VoidCallback? onQuickPay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final accent = Color(account.colorHex);
    final nearest = account.nearestUnpaidStatement;
    final dueLabel = nearest != null
        ? DateFormat('d MMM', 'id_ID').format(nearest.dueDate)
        : null;
    final ratio = account.utilizationRatio;
    final isOverdue = nearest?.status == PaylaterStatementStatus.overdue;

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
              color: ds.cardBorder.withValues(alpha: 0.7),
              width: ds.borderWidth,
            ),
            boxShadow: ds.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      cardIconFromKey(account.iconKey),
                      size: 19,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          account.cardName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          'Cetak tgl ${account.billingDay} · Tempo tgl ${account.dueDay}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Total tagihan',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(account.totalUnpaidBill),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: account.totalUnpaidBill > 0
                              ? ds.expenseColor
                              : ds.incomeColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (account.totalUnpaidInterest > 0) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Pokok ${CurrencyFormatter.format(account.usedLimit)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '·',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        'Bunga ${CurrencyFormatter.format(account.totalUnpaidInterest)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Limit terpakai ${CurrencyFormatter.format(account.usedLimit)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Sisa ${CurrencyFormatter.format(account.availableLimit)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: account.availableLimit > 0
                          ? ds.incomeColor
                          : ds.expenseColor,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 6,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          ColoredBox(
                            color: theme.colorScheme.surfaceContainerHighest,
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: SizedBox(
                              width: constraints.maxWidth * ratio,
                              child: ColoredBox(
                                color: ratio > 0.8 ? ds.expenseColor : accent,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              if (nearest != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isOverdue
                            ? ds.expenseSurface
                            : theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isOverdue
                                ? LucideIcons.circleAlert
                                : LucideIcons.calendarClock,
                            size: 12,
                            color: isOverdue
                                ? ds.expenseColor
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Tagihan ${CurrencyFormatter.format(nearest.remainingAmount)} · $dueLabel',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isOverdue
                                  ? ds.expenseColor
                                  : theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (onQuickPay != null)
                      MihuuButton(
                        label: 'Bayar',
                        variant: MihuuButtonVariant.soft,
                        height: 32,
                        onPressed: onQuickPay,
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
