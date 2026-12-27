import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/domain/entities/paylater_entities.dart';
import '../../../cards/domain/repositories/card_repository.dart';
import '../../../cards/presentation/providers/paylater_providers.dart';
import '../widgets/paylater_payment_sheet.dart';

class PaylaterDetailScreen extends ConsumerWidget {
  const PaylaterDetailScreen({
    super.key,
    required this.cardId,
  });

  final int cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(paylaterAccountByCardIdProvider(cardId));
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    if (account == null) {
      return MihuuThemedScaffold(
        body: Column(
          children: [
            const MihuuHeader(
              title: 'Detail PayLater',
              showBack: true,
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Akun PayLater tidak ditemukan.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: account.cardName,
            subtitle:
                'Cetak tgl ${account.billingDay} · Tempo tgl ${account.dueDay}',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                _PaylaterSummaryHeader(account: account),
                const SizedBox(height: 20),
                Text(
                  'Tagihan',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                if (account.statements.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: ds.cardBackground,
                      borderRadius: BorderRadius.circular(ds.cardRadius),
                      border: Border.all(
                        color: ds.cardBorder.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          LucideIcons.receiptText,
                          size: 32,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Belum ada tagihan berjalan',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Catat pengeluaran dengan dompet ${account.cardName} atau isi saldo awal tagihan dari menu edit kartu.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (final statement in account.statements) ...[
                    _StatementMonthCard(
                      statement: statement,
                      onTap: () => showModalBottomSheet<void>(
                        context: context,
                        useRootNavigator: true,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => _StatementDetailSheet(
                          cardId: account.cardId,
                          billingYear: statement.billingYear,
                          billingMonth: statement.billingMonth,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaylaterSummaryHeader extends StatelessWidget {
  const _PaylaterSummaryHeader({required this.account});

  final PaylaterAccountSummary account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final accent = Color(account.colorHex);
    final ratio = account.utilizationRatio;
    final currentCycle = account.currentCycleStatement(DateTime.now());

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: BorderRadius.circular(ds.cardRadius),
        border: Border.all(
          color: ds.cardBorder.withValues(alpha: 0.7),
          width: ds.borderWidth,
        ),
        boxShadow: ds.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Total Tagihan',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        MihuuPressable(
                          onTap: () => showMihuuToast(
                            context,
                            'Bunga cicilan menambah tagihan, tetapi tidak mengurangi limit kredit.',
                          ),
                          child: Icon(
                            LucideIcons.info,
                            size: 13,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.format(account.totalUnpaidBill),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        color: account.totalUnpaidBill > 0
                            ? ds.expenseColor
                            : ds.incomeColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Sisa Limit',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    CurrencyFormatter.format(account.availableLimit),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: account.availableLimit > 0
                          ? ds.incomeColor
                          : ds.expenseColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (account.totalUnpaidInterest > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pokok',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          CurrencyFormatter.format(account.usedLimit),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 26,
                    color: ds.cardBorder.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bunga',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          CurrencyFormatter.format(account.totalUnpaidInterest),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 6,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: constraints.maxWidth * ratio,
                          child: ColoredBox(
                            color: ratio > 0.8 ? ds.expenseColor : accent,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Limit Terpakai ${CurrencyFormatter.format(account.usedLimit)} / ${CurrencyFormatter.format(account.creditLimit)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          if (currentCycle != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Text(
                    'Tagihan Siklus Berjalan',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    CurrencyFormatter.format(currentCycle.remainingAmount),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatementMonthCard extends StatelessWidget {
  const _StatementMonthCard({
    required this.statement,
    required this.onTap,
  });

  final PaylaterMonthlyStatement statement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final monthLabel = DateFormat('MMMM yyyy', 'id_ID').format(
      DateTime(statement.billingYear, statement.billingMonth),
    );
    final dueLabel = DateFormat('d MMM yyyy', 'id_ID').format(statement.dueDate);
    final (badgeBg, badgeFg) = switch (statement.status) {
      PaylaterStatementStatus.overdue => (ds.expenseSurface, ds.expenseColor),
      PaylaterStatementStatus.billed => (
          theme.colorScheme.primary.withValues(alpha: 0.12),
          theme.colorScheme.primary,
        ),
      PaylaterStatementStatus.upcoming => (
          theme.colorScheme.surfaceContainerHighest,
          theme.colorScheme.onSurfaceVariant,
        ),
      PaylaterStatementStatus.paid => (ds.incomeSurface, ds.incomeColor),
    };

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.985,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: BorderRadius.circular(ds.cardRadius),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.68),
            width: ds.borderWidth,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        monthLabel,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          statement.status.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: badgeFg,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jatuh tempo $dueLabel',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  statement.remainingAmount > 0 ? 'Sisa' : 'Terbayar',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  CurrencyFormatter.format(
                    statement.remainingAmount > 0
                        ? statement.remainingAmount
                        : statement.paidTotal,
                  ),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: statement.remainingAmount > 0
                        ? ds.expenseColor
                        : ds.incomeColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatementDetailSheet extends ConsumerWidget {
  const _StatementDetailSheet({
    required this.cardId,
    required this.billingYear,
    required this.billingMonth,
  });

  final int cardId;
  final int billingYear;
  final int billingMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(paylaterAccountByCardIdProvider(cardId));
    if (account == null) return const SizedBox.shrink();
    final statement = account.statements
        .where(
          (s) => s.billingYear == billingYear && s.billingMonth == billingMonth,
        )
        .firstOrNull;
    if (statement == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final monthLabel = DateFormat('MMMM yyyy', 'id_ID').format(
      DateTime(billingYear, billingMonth),
    );
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: ds.cardBorder.withValues(alpha: 0.7)),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      monthLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Sisa tagihan ${CurrencyFormatter.format(statement.remainingAmount)} · ${statement.status.label}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              MihuuIconButton(
                icon: LucideIcons.x,
                tooltip: 'Tutup',
                size: 36,
                iconSize: 18,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                if (statement.openingBalanceTotal > 0) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Saldo Awal Tagihan',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Bisa diubah jika ada penyesuaian/refund',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(
                            statement.openingBalanceTotal,
                          ),
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 6),
                        MihuuIconButton(
                          icon: LucideIcons.pencil,
                          tooltip: 'Edit saldo awal',
                          size: 32,
                          iconSize: 15,
                          onPressed: () => _showEditOpeningBalanceDialog(
                            context,
                            ref,
                            currentAmount: statement.openingBalanceTotal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  'Rincian Tagihan',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                for (final entry in statement.entries)
                  if (entry.entryType != PaylaterEntryType.openingBalance)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.installmentIndex != null &&
                                          entry.installmentTotal != null
                                      ? '${entry.title} (${entry.installmentIndex}/${entry.installmentTotal})'
                                      : entry.title,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  entry.entryType == PaylaterEntryType.refund
                                      ? 'Refund / Pengurang'
                                      : entry.entryType == PaylaterEntryType.fee
                                          ? 'Biaya / Admin'
                                          : 'Transaksi',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            entry.entryType.isCredit
                                ? '-${CurrencyFormatter.format(entry.amount)}'
                                : CurrencyFormatter.format(entry.amount),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: entry.entryType.isCredit
                                  ? ds.incomeColor
                                  : theme.colorScheme.onSurface,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          if (entry.transactionId == null)
                            MihuuIconButton(
                              icon: LucideIcons.trash2,
                              tooltip: 'Hapus',
                              size: 30,
                              iconSize: 14,
                              color: ds.expenseColor,
                              onPressed: () => ref
                                  .read(paylaterRepositoryProvider)
                                  .deleteEntry(entry.id),
                            ),
                        ],
                      ),
                    ),
                if (statement.payments.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Riwayat Pembayaran',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final p in statement.payments)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateFormat('d MMM yyyy', 'id_ID')
                                      .format(p.paidAt.toLocal()),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (p.lateFee > 0)
                                  Text(
                                    'Termasuk denda ${CurrencyFormatter.format(p.lateFee)}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: ds.expenseColor,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            '-${CurrencyFormatter.format(p.amount)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: ds.incomeColor,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          MihuuIconButton(
                            icon: LucideIcons.trash2,
                            tooltip: 'Hapus pembayaran',
                            size: 32,
                            iconSize: 15,
                            color: ds.expenseColor,
                            onPressed: () async {
                              final confirmed = await showMihuuConfirmDialog(
                                context,
                                title: 'Hapus pembayaran?',
                                message:
                                    'Saldo dompet sumber, status tagihan, dan limit PayLater akan dikembalikan otomatis.',
                              );
                              if (!confirmed || !context.mounted) return;
                              await ref
                                  .read(paylaterRepositoryProvider)
                                  .deleteBillPayment(p.id);
                            },
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: MihuuButton(
                  label: 'Penyesuaian',
                  icon: LucideIcons.plus,
                  variant: MihuuButtonVariant.secondary,
                  height: 44,
                  onPressed: () => _showAdjustmentSheet(context, ref),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MihuuButton(
                  label: 'Bayar Tagihan',
                  icon: LucideIcons.check,
                  height: 44,
                  onPressed: statement.remainingAmount > 0
                      ? () {
                          Navigator.of(context).pop();
                          showPaylaterPaymentSheet(
                            context,
                            account: account,
                            statement: statement,
                          );
                        }
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showEditOpeningBalanceDialog(
    BuildContext context,
    WidgetRef ref, {
    required int currentAmount,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditOpeningBalanceSheet(
        cardId: cardId,
        billingYear: billingYear,
        billingMonth: billingMonth,
        currentAmount: currentAmount,
      ),
    );
  }

  Future<void> _showAdjustmentSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AdjustmentSheet(
        cardId: cardId,
        billingYear: billingYear,
        billingMonth: billingMonth,
      ),
    );
  }
}

class _EditOpeningBalanceSheet extends ConsumerStatefulWidget {
  const _EditOpeningBalanceSheet({
    required this.cardId,
    required this.billingYear,
    required this.billingMonth,
    required this.currentAmount,
  });

  final int cardId;
  final int billingYear;
  final int billingMonth;
  final int currentAmount;

  @override
  ConsumerState<_EditOpeningBalanceSheet> createState() =>
      _EditOpeningBalanceSheetState();
}

class _EditOpeningBalanceSheetState
    extends ConsumerState<_EditOpeningBalanceSheet> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(
      text: RupiahInputFormatter.formatDigits(widget.currentAmount.toString()),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final inset = MediaQuery.viewInsetsOf(context).bottom +
        MediaQuery.viewPaddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 18, 20, inset + 20),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Edit Saldo Awal Tagihan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            keyboardType: TextInputType.number,
            inputFormatters: const [RupiahInputFormatter()],
            autofocus: true,
            decoration: const InputDecoration(prefixText: 'Rp '),
          ),
          const SizedBox(height: 16),
          MihuuButton(
            label: 'Simpan',
            expand: true,
            onPressed: () async {
              final digits = _ctrl.text.replaceAll(RegExp(r'[^0-9]'), '');
              final next = digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0);
              await ref
                  .read(paylaterRepositoryProvider)
                  .upsertOpeningBalanceForCycle(
                    cardId: widget.cardId,
                    billingYear: widget.billingYear,
                    billingMonth: widget.billingMonth,
                    amount: next,
                  );
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

class _AdjustmentSheet extends ConsumerStatefulWidget {
  const _AdjustmentSheet({
    required this.cardId,
    required this.billingYear,
    required this.billingMonth,
  });

  final int cardId;
  final int billingYear;
  final int billingMonth;

  @override
  ConsumerState<_AdjustmentSheet> createState() => _AdjustmentSheetState();
}

class _AdjustmentSheetState extends ConsumerState<_AdjustmentSheet> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _amountCtrl = TextEditingController();
  PaylaterEntryType _entryType = PaylaterEntryType.fee;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final inset = MediaQuery.viewInsetsOf(context).bottom +
        MediaQuery.viewPaddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 18, 20, inset + 20),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Tambah Penyesuaian / Biaya',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              MihuuChip(
                label: 'Biaya / Admin',
                selected: _entryType == PaylaterEntryType.fee,
                onTap: () =>
                    setState(() => _entryType = PaylaterEntryType.fee),
              ),
              MihuuChip(
                label: 'Refund / Pengurang',
                selected: _entryType == PaylaterEntryType.refund,
                onTap: () =>
                    setState(() => _entryType = PaylaterEntryType.refund),
              ),
            ],
          ),
          const SizedBox(height: 12),
          MihuuTextField(
            controller: _titleCtrl,
            label: 'Keterangan',
            hint: _entryType == PaylaterEntryType.refund
                ? 'Mis. Refund pesanan'
                : 'Mis. Biaya admin / materai',
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: ds.cardBackground,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ds.cardBorder),
            ),
            child: Row(
              children: [
                Text(
                  'Rp ',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [RupiahInputFormatter()],
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    decoration: InputDecoration(
                      hintText: '0',
                      hintStyle: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurfaceVariant
                            .withValues(alpha: 0.6),
                        fontWeight: FontWeight.w500,
                      ),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          MihuuButton(
            label: 'Simpan',
            expand: true,
            onPressed: () async {
              final digits =
                  _amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
              final amt = digits.isEmpty ? 0 : (int.tryParse(digits) ?? 0);
              if (amt <= 0) return;
              try {
                await ref.read(paylaterRepositoryProvider).addAdjustmentEntry(
                      cardId: widget.cardId,
                      billingYear: widget.billingYear,
                      billingMonth: widget.billingMonth,
                      entryType: _entryType,
                      amount: amt,
                      title: _titleCtrl.text,
                    );
                if (context.mounted) Navigator.of(context).pop();
              } on CardFailure catch (e) {
                if (context.mounted) showMihuuToast(context, e.message);
              }
            },
          ),
        ],
      ),
    );
  }
}
