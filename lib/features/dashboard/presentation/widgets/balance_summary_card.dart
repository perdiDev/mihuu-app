import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_balance_frame.dart';

class BalanceSummaryCard extends StatelessWidget {
  const BalanceSummaryCard({
    super.key,
    required this.monthLabel,
    required this.balance,
    required this.totalIncome,
    required this.totalExpense,
  });

  final String monthLabel;
  final int balance;
  final int totalIncome;
  final int totalExpense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuBalanceFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Saldo • $monthLabel',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            CurrencyFormatter.format(balance),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _MetricPill(
                  label: 'Pemasukan',
                  amount: totalIncome,
                  accentColor: ds.incomeColor,
                  backgroundColor: ds.incomeSurface,
                  icon: Icons.south_west_rounded,
                  radius: (ds.cardRadius * 0.68).clamp(6.0, 20.0),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricPill(
                  label: 'Pengeluaran',
                  amount: totalExpense,
                  accentColor: ds.expenseColor,
                  backgroundColor: ds.expenseSurface,
                  icon: Icons.north_east_rounded,
                  radius: (ds.cardRadius * 0.68).clamp(6.0, 20.0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.label,
    required this.amount,
    required this.accentColor,
    required this.backgroundColor,
    required this.icon,
    required this.radius,
  });

  final String label;
  final int amount;
  final Color accentColor;
  final Color backgroundColor;
  final IconData icon;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: accentColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  CurrencyFormatter.format(amount),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
