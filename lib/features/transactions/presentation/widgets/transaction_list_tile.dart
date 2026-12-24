import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/highlighted_text.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/spending_mood.dart';
import '../../domain/entities/transaction_entity.dart';
import 'category_icon_helper.dart';
import 'spending_mood_icon_helper.dart';

class TransactionListTile extends ConsumerWidget {
  const TransactionListTile({
    super.key,
    required this.transaction,
    required this.onTap,
    required this.onDelete,
    this.onDuplicate,
    this.onLongPress,
    this.onPreview,
    this.isOutlier = false,
    this.embedded = false,
    this.compact = false,
    this.hideAmount = false,
    this.amountStyle,
    this.highlightQuery = '',
  });

  final TransactionEntity transaction;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onDuplicate;
  final VoidCallback? onLongPress;
  final VoidCallback? onPreview;
  final bool isOutlier;
  final bool embedded;
  final bool compact;
  final bool hideAmount;
  final AmountDisplayStyle? amountStyle;
  final String highlightQuery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final AmountDisplayStyle effectiveStyle = amountStyle ??
        ref.watch(
          userProfileProvider.select<AmountDisplayStyle>(
            (s) => s.amountDisplayStyle,
          ),
        );
    final isIncome = transaction.type == TransactionKind.income;
    final badgeColor = transaction.categoryColorHex != null
        ? Color(transaction.categoryColorHex!)
        : (isIncome ? ds.incomeSurface : ds.expenseSurface);

    final row = GestureDetector(
      onLongPress: onLongPress,
      child: MihuuPressable(
      onTap: onTap,
      pressedScale: 0.985,
      pressedOpacity: 0.72,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 13 : 16,
          vertical: compact ? 8 : 14,
        ),
        child: Row(
          children: [
            Container(
              width: compact ? 34 : 44,
              height: compact ? 34 : 44,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.34),
                borderRadius: BorderRadius.circular(compact ? 10 : 14),
                border: Border.all(
                  color: badgeColor.withValues(alpha: 0.5),
                  width: 0.8,
                ),
              ),
              child: Icon(
                categoryIconFromKey(transaction.categoryIconKey),
                color: theme.colorScheme.onSurface,
                size: compact ? 16 : 20,
              ),
            ),
            SizedBox(width: compact ? 10 : 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (transaction.isPinned) ...[
                        Icon(
                          LucideIcons.pin,
                          size: 13,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                      ],
                      if (transaction.isWorthIt) ...[
                        const Icon(
                          LucideIcons.star,
                          size: 14,
                          color: Color(0xFFD99A1E),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: HighlightedText(
                          transaction.title,
                          query: highlightQuery,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(
                        child: HighlightedText(
                          _subtitleText(),
                          query: highlightQuery,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (transaction.imagePath != null &&
                          transaction.imagePath!.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Icon(
                          LucideIcons.image,
                          size: 13,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ],
                  ),
                  if (!compact &&
                      ((transaction.tag != null &&
                              transaction.tag!.trim().isNotEmpty) ||
                          SpendingMood.fromKey(transaction.mood) != null)) ...[
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (SpendingMood.fromKey(transaction.mood)
                            case final mood?)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: spendingMoodColor(mood)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  spendingMoodIcon(mood),
                                  size: 11,
                                  color: spendingMoodColor(mood),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  mood.label,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: spendingMoodColor(mood),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (transaction.tag != null &&
                            transaction.tag!.trim().isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.06,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '#${transaction.tag!.trim()}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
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
            const SizedBox(width: 12),
            if (onPreview != null) ...[
              MihuuPressable(
                onTap: onPreview,
                pressedScale: 0.9,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    LucideIcons.eye,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.55),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            if (isOutlier) ...[
              Tooltip(
                message: 'Nilai lebih tinggi dari rata-rata kategori',
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: ds.expenseColor.withValues(alpha: 0.78),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isIncome
                      ? LucideIcons.arrowDownLeft
                      : LucideIcons.arrowUpRight,
                  size: compact ? 12 : 14,
                  color: isIncome ? ds.incomeColor : ds.expenseColor,
                ),
                const SizedBox(width: 2),
                Text(
                  hideAmount
                      ? (isIncome ? '+ ••••' : '- ••••')
                      : CurrencyFormatter.formatSigned(
                          transaction.amount,
                          isIncome: isIncome,
                          style: effectiveStyle,
                        ),
                  style: (compact
                          ? theme.textTheme.bodyMedium
                          : theme.textTheme.titleSmall)
                      ?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isIncome ? ds.incomeColor : ds.expenseColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );

    final content = Dismissible(
      key: ValueKey('tx-${transaction.id}'),
      direction: onDuplicate != null
          ? DismissDirection.horizontal
          : DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd && onDuplicate != null) {
          onDuplicate!();
          return false;
        }
        onDelete();
        return false;
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        color: ds.incomeSurface,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.copy, color: ds.incomeColor, size: 18),
            const SizedBox(width: 6),
            Text(
              'Duplikasi',
              style: theme.textTheme.labelMedium?.copyWith(
                color: ds.incomeColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: ds.expenseSurface,
        child: Icon(LucideIcons.trash2, color: ds.expenseColor),
      ),
      child: row,
    );

    if (embedded) return content;

    return MihuuSurfaceCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: EdgeInsets.zero,
      child: content,
    );
  }

  String _subtitleText() {
    final category = transaction.categoryName ?? 'Lainnya';
    final card = transaction.cardName;
    final note = transaction.note?.trim();
    final parts = <String>[category];
    if (card != null && card.isNotEmpty) parts.add(card);
    if (note != null && note.isNotEmpty) parts.add(note);
    return parts.join(' • ');
  }
}
