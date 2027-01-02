import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/reconcile_calculation.dart';

class ReconcileScreen extends ConsumerStatefulWidget {
  const ReconcileScreen({super.key, this.initialCardId});

  final int? initialCardId;

  @override
  ConsumerState<ReconcileScreen> createState() => _ReconcileScreenState();
}

class _ReconcileScreenState extends ConsumerState<ReconcileScreen> {
  final _actualCtrl = TextEditingController();
  int? _selectedCardId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedCardId = widget.initialCardId;
  }

  @override
  void dispose() {
    _actualCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final cardsAsync = ref.watch(cardBalanceSummariesProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Balance Reconciliation' : 'Cek Selisih Saldo',
            subtitle: isEn
                ? 'Match records with the actual cash in your wallet'
                : 'Cocokkan catatan dengan uang asli di dompet',
            showBack: true,
          ),
          Expanded(
            child: cardsAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn ? 'Failed to load wallets.' : 'Gagal memuat daftar dompet.',
                ),
              ),
              data: (allBalances) {
                final balances = allBalances
                    .where((b) => !b.card.isPaylater)
                    .toList(growable: false);
                if (balances.isEmpty) {
                  return Center(
                    child: Text(
                      isEn
                          ? 'Add a wallet or card first.'
                          : 'Tambahkan dompet atau kartu dulu ya.',
                    ),
                  );
                }

                final selected = balances.firstWhere(
                  (b) => b.card.id == _selectedCardId,
                  orElse: () => balances.first,
                );
                final recorded = selected.currentBalance;
                final parsedActual = int.tryParse(
                  _actualCtrl.text.replaceAll(RegExp(r'\D'), ''),
                );
                final calc = parsedActual == null
                    ? null
                    : ReconcileCalculation.compute(
                        recordedBalance: recorded,
                        actualBalance: parsedActual,
                      );

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
                  children: [
                    Text(
                      isEn
                          ? 'Select Wallet / Account'
                          : 'Pilih Dompet / Rekening',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: balances.map((b) {
                        return MihuuChip(
                          label: b.card.name,
                          selected: b.card.id == selected.card.id,
                          onTap: () => setState(() {
                            _selectedCardId = b.card.id;
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn
                                ? 'Recorded balance (${selected.card.name})'
                                : 'Saldo di catatan (${selected.card.name})',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyFormatter.format(recorded),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    MihuuTextField(
                      controller: _actualCtrl,
                      label: isEn
                          ? 'Actual balance right now (Rp)'
                          : 'Nominal uang asli saat ini (Rp)',
                      hint: isEn ? 'e.g. 250000' : 'Mis. 250000',
                      keyboardType: TextInputType.number,
                      textCapitalization: TextCapitalization.none,
                      onChanged: (_) => setState(() {}),
                    ),
                    if (calc != null) ...[
                      const SizedBox(height: 16),
                      MihuuSurfaceCard(
                        padding: const EdgeInsets.all(16),
                        borderColor: calc.isBalanced
                            ? ds.incomeColor.withValues(alpha: 0.5)
                            : theme.colorScheme.primary.withValues(alpha: 0.45),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  calc.isBalanced
                                      ? LucideIcons.circleCheck
                                      : LucideIcons.scale,
                                  color: calc.isBalanced
                                      ? ds.incomeColor
                                      : (calc.isSurplus
                                          ? ds.incomeColor
                                          : ds.expenseColor),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  calc.isBalanced
                                      ? (isEn
                                          ? 'Balance matches!'
                                          : 'Saldo sudah cocok!')
                                      : calc.isSurplus
                                          ? (isEn
                                              ? 'Surplus of ${CurrencyFormatter.format(calc.absoluteDifference)}'
                                              : 'Ada lebih ${CurrencyFormatter.format(calc.absoluteDifference)}')
                                          : (isEn
                                              ? 'Shortage of ${CurrencyFormatter.format(calc.absoluteDifference)}'
                                              : 'Ada selisih kurang ${CurrencyFormatter.format(calc.absoluteDifference)}'),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              calc.isBalanced
                                  ? (isEn
                                      ? 'Your records match your actual cash exactly.'
                                      : 'Catatan keuanganmu sama persis dengan uang asli.')
                                  : calc.isSurplus
                                      ? (isEn
                                          ? 'Log this difference as adjustment income to keep your balance accurate.'
                                          : 'Catat selisih ini sebagai pemasukan penyesuaian agar saldo akurat.')
                                      : (isEn
                                          ? 'Log this difference as an unrecorded expense to keep your balance accurate.'
                                          : 'Catat selisih ini sebagai pengeluaran lupa catat agar saldo akurat.'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (!calc.isBalanced) ...[
                              const SizedBox(height: 14),
                              MihuuButton(
                                label: _isSaving
                                    ? (isEn ? 'Saving...' : 'Menyimpan...')
                                    : (isEn
                                        ? 'Record Adjustment'
                                        : 'Catat sebagai Lupa Catat / Penyesuaian'),
                                icon: LucideIcons.check,
                                expand: true,
                                onPressed: _isSaving
                                    ? null
                                    : () => _recordAdjustment(
                                          context: context,
                                          cardId: selected.card.id,
                                          calc: calc,
                                          isEn: isEn,
                                        ),
                              ),
                            ],
                          ],
                        ),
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

  Future<void> _recordAdjustment({
    required BuildContext context,
    required int cardId,
    required ReconcileCalculation calc,
    required bool isEn,
  }) async {
    setState(() => _isSaving = true);
    try {
      final isIncome = calc.isSurplus;
      final kind = isIncome ? TransactionKind.income : TransactionKind.expense;
      final categories = await ref
          .read(transactionRepositoryProvider)
          .watchCategoriesByType(kind)
          .first;
      final categoryId = categories.isNotEmpty
          ? categories.last.id
          : throw StateError(
              isEn
                  ? 'Adjustment category not found.'
                  : 'Kategori penyesuaian tidak ditemukan.',
            );

      await ref.read(transactionRepositoryProvider).saveTransaction(
            title: isIncome
                ? (isEn ? 'Balance Adjustment (+)' : 'Penyesuaian Saldo (+)')
                : (isEn ? 'Unrecorded / Difference' : 'Lupa Catat / Selisih'),
            amount: calc.absoluteDifference,
            type: kind,
            categoryId: categoryId,
            cardId: cardId,
            occurredAt: DateTime.now().toUtc(),
            note: isEn
                ? 'Quick reconcile: recorded ${CurrencyFormatter.format(calc.recordedBalance)} → actual ${CurrencyFormatter.format(calc.actualBalance)}'
                : 'Penyesuaian cepat: catatan ${CurrencyFormatter.format(calc.recordedBalance)} → asli ${CurrencyFormatter.format(calc.actualBalance)}',
            tag: 'rekonsiliasi',
          );

      if (!context.mounted) return;
      _actualCtrl.clear();
      showMihuuToast(
        context,
        isEn ? 'Balance adjusted!' : 'Saldo berhasil disesuaikan!',
      );
      setState(() {});
    } on Object catch (e) {
      if (context.mounted) {
        showMihuuToast(
          context,
          isEn
              ? 'Failed to adjust balance: $e'
              : 'Gagal menyesuaikan saldo: $e',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
