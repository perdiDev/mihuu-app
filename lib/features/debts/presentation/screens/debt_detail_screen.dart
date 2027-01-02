import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../domain/entities/debt_entity.dart';
import '../../domain/usecases/calculate_installment_schedule.dart';
import '../providers/debt_providers.dart';
import '../widgets/debt_form_sheet.dart';
import '../widgets/debt_payment_sheet.dart';

class DebtDetailScreen extends ConsumerWidget {
  const DebtDetailScreen({super.key, required this.debtId});

  final int debtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);
    final debtsAsync = ref.watch(debtsStreamProvider);
    final debt =
        debtsAsync.value?.where((d) => d.id == debtId).firstOrNull;

    if (debtsAsync.isLoading && debt == null) {
      return const MihuuThemedScaffold(
        body: Center(child: MihuuLoader()),
      );
    }

    if (debt == null) {
      return MihuuThemedScaffold(
        body: Column(
          children: [
            const MihuuHeader(
              title: 'Detail Catatan',
              showBack: true,
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Catatan tidak ditemukan atau sudah dihapus.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final isDebt = debt.type == DebtType.debt;
    final accentColor = debt.isSettled
        ? ds.incomeColor
        : (isDebt ? ds.expenseColor : cs.primary);
    final dateFmt = DateFormat('d MMM yyyy', 'id_ID');
    final schedule = const CalculateInstallmentSchedule().fromDebt(debt);
    final activeItem = schedule?.items
        .where((i) => i.status != InstallmentStatus.paid)
        .firstOrNull;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: debt.name,
            subtitle: debt.counterparty,
            showBack: true,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MihuuIconButton(
                  tooltip: 'Edit',
                  icon: LucideIcons.pencil,
                  size: 36,
                  iconSize: 17,
                  onPressed: () {
                    showModalBottomSheet<bool>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => DebtFormSheet(existing: debt),
                    );
                  },
                ),
                const SizedBox(width: 8),
                MihuuIconButton(
                  tooltip: 'Hapus',
                  icon: LucideIcons.trash2,
                  size: 36,
                  iconSize: 17,
                  color: ds.expenseColor,
                  onPressed: () async {
                    final confirmed = await showMihuuConfirmDialog(
                      context,
                      title: 'Hapus catatan ini?',
                      message:
                          'Semua riwayat cicilan untuk "${debt.name}" juga akan ikut terhapus.',
                      confirmLabel: 'Hapus',
                    );
                    if (!confirmed) return;
                    try {
                      await ref.read(debtRepositoryProvider).deleteDebt(debt.id);
                      if (context.mounted) Navigator.of(context).pop();
                    } on Object catch (_) {
                      if (context.mounted) {
                        showMihuuToast(
                          context,
                          'Gagal menghapus catatan. Coba lagi ya.',
                          type: MihuuToastType.error,
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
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
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _Stat(
                              label: 'Terbayar',
                              value: CurrencyFormatter.format(debt.totalPaid),
                              color: accentColor,
                            ),
                          ),
                          Expanded(
                            child: _Stat(
                              label: 'Sisa',
                              value: CurrencyFormatter.format(
                                debt.remainingAmount,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _Stat(
                              label: 'Total Tagihan',
                              value: CurrencyFormatter.format(
                                debt.totalPayableAmount,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 7,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: debt.progressRatio.clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: accentColor,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!debt.isSettled) ...[
                  const SizedBox(height: 14),
                  MihuuButton(
                    label: isDebt ? 'Catat Cicilan' : 'Terima Pembayaran',
                    icon: LucideIcons.plus,
                    expand: true,
                    onPressed: () {
                      showModalBottomSheet<bool>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => DebtPaymentSheet(
                          debt: debt,
                          suggestedInstallmentAmount: activeItem?.amount,
                          installmentIndex: activeItem?.index,
                        ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: ds.cardBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: ds.cardBorder.withValues(alpha: 0.72),
                      width: ds.borderWidth,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailRow(
                        label: 'Pokok Pinjaman',
                        value: CurrencyFormatter.format(debt.principalAmount),
                      ),
                      if (debt.tenureMonths != null)
                        _DetailRow(
                          label: 'Tenor',
                          value: '${debt.tenureMonths} bulan',
                        ),
                      if (debt.upfrontFee > 0)
                        _DetailRow(
                          label: debt.upfrontFeeMode ==
                                  DebtUpfrontFeeMode.deduct
                              ? 'Biaya Admin (potong pencairan)'
                              : 'Biaya Admin (tambah ke tagihan)',
                          value: CurrencyFormatter.format(debt.upfrontFee),
                        ),
                      if (debt.installmentFee > 0)
                        _DetailRow(
                          label: 'Biaya Cicilan',
                          value: CurrencyFormatter.format(debt.installmentFee),
                        ),
                      if (debt.totalLateFee > 0)
                        _DetailRow(
                          label: 'Total Denda',
                          value: CurrencyFormatter.format(debt.totalLateFee),
                          valueColor: ds.expenseColor,
                        ),
                    ],
                  ),
                ),
                if (schedule != null && schedule.items.isNotEmpty) ...[
                  Text(
                    'Jadwal Cicilan Bulanan',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...schedule.items.map((item) {
                    final statusColor = switch (item.status) {
                      InstallmentStatus.paid => ds.incomeColor,
                      InstallmentStatus.overdue => ds.expenseColor,
                      InstallmentStatus.upcoming => cs.onSurfaceVariant,
                    };
                    final statusBg = switch (item.status) {
                      InstallmentStatus.paid => ds.incomeSurface,
                      InstallmentStatus.overdue => ds.expenseSurface,
                      InstallmentStatus.upcoming => cs.surfaceContainerHighest,
                    };
                    final statusLabel = switch (item.status) {
                      InstallmentStatus.paid => 'Lunas',
                      InstallmentStatus.overdue => 'Terlewat',
                      InstallmentStatus.upcoming => 'Sisa Tagihan',
                    };
                    final isPaid = item.status == InstallmentStatus.paid;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: MihuuPressable(
                        onTap: isPaid
                            ? null
                            : () {
                                showModalBottomSheet<bool>(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => DebtPaymentSheet(
                                    debt: debt,
                                    suggestedInstallmentAmount: item.amount,
                                    installmentIndex: item.index,
                                    initialPaidAt: item.dueDate,
                                  ),
                                );
                              },
                        pressedScale: 0.985,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: ds.cardBackground,
                            border: Border.all(
                              color: item.status == InstallmentStatus.overdue
                                  ? ds.expenseColor.withValues(alpha: 0.45)
                                  : ds.cardBorder.withValues(alpha: 0.72),
                              width: ds.borderWidth,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${item.index}/${item.totalCount} • ${CurrencyFormatter.format(item.amount)}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.2,
                                            color: cs.onSurface,
                                          ),
                                        ),
                                        if (item.dueDate != null) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            'Jatuh tempo ${dateFmt.format(item.dueDate!)}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: cs.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusBg,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      statusLabel,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (item.lateFee > 0 || !isPaid) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    if (item.lateFee > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: ds.expenseSurface,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Denda ${CurrencyFormatter.format(item.lateFee)}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: ds.expenseColor,
                                          ),
                                        ),
                                      ),
                                    const Spacer(),
                                    if (!isPaid)
                                      MihuuPressable(
                                        onTap: () async {
                                          await ref
                                              .read(debtRepositoryProvider)
                                              .addPayment(
                                                debtId: debt.id,
                                                amount: item.amount,
                                                installmentIndex: item.index,
                                                paidAt: item.dueDate ??
                                                    DateTime.now(),
                                                affectWalletBalance: false,
                                                note:
                                                    'Cicilan ke-${item.index}',
                                              );
                                          if (context.mounted) {
                                            showMihuuToast(
                                              context,
                                              'Cicilan ke-${item.index} ditandai lunas',
                                              type: MihuuToastType.success,
                                            );
                                          }
                                        },
                                        pressedScale: 0.94,
                                        child: Text(
                                          'Tandai Lunas',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: cs.primary,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                ],
                Text(
                  'Riwayat Pembayaran (${debt.payments.length})',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 10),
                if (debt.payments.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Belum ada pembayaran yang dicatat.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  ...debt.payments.map(
                    (p) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: ds.cardBackground,
                        border: Border.all(
                          color: ds.cardBorder.withValues(alpha: 0.72),
                          width: ds.borderWidth,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  CurrencyFormatter.format(p.amount),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                    color: cs.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  [
                                    dateFmt.format(p.paidAt),
                                    if (p.installmentIndex != null)
                                      'Cicilan #${p.installmentIndex}',
                                    if (p.lateFee > 0)
                                      'Denda ${CurrencyFormatter.format(p.lateFee)}',
                                    if (p.note != null) p.note!,
                                  ].join(' • '),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          MihuuIconButton(
                            tooltip: 'Edit pembayaran',
                            icon: LucideIcons.pencil,
                            size: 32,
                            iconSize: 14,
                            bordered: false,
                            backgroundColor: cs.surfaceContainerHighest,
                            color: cs.onSurfaceVariant,
                            onPressed: () {
                              showModalBottomSheet<bool>(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => DebtPaymentSheet(
                                  debt: debt,
                                  existingPayment: p,
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 6),
                          MihuuIconButton(
                            tooltip: 'Hapus pembayaran',
                            icon: LucideIcons.x,
                            size: 32,
                            iconSize: 15,
                            bordered: false,
                            backgroundColor: cs.surfaceContainerHighest,
                            color: cs.onSurfaceVariant,
                            onPressed: () async {
                              try {
                                await ref
                                    .read(debtRepositoryProvider)
                                    .deletePayment(p.id);
                                if (context.mounted) {
                                  showMihuuToast(
                                    context,
                                    'Pembayaran dihapus',
                                    type: MihuuToastType.success,
                                  );
                                }
                              } on Object catch (_) {
                                if (context.mounted) {
                                  showMihuuToast(
                                    context,
                                    'Gagal menghapus pembayaran. Coba lagi ya.',
                                    type: MihuuToastType.error,
                                  );
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: valueColor ?? cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: color ?? cs.onSurface,
          ),
        ),
      ],
    );
  }
}
