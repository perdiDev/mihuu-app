import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/receipt_zoom_viewer.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/spending_mood.dart';
import '../../domain/entities/transaction_entity.dart';
import '../providers/transaction_providers.dart';
import 'category_icon_helper.dart';
import 'spending_mood_icon_helper.dart';

/// Shows a floating Peek & Pop preview card for a transaction without leaving the page.
Future<void> showTransactionPeekDialog(
  BuildContext context, {
  required TransactionEntity transaction,
  bool hideAmount = false,
  VoidCallback? onEdit,
}) {
  HapticFeedback.mediumImpact();
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.42),
    builder: (dialogCtx) => _TransactionPeekCard(
      transaction: transaction,
      hideAmount: hideAmount,
      onEdit: onEdit == null
          ? null
          : () {
              Navigator.of(dialogCtx).pop();
              onEdit();
            },
    ),
  );
}

class _TransactionPeekCard extends ConsumerWidget {
  const _TransactionPeekCard({
    required this.transaction,
    required this.hideAmount,
    this.onEdit,
  });

  final TransactionEntity transaction;
  final bool hideAmount;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final dateTimeFmt =
        DateFormat('EEEE, d MMM yyyy • HH:mm', language.localeCode);
    final isIncome = transaction.type == TransactionKind.income;
    final badgeColor = transaction.categoryColorHex != null
        ? Color(transaction.categoryColorHex!)
        : (isIncome ? ds.incomeSurface : ds.expenseSurface);
    final hasImage =
        transaction.imagePath != null && transaction.imagePath!.isNotEmpty;
    final heroTag = 'peek-receipt-${transaction.id}';
    final mood = SpendingMood.fromKey(transaction.mood);

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: ds.cardBorder.withValues(alpha: 0.8),
              width: ds.borderWidth,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.34),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      categoryIconFromKey(transaction.categoryIconKey),
                      size: 20,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          dateTimeFmt.format(transaction.occurredAt.toLocal()),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  MihuuIconButton(
                    icon: LucideIcons.x,
                    tooltip: s.close,
                    size: 32,
                    iconSize: 16,
                    bordered: false,
                    backgroundColor: Colors.transparent,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: (isIncome ? ds.incomeSurface : ds.expenseSurface)
                      .withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isIncome ? s.filterIncome : s.filterExpense,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      hideAmount
                          ? 'Rp ••••'
                          : CurrencyFormatter.formatSigned(
                              transaction.amount,
                              isIncome: isIncome,
                            ),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: isIncome ? ds.incomeColor : ds.expenseColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _MetaPill(
                    icon: LucideIcons.tag,
                    label: transaction.categoryName ?? s.txOtherCategory,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pop();
                      context.go('/budget');
                    },
                  ),
                  if (transaction.cardName != null &&
                      transaction.cardName!.isNotEmpty)
                    _MetaPill(
                      icon: LucideIcons.wallet,
                      label: transaction.cardName!,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        ref
                            .read(selectedMonthProvider.notifier)
                            .setMonth(transaction.occurredAt);
                        ref
                            .read(historyFilterProvider.notifier)
                            .filterByCard(transaction.cardId);
                        Navigator.of(context).pop();
                        context.push('/riwayat');
                      },
                    ),
                  if (transaction.tag != null &&
                      transaction.tag!.trim().isNotEmpty)
                    _MetaPill(
                      icon: LucideIcons.hash,
                      label: transaction.tag!.trim(),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        ref
                            .read(selectedMonthProvider.notifier)
                            .setMonth(transaction.occurredAt);
                        ref
                            .read(historyFilterProvider.notifier)
                            .filterByTag(transaction.tag!);
                        Navigator.of(context).pop();
                        context.push('/riwayat');
                      },
                    ),
                  if (mood != null)
                    _MetaPill(
                      icon: spendingMoodIcon(mood),
                      label: mood.label,
                    ),
                ],
              ),
              if (transaction.note != null &&
                  transaction.note!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    transaction.note!.trim(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
              if (hasImage) ...[
                const SizedBox(height: 12),
                MihuuPressable(
                  onTap: () => showReceiptZoomViewer(
                    context,
                    imagePath: transaction.imagePath!,
                    heroTag: heroTag,
                    title: transaction.title,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      height: 150,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Hero(
                            tag: heroTag,
                            child: Image.file(
                              File(transaction.imagePath!),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => ColoredBox(
                                color:
                                    theme.colorScheme.surfaceContainerHighest,
                                child: Icon(
                                  LucideIcons.imageOff,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 8,
                            bottom: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.58),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    LucideIcons.zoomIn,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    s.txZoomIn,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              if (onEdit != null) ...[
                const SizedBox(height: 16),
                MihuuButton(
                  label: s.txEditAction,
                  icon: LucideIcons.pencil,
                  expand: true,
                  height: 44,
                  onPressed: onEdit,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label, this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: onTap != null
            ? theme.colorScheme.primary.withValues(alpha: 0.10)
            : theme.colorScheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
        border: onTap != null
            ? Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.22),
              )
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: onTap != null
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: onTap != null
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 3),
            Icon(
              LucideIcons.arrowUpRight,
              size: 11,
              color: theme.colorScheme.primary.withValues(alpha: 0.8),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return pill;
    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.96,
      child: pill,
    );
  }
}
