import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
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

  static List<TransactionEntity> _collapseTransferPairs(
    List<TransactionEntity> items,
  ) {
    final preferredByGroup = <String, TransactionEntity>{};
    for (final tx in items) {
      final groupId = tx.transferGroupId;
      if (groupId == null || groupId.isEmpty) continue;
      final current = preferredByGroup[groupId];
      if (current == null ||
          (current.type != TransactionKind.expense &&
              tx.type == TransactionKind.expense)) {
        preferredByGroup[groupId] = tx;
      }
    }

    final seenGroups = <String>{};
    final result = <TransactionEntity>[];
    for (final tx in items) {
      final groupId = tx.transferGroupId;
      if (groupId == null || groupId.isEmpty) {
        result.add(tx);
        continue;
      }
      if (seenGroups.add(groupId)) {
        result.add(preferredByGroup[groupId]!);
      }
    }
    return result;
  }

  static List<List<TransactionEntity>> _groupByDay(
    List<TransactionEntity> items,
  ) {
    final groups = <List<TransactionEntity>>[];
    for (final tx in items) {
      if (groups.isEmpty ||
          !_isSameDay(groups.last.first.occurredAt, tx.occurredAt)) {
        groups.add(<TransactionEntity>[tx]);
      } else {
        groups.last.add(tx);
      }
    }
    return groups;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final s = AppStrings.of(
      ref.watch(userProfileProvider.select((p) => p.language)),
    );
    final groups = _groupByDay(_collapseTransferPairs(transactions));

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
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var g = 0; g < groups.length; g++) ...[
                    if (g > 0)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: ds.cardBorder.withValues(alpha: 0.35),
                        ),
                      ),
                    _DateDividerRow(
                      dateLabel:
                          _formatDateLabel(groups[g].first.occurredAt, s),
                      transactions: groups[g],
                      hideAmount: hideAmount,
                      isFirst: g == 0,
                    ),
                    for (var i = 0; i < groups[g].length; i++) ...[
                      TransactionListTile(
                        transaction: groups[g][i],
                        onTap: () => onTapTransaction(groups[g][i]),
                        onDelete: () => onDeleteTransaction(groups[g][i]),
                        onLongPress: () => showTransactionPeekDialog(
                          context,
                          transaction: groups[g][i],
                          hideAmount: hideAmount,
                          onEdit: () => onTapTransaction(groups[g][i]),
                        ),
                        onPreview: () => showTransactionPeekDialog(
                          context,
                          transaction: groups[g][i],
                          hideAmount: hideAmount,
                          onEdit: () => onTapTransaction(groups[g][i]),
                        ),
                        embedded: true,
                        compact: compact,
                        hideAmount: hideAmount,
                      ),
                      if (i < groups[g].length - 1)
                        Divider(
                          height: 1,
                          thickness: 1,
                          indent: 72,
                          endIndent: 16,
                          color: ds.cardBorder.withValues(alpha: 0.42),
                        ),
                    ],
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

class _DateDividerRow extends StatelessWidget {
  const _DateDividerRow({
    required this.dateLabel,
    required this.transactions,
    required this.hideAmount,
    required this.isFirst,
  });

  final String dateLabel;
  final List<TransactionEntity> transactions;
  final bool hideAmount;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    var net = 0;
    for (final tx in transactions) {
      net += tx.type == TransactionKind.income ? tx.amount : -tx.amount;
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(16, isFirst ? 10 : 12, 16, 4),
      child: Row(
        children: [
          Text(
            dateLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
          const Spacer(),
          if (!hideAmount && net != 0)
            Text(
              CurrencyFormatter.formatSigned(
                net.abs(),
                isIncome: net > 0,
              ),
              style: theme.textTheme.labelSmall?.copyWith(
                color: (net > 0 ? ds.incomeColor : ds.expenseColor)
                    .withValues(alpha: 0.85),
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    );
  }
}
