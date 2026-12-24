import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/post_purchase_evaluator.dart';

class PostPurchaseCheckInCard extends ConsumerWidget {
  const PostPurchaseCheckInCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 21));
    final end = DateTime(now.year, now.month, now.day)
        .add(const Duration(days: 1));
    final txAsync = ref.watch(
      transactionsInRangeProvider(start: start, end: end),
    );

    return txAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (txs) {
        final pending = PostPurchaseEvaluator.findPendingCheckIns(
          txs,
          now: now,
        );
        if (pending.isEmpty) return const SizedBox.shrink();

        final tx = pending.first;
        final theme = Theme.of(context);
        final isEn = ref.watch(userProfileProvider).language == AppLanguage.en;
        return MihuuSurfaceCard(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    LucideIcons.sparkles,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isEn ? 'Day-7 Purchase Check-In' : 'Evaluasi Pembelian H+7',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                isEn
                    ? 'Still happy with "${tx.title}" (${CurrencyFormatter.format(tx.amount)}) from last week?'
                    : 'Gimana, masih puas sama "${tx.title}" (${CurrencyFormatter.format(tx.amount)}) minggu lalu?',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: PostPurchaseRating.values.map((rating) {
                  return MihuuChip(
                    label: rating.label,
                    selected: false,
                    onTap: () async {
                      await ref
                          .read(transactionRepositoryProvider)
                          .setPostPurchaseRating(tx.id, rating: rating.key);
                      if (context.mounted) {
                        showMihuuToast(context, rating.feedbackMessage);
                      }
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}
