import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/presentation/providers/paylater_providers.dart';
import '../../domain/entities/debt_entity.dart';
import '../providers/debt_providers.dart';
import '../widgets/debt_card.dart';
import '../widgets/debt_form_sheet.dart';
import '../widgets/debt_guide_sheets.dart';
import '../widgets/debt_payment_sheet.dart';
import '../widgets/paylater_account_card.dart';
import '../widgets/paylater_payment_sheet.dart';
import '../widgets/payoff_simulator_tab.dart';

enum _DebtsTab { debt, receivable, simulator }

class DebtsScreen extends ConsumerStatefulWidget {
  const DebtsScreen({super.key});

  @override
  ConsumerState<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends ConsumerState<DebtsScreen> {
  _DebtsTab _tab = _DebtsTab.debt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowWelcome());
  }

  Future<void> _maybeShowWelcome() async {
    final seen = await hasSeenDebtGuide();
    if (seen || !mounted) return;
    await markDebtGuideSeen();
    if (!mounted) return;
    await showDebtWelcomeSheet(context);
  }

  void _openAddSheet() {
    final initialType =
        _tab == _DebtsTab.receivable ? DebtType.receivable : DebtType.debt;
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DebtFormSheet(initialType: initialType),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);
    final debtsAsync = ref.watch(debtsStreamProvider);
    final summary = ref.watch(activeDebtsSummaryProvider);

    return MihuuThemedScaffold(
      floatingActionButton: _tab == _DebtsTab.simulator
          ? null
          : MihuuFab(
              label: 'Catat',
              icon: LucideIcons.plus,
              onPressed: _openAddSheet,
            ),
      body: Column(
        children: [
          MihuuHeader(
            title: 'Utang & Piutang',
            subtitle: 'Lacak cicilan & simulasi pelunasan',
            showBack: true,
            trailing: MihuuIconButton(
              icon: LucideIcons.circleHelp,
              tooltip: 'Panduan Utang & Piutang',
              size: 38,
              onPressed: () => showDebtHelpCenterSheet(context),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
            child: Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    icon: LucideIcons.arrowUpFromLine,
                    label: 'Total Utang',
                    amount: summary.totalActiveDebt,
                    count: summary.activeDebtCount,
                    accent: ds.expenseColor,
                    surface: ds.expenseSurface,
                    breakdown: (summary.fixedDebtTotal > 0 &&
                            summary.paylaterDebtTotal > 0)
                        ? 'Pinjaman ${CurrencyFormatter.format(summary.fixedDebtTotal)} · PayLater ${CurrencyFormatter.format(summary.paylaterDebtTotal)}'
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    icon: LucideIcons.arrowDownToLine,
                    label: 'Total Piutang',
                    amount: summary.totalActiveReceivable,
                    count: summary.activeReceivableCount,
                    accent: ds.incomeColor,
                    surface: ds.incomeSurface,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: _DebtsSegmentedBar(
              selected: _tab,
              onChanged: (next) => setState(() => _tab = next),
            ),
          ),
          Expanded(
            child: _tab == _DebtsTab.simulator
                ? PayoffSimulatorTab(
                    onAddDebt: () {
                      setState(() => _tab = _DebtsTab.debt);
                      _openAddSheet();
                    },
                  )
                : debtsAsync.when(
                    loading: () => const Center(child: MihuuLoader()),
                    error: (_, _) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Gagal memuat data utang & piutang. Coba buka ulang halaman ini ya.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: cs.error),
                        ),
                      ),
                    ),
                    data: (all) {
                      final targetType = _tab == _DebtsTab.debt
                          ? DebtType.debt
                          : DebtType.receivable;
                      final filtered =
                          all.where((d) => d.type == targetType).toList();
                      final paylaterAccounts = targetType == DebtType.debt
                          ? ref.watch(paylaterAccountSummariesProvider)
                          : const [];
                      if (filtered.isEmpty && paylaterAccounts.isEmpty) {
                        return _DebtsEmptyState(
                          isDebt: targetType == DebtType.debt,
                          onAdd: _openAddSheet,
                        );
                      }

                      if (targetType == DebtType.receivable) {
                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 2, 20, 100),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final debt = filtered[index];
                            return DebtCard(
                              debt: debt,
                              onTap: () {
                                context.push(
                                  '/utang-piutang-detail?debtId=${debt.id}',
                                );
                              },
                              onQuickPay: () {
                                showModalBottomSheet<bool>(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => DebtPaymentSheet(debt: debt),
                                );
                              },
                            );
                          },
                        );
                      }

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(20, 2, 20, 100),
                        children: [
                          if (paylaterAccounts.isNotEmpty) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                'PayLater & Kartu Kredit',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: cs.onSurfaceVariant,
                                    ),
                              ),
                            ),
                            for (final account in paylaterAccounts)
                              PaylaterAccountCard(
                                account: account,
                                onTap: () {
                                  context.push(
                                    '/paylater-detail?cardId=${account.cardId}',
                                  );
                                },
                                onQuickPay:
                                    account.nearestUnpaidStatement != null
                                        ? () => showPaylaterPaymentSheet(
                                              context,
                                              account: account,
                                              statement: account
                                                  .nearestUnpaidStatement!,
                                            )
                                        : null,
                              ),
                            if (filtered.isNotEmpty) const SizedBox(height: 8),
                          ],
                          if (filtered.isNotEmpty) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                'Pinjaman & Cicilan',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: cs.onSurfaceVariant,
                                    ),
                              ),
                            ),
                            for (final debt in filtered)
                              DebtCard(
                                debt: debt,
                                onTap: () {
                                  context.push(
                                    '/utang-piutang-detail?debtId=${debt.id}',
                                  );
                                },
                                onQuickPay: () {
                                  showModalBottomSheet<bool>(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) =>
                                        DebtPaymentSheet(debt: debt),
                                  );
                                },
                              ),
                          ],
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.amount,
    required this.count,
    required this.accent,
    required this.surface,
    this.breakdown,
  });

  final IconData icon;
  final String label;
  final int amount;
  final int count;
  final Color accent;
  final Color surface;
  final String? breakdown;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);
    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 15, color: accent),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count aktif',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            CurrencyFormatter.format(amount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: accent,
            ),
          ),
          if (breakdown != null) ...[
            const SizedBox(height: 3),
            Text(
              breakdown!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: cs.onSurfaceVariant,
                height: 1.25,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DebtsSegmentedBar extends StatelessWidget {
  const _DebtsSegmentedBar({
    required this.selected,
    required this.onChanged,
  });

  final _DebtsTab selected;
  final ValueChanged<_DebtsTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);
    final items = [
      (_DebtsTab.debt, 'Utang'),
      (_DebtsTab.receivable, 'Piutang'),
      (_DebtsTab.simulator, 'Simulator'),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(ds.buttonRadius + 2),
        border: Border.all(
          color: ds.cardBorder.withValues(alpha: 0.5),
          width: ds.borderWidth,
        ),
      ),
      child: Row(
        children: items.map((entry) {
          final isSelected = selected == entry.$1;
          return Expanded(
            child: MihuuPressable(
              onTap: () => onChanged(entry.$1),
              pressedScale: 0.96,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: isSelected ? ds.cardBackground : Colors.transparent,
                  borderRadius: BorderRadius.circular(ds.buttonRadius - 1),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  entry.$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected ? cs.onSurface : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _DebtsEmptyState extends StatelessWidget {
  const _DebtsEmptyState({
    required this.isDebt,
    required this.onAdd,
  });

  final bool isDebt;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(ds.cardRadius),
              ),
              child: Icon(
                LucideIcons.handCoins,
                size: 28,
                color: cs.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isDebt ? 'Belum ada catatan utang' : 'Belum ada catatan piutang',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isDebt
                  ? 'Catat cicilan atau pinjaman yang harus kamu bayar agar jatuh tempo tidak terlewat.'
                  : 'Catat uangmu yang dipinjam teman atau keluarga supaya mudah dipantau sampai kembali.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: cs.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(ds.buttonRadius),
              ),
              child: Text(
                isDebt
                    ? 'Contoh: PayLater HP Rp3.000.000 tenor 6 bulan atau pinjaman teman Rp250.000.'
                    : 'Contoh: Pinjaman Budi Rp500.000 atau talangan makan bareng kantor Rp150.000.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(height: 18),
            MihuuButton(
              label: isDebt ? 'Catat Utang Pertama' : 'Catat Piutang Pertama',
              icon: LucideIcons.plus,
              variant: MihuuButtonVariant.soft,
              onPressed: onAdd,
            ),
          ],
        ),
      ),
    );
  }
}
