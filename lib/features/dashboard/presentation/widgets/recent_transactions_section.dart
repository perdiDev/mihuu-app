import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/widgets/transaction_list_tile.dart';
import '../../../transactions/presentation/widgets/transaction_peek_dialog.dart';

class RecentTransactionsSection extends ConsumerWidget {
  const RecentTransactionsSection({
    super.key,
    required this.transactions,
    required this.onSeeAll,
    required this.onTapTransaction,
    required this.onDeleteTransaction,
    this.compact = false,
    this.hideAmount = false,
  });

  final List<TransactionEntity> transactions;
  final VoidCallback onSeeAll;
  final ValueChanged<TransactionEntity> onTapTransaction;
  final ValueChanged<TransactionEntity> onDeleteTransaction;
  final bool compact;
  final bool hideAmount;

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _formatDateLabel(DateTime date, AppStrings s) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(date.year, date.month, date.day);

    if (target == today) return s.today;
    if (target == yesterday) return s.yesterday;
    return DateFormat('d MMM yyyy', s.language.localeCode).format(date);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final s = AppStrings.of(
      ref.watch(userProfileProvider.select((p) => p.language)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 14, 0),
          child: Row(
            children: [
              Text(
                s.homeRecentTransactions,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${transactions.length}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              MihuuButton(
                label: s.homeSeeAll,
                trailingIcon: LucideIcons.chevronRight,
                variant: MihuuButtonVariant.ghost,
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                onPressed: onSeeAll,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Stack(
          clipBehavior: Clip.none,
          children: [
            MihuuSurfaceCard(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < transactions.length; i++) ...[
                    if (i == 0 ||
                        !_isSameDay(
                          transactions[i - 1].occurredAt,
                          transactions[i].occurredAt,
                        ))
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.25),
                        child: Text(
                          _formatDateLabel(transactions[i].occurredAt, s),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    TransactionListTile(
                      transaction: transactions[i],
                      onTap: () => onTapTransaction(transactions[i]),
                      onDelete: () => onDeleteTransaction(transactions[i]),
                      onLongPress: () => showTransactionPeekDialog(
                        context,
                        transaction: transactions[i],
                        hideAmount: hideAmount,
                        onEdit: () => onTapTransaction(transactions[i]),
                      ),
                      onPreview: () => showTransactionPeekDialog(
                        context,
                        transaction: transactions[i],
                        hideAmount: hideAmount,
                        onEdit: () => onTapTransaction(transactions[i]),
                      ),
                      embedded: true,
                      compact: compact,
                      hideAmount: hideAmount,
                    ),
                    if (i < transactions.length - 1 &&
                        _isSameDay(
                          transactions[i].occurredAt,
                          transactions[i + 1].occurredAt,
                        ))
                      Divider(
                        height: 1,
                        thickness: 1,
                        indent: 68,
                        endIndent: 16,
                        color: ds.cardBorder.withValues(alpha: 0.48),
                      ),
                  ],
                ],
              ),
            ),
            if (ds.mascotCharacter != MihuuMascotCharacter.none)
              Positioned(
                top: -23,
                right: 34,
                child: MihuuAnimatedMascot(
                  character: ds.mascotCharacter,
                  pose: MihuuMascotPose.peeking,
                  size: 36,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
