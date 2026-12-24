import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/usecases/compute_cashflow_runway.dart';

class CashflowRunwayCard extends ConsumerWidget {
  const CashflowRunwayCard({
    super.key,
    required this.currentBalance,
  });

  final int currentBalance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final windowStart = todayStart.subtract(const Duration(days: 29));
    final windowEnd = todayStart.add(const Duration(days: 1));
    final txAsync = ref.watch(
      transactionsInRangeProvider(start: windowStart, end: windowEnd),
    );
    final isHidden = ref.watch(
      userProfileProvider.select((s) => s.balanceHidden),
    );
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return txAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (txs) {
        final runway = CashflowRunwayCalculator.compute(
          currentBalance: currentBalance,
          recentTransactions: txs,
          now: now,
          windowDays: 30,
        );

        final days = runway.daysRemaining;
        final isLow = days != null && days <= 7;
        final accent = isLow ? ds.expenseColor : theme.colorScheme.primary;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: MihuuSurfaceCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    isLow ? LucideIcons.hourglass : LucideIcons.trendingDown,
                    size: 18,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Prediksi Umur Saldo',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                          const Spacer(),
                          if (runway.hasData)
                            Text(
                              isHidden
                                  ? 'Rp ••••/hr'
                                  : '${CurrencyFormatter.format(runway.dailyAverageExpense)}/hr',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isHidden && runway.hasData
                            ? 'Saldo sedang disensor. Goyang HP atau ketuk mata untuk melihat prediksi.'
                            : runway.message,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
