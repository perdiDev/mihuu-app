import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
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
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final timeFormat = DateFormat('HH:mm', language.localeCode);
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
          vertical: compact ? 8 : 12,
        ),
        child: Row(
          children: [
            Container(
              width: compact ? 30 : 36,
              height: compact ? 30 : 36,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.30),
                borderRadius: BorderRadius.circular(compact ? 9 : 11),
                border: Border.all(
                  color: badgeColor.withValues(alpha: 0.45),
                  width: 0.8,
                ),
              ),
              child: Icon(
                transaction.isTransfer
                    ? LucideIcons.arrowLeftRight
                    : categoryIconFromKey(transaction.categoryIconKey),
                color: theme.colorScheme.onSurface,
                size: compact ? 15 : 17,
              ),
            ),
            SizedBox(width: compact ? 10 : 12),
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
                      Flexible(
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
                      if (transaction.cardName != null &&
                          transaction.cardName!.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Text(
                          '• ${transaction.cardName!}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                  if (_hasSubtitle) ...[
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (_noteText.isNotEmpty)
                          Flexible(
                            child: HighlightedText(
                              _noteText,
                              query: highlightQuery,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        if (_hasImage) ...[
                          if (_noteText.isNotEmpty) const SizedBox(width: 6),
                          Icon(
                            LucideIcons.image,
                            size: 13,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ],
                    ),
                  ],
                  if (!compact &&
                      (_parseTags(transaction.tag).isNotEmpty ||
                          SpendingMood.fromKey(transaction.mood) != null)) ...[
                    const SizedBox(height: 5),
                    Builder(
                      builder: (context) {
                        final mood = SpendingMood.fromKey(transaction.mood);
                        final tags = _parseTags(transaction.tag);
                        final extraTagCount =
                            tags.length > 1 ? tags.length - 1 : 0;
                        return Row(
                          children: [
                            if (mood != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1.5,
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
                                      size: 9.5,
                                      color: spendingMoodColor(mood),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      mood.label,
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: spendingMoodColor(mood),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (mood != null && tags.isNotEmpty)
                              const SizedBox(width: 5),
                            if (tags.isNotEmpty)
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.onSurface
                                        .withValues(
                                      alpha: 0.06,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '#${tags.first}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            if (extraTagCount > 0) ...[
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.06,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '+$extraTagCount',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (isOutlier) ...[
              Tooltip(
                message: s.txOutlierTooltip,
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      transaction.isTransfer
                          ? LucideIcons.arrowLeftRight
                          : (isIncome
                              ? LucideIcons.arrowDownLeft
                              : LucideIcons.arrowUpRight),
                      size: compact ? 12 : 14,
                      color: transaction.isTransfer
                          ? theme.colorScheme.onSurfaceVariant
                          : (isIncome ? ds.incomeColor : ds.expenseColor),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      hideAmount
                          ? (transaction.isTransfer
                              ? '••••'
                              : (isIncome ? '+ ••••' : '- ••••'))
                          : (transaction.isTransfer
                              ? CurrencyFormatter.format(transaction.amount)
                              : CurrencyFormatter.formatSigned(
                                  transaction.amount,
                                  isIncome: isIncome,
                                  style: effectiveStyle,
                                )),
                      style: (compact
                              ? theme.textTheme.bodyMedium
                              : theme.textTheme.titleSmall)
                          ?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: transaction.isTransfer
                            ? theme.colorScheme.onSurfaceVariant
                            : (isIncome ? ds.incomeColor : ds.expenseColor),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  timeFormat.format(transaction.occurredAt),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.72),
                    fontSize: 10.5,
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
              s.txDuplicateAction,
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

  List<String> _parseTags(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    return raw
        .split(RegExp(r'[,\s]+'))
        .map((t) => t.trim().replaceFirst(RegExp(r'^#+'), ''))
        .where((t) => t.isNotEmpty)
        .toList();
  }

  String get _noteText => transaction.note?.trim() ?? '';

  bool get _hasImage =>
      transaction.imagePath != null && transaction.imagePath!.isNotEmpty;

  bool get _hasSubtitle => _noteText.isNotEmpty || _hasImage;
}
