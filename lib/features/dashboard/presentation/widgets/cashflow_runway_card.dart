import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../recurring/domain/entities/recurring_entity.dart';
import '../../../recurring/presentation/providers/recurring_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../subscriptions/domain/entities/subscription_entity.dart';
import '../../../subscriptions/presentation/providers/subscriptions_providers.dart';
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
    final recurring = ref.watch(recurringListProvider).value ??
        const <RecurringTransactionEntity>[];
    final subscriptions = ref.watch(subscriptionsProvider).value ??
        const <SubscriptionEntity>[];
    final isHidden = ref.watch(
      userProfileProvider.select((s) => s.balanceHidden),
    );
    final language = ref.watch(
      userProfileProvider.select((s) => s.language),
    );
    final s = AppStrings.of(language);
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
          isEn: language == AppLanguage.en,
          recurring: recurring,
          subscriptions: subscriptions,
        );

        final days = runway.daysRemaining;
        final isLow = days != null && days <= 7;
        final accent = isLow ? ds.expenseColor : theme.colorScheme.primary;
        final dateFmt = DateFormat('d MMMM', language.localeCode);
        final String localizedMessage;
        if (!runway.hasData) {
          localizedMessage = runway.totalExpenseInWindow <= 0
              ? s.runwayNoDataMessage(runway.windowDays)
              : s.runwayTinyExpenseMessage;
        } else if (currentBalance <= 0) {
          localizedMessage = s.runwayEmptyBalanceMessage;
        } else if (days == null || days <= 0) {
          localizedMessage = s.runwayZeroDaysMessage;
        } else if (days > 365) {
          localizedMessage = s.runwayMoreThanYearMessage;
        } else {
          final emptyDate = runway.estimatedEmptyDate ??
              todayStart.add(Duration(days: days.clamp(0, 3650)));
          localizedMessage = s.runwayDaysLeftMessage(
            days,
            dateFmt.format(emptyDate),
          );
        }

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
                            s.runwayTitle,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                          const Spacer(),
                          if (runway.hasData)
                            Text(
                              isHidden
                                  ? 'Rp ••••${s.runwayPerDay}'
                                  : '${CurrencyFormatter.format(runway.dailyAverageExpense)}${s.runwayPerDay}',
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
                            ? s.runwayHiddenMessage
                            : localizedMessage,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                          height: 1.35,
                        ),
                      ),
                      if (runway.hasData &&
                          runway.usedSmartForecast &&
                          !isHidden &&
                          (runway.billCount > 0 ||
                              runway.upcomingIncomeTotal > 0)) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              LucideIcons.sparkles,
                              size: 11,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _smartRunwayNote(
                                  runway,
                                  isEn: language == AppLanguage.en,
                                ),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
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

  static String _smartRunwayNote(
    CashflowRunwayResult runway, {
    required bool isEn,
  }) {
    final parts = <String>[];
    if (runway.billCount > 0) {
      parts.add(
        isEn
            ? '${runway.billCount} bills (${CurrencyFormatter.format(runway.upcomingBillsTotal)})'
            : '${runway.billCount} tagihan (${CurrencyFormatter.format(runway.upcomingBillsTotal)})',
      );
    }
    if (runway.upcomingIncomeTotal > 0) {
      parts.add(
        isEn
            ? '+${CurrencyFormatter.format(runway.upcomingIncomeTotal)} income'
            : '+${CurrencyFormatter.format(runway.upcomingIncomeTotal)} masuk',
      );
    }
    final prefix = isEn ? 'Includes 30d: ' : 'Termasuk 30 hr: ';
    return '$prefix${parts.join(' • ')}';
  }
}
