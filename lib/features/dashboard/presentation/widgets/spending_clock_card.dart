import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../domain/usecases/compute_spending_clock_usecase.dart';

class SpendingClockCard extends ConsumerWidget {
  const SpendingClockCard({super.key, required this.transactions});

  final List<TransactionEntity> transactions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = const ComputeSpendingClockUseCase()(transactions);
    final theme = Theme.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    var maxBucketAmount = 1;
    for (final b in data.buckets) {
      if (b.totalAmount > maxBucketAmount) maxBucketAmount = b.totalAmount;
    }

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.clock,
                size: 19,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                s.spendingClockTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            s.spendingClockInsight(
              totalTransactions: data.totalTransactions,
              peakBucketRawLabel: data.peakBucket?.label,
              peakRangeLabel: data.peakBucket?.rangeLabel,
              peakHour: data.peakHour,
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (data.totalTransactions > 0) ...[
            const SizedBox(height: 14),
            ...data.buckets.map((bucket) {
              final isPeak = data.peakBucket?.label == bucket.label;
              final fraction = bucket.totalAmount / maxBucketAmount;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${s.spendingClockBucketLabel(bucket.label)} (${bucket.rangeLabel})',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight:
                                isPeak ? FontWeight.w800 : FontWeight.w600,
                            color: isPeak
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${CurrencyFormatter.format(bucket.totalAmount)} • ${bucket.count}x',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: SizedBox(
                        height: 8,
                        width: double.infinity,
                        child: Stack(
                          children: [
                            Container(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.08),
                            ),
                            FractionallySizedBox(
                              widthFactor: fraction.clamp(0.0, 1.0),
                              child: Container(
                                color: isPeak
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.primary
                                        .withValues(alpha: 0.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
