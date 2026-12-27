import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/safe_currency_text.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/repositories/card_repository.dart';
import '../providers/card_providers.dart';
import '../providers/paylater_providers.dart';
import 'card_form_sheet.dart';
import 'card_icon_helper.dart';
import 'wallet_transfer_sheet.dart';

const String _maskedAmount = 'Rp••••••';

/// Opens a contextual action and summary sheet for a single wallet/card.
Future<void> showCardActionSheet(
  BuildContext context, {
  required CardBalanceSummary summary,
  required double? balanceShare,
  required VoidCallback onDelete,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CardActionSheet(
      parentContext: context,
      summary: summary,
      balanceShare: balanceShare,
      onDelete: onDelete,
    ),
  );
}

class _CardActionSheet extends ConsumerWidget {
  const _CardActionSheet({
    required this.parentContext,
    required this.summary,
    required this.balanceShare,
    required this.onDelete,
  });

  final BuildContext parentContext;
  final CardBalanceSummary summary;
  final double? balanceShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isEn = ref.watch(
      userProfileProvider.select((p) => p.language == AppLanguage.en),
    );
    final balanceHidden = ref.watch(
      userProfileProvider.select((p) => p.balanceHidden),
    );
    final card = summary.card;
    final accent = Color(card.colorHex);
    final paylaterSummary = card.isPaylater
        ? ref.watch(paylaterAccountByCardIdProvider(card.id))
        : null;
    final balance = card.isPaylater
        ? (paylaterSummary?.availableLimit ?? card.creditLimit)
        : summary.currentBalance;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(
          color: ds.cardBorder.withValues(alpha: 0.7),
          width: 1,
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.32),
                  ),
                ),
                child: Icon(
                  cardIconFromKey(card.iconKey),
                  color: accent,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            card.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                        if (card.isDefault) ...[
                          const SizedBox(width: 6),
                          _SheetBadge(
                            label: isEn ? 'Primary' : 'Utama',
                            color: accent,
                          ),
                        ],
                        if (card.isHidden) ...[
                          const SizedBox(width: 6),
                          _SheetBadge(
                            label: isEn ? 'Hidden' : 'Tersembunyi',
                            color: theme.colorScheme.onSurfaceVariant,
                            icon: LucideIcons.eyeOff,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      card.kind.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              MihuuIconButton(
                icon: LucideIcons.x,
                tooltip: isEn ? 'Close' : 'Tutup',
                size: 36,
                iconSize: 18,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withValues(alpha: 0.09),
                  theme.colorScheme.onSurface.withValues(alpha: 0.03),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: ds.cardBorder.withValues(alpha: 0.55),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      card.isPaylater
                          ? (isEn ? 'Available limit' : 'Limit tersedia')
                          : (isEn ? 'Current balance' : 'Saldo saat ini'),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (balanceShare != null && !balanceHidden) ...[
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          isEn
                              ? '${(balanceShare! * 100).round()}% of main balance'
                              : '${(balanceShare! * 100).round()}% dari saldo utama',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: accent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                SafeCurrencyText(
                  balanceHidden
                      ? _maskedAmount
                      : CurrencyFormatter.format(balance),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                    color: balance < 0 && !balanceHidden
                        ? ds.expenseColor
                        : theme.colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (card.isPaylater) ...[
                      Expanded(
                        child: _SummaryMetric(
                          label: isEn ? 'Used' : 'Terpakai',
                          value: balanceHidden
                              ? _maskedAmount
                              : CurrencyFormatter.format(
                                  paylaterSummary?.usedLimit ?? 0,
                                ),
                          color: ds.expenseColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryMetric(
                          label: 'Limit',
                          value: balanceHidden
                              ? _maskedAmount
                              : CurrencyFormatter.format(card.creditLimit),
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryMetric(
                          label: isEn ? 'Cutoff / Due' : 'Cetak / Tempo',
                          value:
                              '${card.billingDay ?? '-'} / ${card.dueDay ?? '-'}',
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ] else ...[
                      Expanded(
                        child: _SummaryMetric(
                          label: isEn ? 'Initial' : 'Saldo awal',
                          value: balanceHidden
                              ? _maskedAmount
                              : CurrencyFormatter.format(card.initialBalance),
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryMetric(
                          label: isEn ? 'Income' : 'Masuk',
                          value: balanceHidden
                              ? _maskedAmount
                              : CurrencyFormatter.format(summary.totalIncome),
                          color: ds.incomeColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryMetric(
                          label: isEn ? 'Expense' : 'Keluar',
                          value: balanceHidden
                              ? _maskedAmount
                              : CurrencyFormatter.format(summary.totalExpense),
                          color: ds.expenseColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (card.isPaylater) ...[
            _ManagementRow(
              icon: LucideIcons.receiptText,
              label: isEn
                  ? 'View PayLater Statements'
                  : 'Lihat Tagihan PayLater',
              color: theme.colorScheme.primary,
              onTap: () {
                Navigator.of(context).pop();
                if (!parentContext.mounted) return;
                parentContext.push('/paylater-detail?cardId=${card.id}');
              },
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: _QuickActionTile(
                  icon: LucideIcons.history,
                  label: isEn ? 'History' : 'Riwayat',
                  onTap: () {
                    Navigator.of(context).pop();
                    if (!parentContext.mounted) return;
                    ref
                        .read(historyFilterProvider.notifier)
                        .filterByCard(card.id);
                    parentContext.push('/riwayat');
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionTile(
                  icon: LucideIcons.arrowLeftRight,
                  label: 'Transfer',
                  onTap: () {
                    Navigator.of(context).pop();
                    if (!parentContext.mounted) return;
                    showWalletTransferSheet(
                      parentContext,
                      initialFromCardId: card.id,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickActionTile(
                  icon: LucideIcons.scale,
                  label: isEn ? 'Reconcile' : 'Cek Selisih',
                  onTap: () {
                    Navigator.of(context).pop();
                    if (!parentContext.mounted) return;
                    parentContext.push('/cek-selisih', extra: card.id);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionTile(
                  icon: LucideIcons.pencil,
                  label: isEn ? 'Edit Card' : 'Edit Kartu',
                  onTap: () {
                    Navigator.of(context).pop();
                    if (!parentContext.mounted) return;
                    showCardFormSheet(parentContext, existing: card);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (!card.isDefault) ...[
            _ManagementRow(
              icon: LucideIcons.star,
              label: isEn ? 'Set as Primary Wallet' : 'Jadikan Dompet Utama',
              color: theme.colorScheme.onSurface,
              onTap: () => _setDefault(context, ref, card, isEn),
            ),
            const SizedBox(height: 8),
          ],
          _ManagementRow(
            icon: card.isHidden ? LucideIcons.eye : LucideIcons.eyeOff,
            label: card.isHidden
                ? (isEn
                    ? 'Show in Main Balance'
                    : 'Tampilkan di Total Saldo')
                : (isEn
                    ? 'Hide from Main Balance'
                    : 'Sembunyikan dari Total Saldo'),
            color: theme.colorScheme.onSurface,
            onTap: () => _toggleHidden(context, ref, card, isEn),
          ),
          const SizedBox(height: 8),
          _ManagementRow(
            icon: LucideIcons.trash2,
            label: isEn ? 'Delete Card' : 'Hapus Kartu',
            color: ds.expenseColor,
            backgroundColor: ds.expenseSurface.withValues(alpha: 0.65),
            onTap: () {
              Navigator.of(context).pop();
              if (!parentContext.mounted) return;
              onDelete();
            },
          ),
        ],
      ),
    );
  }

  Future<void> _setDefault(
    BuildContext context,
    WidgetRef ref,
    CardEntity card,
    bool isEn,
  ) async {
    try {
      await ref.read(cardRepositoryProvider).setDefaultCard(card.id);
      if (!context.mounted) return;
      Navigator.of(context).pop();
      if (!parentContext.mounted) return;
      showMihuuToast(
        parentContext,
        isEn
            ? '"${card.name}" is now your primary wallet.'
            : '${card.name} dijadikan dompet utama.',
      );
    } on CardFailure catch (e) {
      if (!context.mounted) return;
      showMihuuToast(context, e.message);
    }
  }

  Future<void> _toggleHidden(
    BuildContext context,
    WidgetRef ref,
    CardEntity card,
    bool isEn,
  ) async {
    final nextHidden = !card.isHidden;
    try {
      await ref.read(cardRepositoryProvider).setCardHidden(
            id: card.id,
            isHidden: nextHidden,
          );
      if (!context.mounted) return;
      Navigator.of(context).pop();
      if (!parentContext.mounted) return;
      showMihuuToast(
        parentContext,
        nextHidden
            ? (isEn
                ? '"${card.name}" hidden from main balance.'
                : '${card.name} disembunyikan dari Total Saldo.')
            : (isEn
                ? '"${card.name}" shown in main balance.'
                : '${card.name} ditampilkan di Total Saldo.'),
      );
    } on CardFailure catch (e) {
      if (!context.mounted) return;
      showMihuuToast(context, e.message);
    }
  }
}

class _SheetBadge extends StatelessWidget {
  const _SheetBadge({
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 10.5,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.96,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.045),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.55),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 17,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManagementRow extends StatelessWidget {
  const _ManagementRow({
    required this.icon,
    required this.label,
    required this.color,
    this.backgroundColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color? backgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.985,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: backgroundColor ??
              theme.colorScheme.onSurface.withValues(alpha: 0.045),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: backgroundColor != null
                ? color.withValues(alpha: 0.18)
                : ds.cardBorder.withValues(alpha: 0.55),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: color.withValues(alpha: 0.65),
            ),
          ],
        ),
      ),
    );
  }
}
