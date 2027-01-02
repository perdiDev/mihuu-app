import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/presentation/providers/paylater_providers.dart';
import '../../../cards/presentation/widgets/wallet_transfer_sheet.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/spending_mood.dart';
import '../../domain/entities/transaction_entity.dart';
import '../providers/transaction_providers.dart';
import 'category_icon_helper.dart';
import 'spending_mood_icon_helper.dart';
import 'transaction_form_sheet.dart';

Future<void> showTransactionDetailSheet(
  BuildContext context, {
  required TransactionEntity transaction,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => TransactionDetailSheet(transaction: transaction),
  );
}

class TransactionDetailSheet extends ConsumerWidget {
  const TransactionDetailSheet({
    super.key,
    required this.transaction,
  });

  final TransactionEntity transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final dateTimeFormat =
        DateFormat('EEEE, d MMM yyyy • HH:mm', language.localeCode);
    final tx = transaction;
    final isIncome = tx.type == TransactionKind.income;
    final accentColor = isIncome ? ds.incomeColor : ds.expenseColor;
    final categoryColor = tx.categoryColorHex != null
        ? Color(tx.categoryColorHex!)
        : accentColor;
    final mood = SpendingMood.fromKey(tx.mood);
    final hasImage = tx.imagePath != null &&
        tx.imagePath!.isNotEmpty &&
        File(tx.imagePath!).existsSync();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: ds.cardBorder.withValues(alpha: 0.7)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: categoryColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            tx.isTransfer
                                ? LucideIcons.arrowLeftRight
                                : categoryIconFromKey(tx.categoryIconKey),
                            color: categoryColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx.title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  tx.isPaylaterPayment
                                      ? s.paylaterPaymentBadgeLabel
                                      : (tx.isTransfer
                                          ? s.transferBadgeLabel
                                          : (isIncome
                                              ? s.filterIncome
                                              : s.filterExpense)),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: accentColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: ds.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: ds.cardBorder.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.txDetailAmount,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tx.isTransfer
                                ? CurrencyFormatter.format(tx.amount)
                                : CurrencyFormatter.formatSigned(
                                    tx.amount,
                                    isIncome: isIncome,
                                  ),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: tx.isTransfer
                                  ? theme.colorScheme.onSurface
                                  : accentColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      decoration: BoxDecoration(
                        color: ds.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: ds.cardBorder.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Column(
                        children: [
                          _DetailRow(
                            icon: LucideIcons.layoutGrid,
                            label: s.filterCategory,
                            value: tx.categoryName ?? '-',
                          ),
                          _DetailDivider(color: ds.cardBorder),
                          _DetailRow(
                            icon: LucideIcons.wallet,
                            label: s.filterWallet,
                            value: tx.cardName ?? '-',
                          ),
                          _DetailDivider(color: ds.cardBorder),
                          _DetailRow(
                            icon: LucideIcons.calendar,
                            label: s.txDetailDate,
                            value: dateTimeFormat.format(tx.occurredAt.toLocal()),
                          ),
                          if (tx.isTransfer) ...[
                            _DetailDivider(color: ds.cardBorder),
                            tx.isPaylaterPayment
                                ? _DetailRow(
                                    icon: LucideIcons.arrowLeftRight,
                                    label: s.txDetailSyncLabel,
                                    value: s.paylaterPaymentSyncNote,
                                  )
                                : Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          LucideIcons.arrowLeftRight,
                                          size: 15,
                                          color: theme.colorScheme.primary,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            s.transferLinkedSyncNote,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: theme.colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ],
                          if (tx.tag != null && tx.tag!.trim().isNotEmpty) ...[
                            _DetailDivider(color: ds.cardBorder),
                            _DetailRow(
                              icon: LucideIcons.hash,
                              label: 'Tag',
                              value: tx.tag!,
                            ),
                          ],
                          if (mood != null) ...[
                            _DetailDivider(color: ds.cardBorder),
                            _DetailRow(
                              icon: spendingMoodIcon(mood),
                              label: 'Mood',
                              value: mood.label,
                            ),
                          ],
                          if (tx.isPinned || tx.isWorthIt) ...[
                            _DetailDivider(color: ds.cardBorder),
                            _DetailRow(
                              icon: LucideIcons.sparkles,
                              label: s.txDetailStatus,
                              value: [
                                if (tx.isPinned) s.txDetailPinned,
                                if (tx.isWorthIt) 'Worth It',
                              ].join(' • '),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (tx.note != null && tx.note!.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: ds.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: ds.cardBorder.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.txDetailNote,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              tx.note!,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (tx.splits.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: ds.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: ds.cardBorder.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.txDetailSplitBreakdown,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (final split in tx.splits)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        split.note?.isNotEmpty == true
                                            ? split.note!
                                            : (split.categoryName ??
                                                s.filterCategory),
                                        style: theme.textTheme.bodyMedium,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      CurrencyFormatter.format(split.amount),
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    if (hasImage) ...[
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          File(tx.imagePath!),
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  if (tx.isPaylaterPayment ||
                      tx.isPaylaterInterest ||
                      tx.isPaylaterLateFee) ...[
                    MihuuIconButton(
                      icon: LucideIcons.trash2,
                      tooltip: 'Hapus',
                      size: 46,
                      iconSize: 20,
                      color: ds.expenseColor,
                      backgroundColor: ds.expenseColor.withValues(alpha: 0.1),
                      onPressed: () async {
                        final confirmed = await showMihuuConfirmDialog(
                          context,
                          title: 'Hapus pembayaran PayLater?',
                          message:
                              'Hapus pembayaran PayLater ini? Saldo dompet dan sisa tagihan PayLater akan dikembalikan otomatis.',
                        );
                        if (!confirmed || !context.mounted) return;
                        try {
                          await ref
                              .read(transactionRepositoryProvider)
                              .deleteTransaction(tx.id);
                        } on Exception catch (_) {
                          if (!context.mounted) return;
                          showMihuuToast(
                            context,
                            'Gagal menghapus transaksi. Coba lagi.',
                          );
                          return;
                        }
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                        showMihuuToast(
                          context,
                          'Pembayaran PayLater dihapus. Saldo dan tagihan telah dikembalikan.',
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: MihuuButton(
                      label: s.close,
                      variant: MihuuButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: tx.nature == TransactionNature.savingsTransfer
                        ? MihuuButton(
                            label: 'Kelola Tabungan',
                            icon: LucideIcons.piggyBank,
                            onPressed: () {
                              Navigator.of(context).pop();
                              context.push('/tabungan');
                            },
                          )
                        : tx.nature == TransactionNature.debtTransfer
                            ? MihuuButton(
                                label: 'Kelola Utang',
                                icon: LucideIcons.handCoins,
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  context.push('/utang');
                                },
                              )
                            : tx.isSystemLocked
                                ? MihuuButton(
                                    label: s.paylaterManageButton,
                                    icon: LucideIcons.creditCard,
                                    onPressed: () {
                                      final payments = ref
                                              .read(
                                                paylaterPaymentsStreamProvider,
                                              )
                                              .value ??
                                          const [];
                                      final linked = payments
                                          .where(
                                            (p) =>
                                                (tx.transferGroupId != null &&
                                                    p.transferGroupId ==
                                                        tx.transferGroupId) ||
                                                p.interestTransactionId ==
                                                    tx.id ||
                                                p.lateFeeTransactionId == tx.id,
                                          )
                                          .firstOrNull;
                                      final targetCardId = linked?.cardId ??
                                          (tx.type == TransactionKind.income
                                              ? tx.cardId
                                              : null);
                                      Navigator.of(context).pop();
                                      if (targetCardId != null &&
                                          targetCardId > 0) {
                                        context.push(
                                          '/paylater-detail?cardId=$targetCardId',
                                        );
                                      }
                                    },
                                  )
                                : MihuuButton(
                                    label: s.txDetailEdit,
                                    icon: LucideIcons.pencil,
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      if (tx.nature ==
                                              TransactionNature
                                                  .walletTransfer &&
                                          tx.transferGroupId != null &&
                                          tx.transferGroupId!.isNotEmpty) {
                                        showWalletTransferSheet(
                                          context,
                                          editTransferGroupId:
                                              tx.transferGroupId,
                                        );
                                      } else {
                                        showTransactionFormSheet(
                                          context,
                                          existing: tx,
                                        );
                                      }
                                    },
                                  ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailDivider extends StatelessWidget {
  const _DetailDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 40,
      endIndent: 14,
      color: color.withValues(alpha: 0.45),
    );
  }
}
