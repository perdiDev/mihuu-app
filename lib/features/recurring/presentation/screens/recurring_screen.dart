import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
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
import '../../domain/entities/recurring_entity.dart';
import '../providers/recurring_providers.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  String _periodLabel(RecurringPeriod period, bool isEn) {
    if (!isEn) return period.label;
    return switch (period) {
      RecurringPeriod.daily => 'Daily',
      RecurringPeriod.weekly => 'Weekly',
      RecurringPeriod.monthly => 'Monthly',
      RecurringPeriod.yearly => 'Yearly',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final dateFmt = DateFormat('d MMM yyyy', isEn ? 'en_US' : 'id_ID');
    final listAsync = ref.watch(recurringListProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 4, bottom: 12),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: isEn ? 'Add Recurring' : 'Tambah Rutin',
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            useRootNavigator: true,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const _RecurringFormSheet(),
          ),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Recurring Transactions' : 'Transaksi Berulang',
            subtitle: isEn
                ? 'Salary, rent, data plans & auto bills'
                : 'Gaji, kos, kuota & langganan otomatis',
            showBack: true,
            trailing: MihuuIconButton(
              icon: LucideIcons.refreshCw,
              tooltip: isEn ? 'Process due items' : 'Proses yang jatuh tempo',
              onPressed: () async {
                final count = await ref
                    .read(recurringRepositoryProvider)
                    .processDueItems();
                if (!context.mounted) return;
                showMihuuToast(
                  context,
                  isEn
                      ? (count == 0
                          ? 'No recurring transactions are due yet.'
                          : '$count recurring transactions recorded!')
                      : (count == 0
                          ? 'Belum ada transaksi berulang yang jatuh tempo.'
                          : '$count transaksi berulang berhasil dicatat!'),
                );
              },
            ),
          ),
          Expanded(
            child: listAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn
                      ? 'Failed to load recurring transactions.'
                      : 'Gagal memuat transaksi berulang.',
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              LucideIcons.repeat,
                              size: 28,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            isEn
                                ? 'No recurring schedules yet'
                                : 'Belum ada jadwal rutin',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Add monthly salary, rent, data plans, or Spotify/Netflix subscriptions.'
                                : 'Tambahkan gaji bulanan, uang kos, kuota, atau langganan Spotify/Netflix.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isIncome = item.type == TransactionKind.income;
                    return MihuuSurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: (isIncome
                                      ? ds.incomeColor
                                      : ds.expenseColor)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              LucideIcons.repeat,
                              size: 19,
                              color:
                                  isIncome ? ds.incomeColor : ds.expenseColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: item.isActive
                                        ? null
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isEn
                                      ? '${_periodLabel(item.frequency, true)} • Next ${dateFmt.format(item.nextDueDate)}'
                                      : '${item.frequency.label} • Berikutnya ${dateFmt.format(item.nextDueDate)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormatter.formatSigned(
                                    item.amount,
                                    isIncome: isIncome,
                                  ),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: isIncome
                                        ? ds.incomeColor
                                        : ds.expenseColor,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              MihuuChip(
                                label: isEn
                                    ? (item.isActive ? 'Active' : 'Paused')
                                    : (item.isActive ? 'Aktif' : 'Jeda'),
                                selected: item.isActive,
                                onTap: () => ref
                                    .read(recurringRepositoryProvider)
                                    .toggleActive(item.id, !item.isActive),
                              ),
                              const SizedBox(height: 6),
                              MihuuIconButton(
                                icon: LucideIcons.trash2,
                                size: 30,
                                iconSize: 14,
                                color: ds.expenseColor,
                                onPressed: () => ref
                                    .read(recurringRepositoryProvider)
                                    .delete(item.id),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RecurringFormSheet extends ConsumerStatefulWidget {
  const _RecurringFormSheet();

  @override
  ConsumerState<_RecurringFormSheet> createState() =>
      _RecurringFormSheetState();
}

class _RecurringFormSheetState extends ConsumerState<_RecurringFormSheet> {
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  TransactionKind _type = TransactionKind.expense;
  RecurringPeriod _period = RecurringPeriod.monthly;
  DateTime _nextDue = DateTime.now();
  int? _categoryId;
  int? _cardId;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _save(bool isEn) async {
    final title = _titleCtrl.text.trim();
    final amount = int.tryParse(_amountCtrl.text.replaceAll(RegExp(r'\D'), ''));
    if (title.isEmpty) {
      setState(
        () => _error = isEn ? 'Title is required.' : 'Judul wajib diisi ya.',
      );
      return;
    }
    if (amount == null || amount <= 0) {
      setState(
        () => _error = isEn
            ? 'Amount must be greater than Rp0.'
            : 'Nominal harus lebih dari Rp0 ya.',
      );
      return;
    }
    if (_categoryId == null || _cardId == null) {
      setState(
        () => _error = isEn
            ? 'Please choose a category and card first.'
            : 'Pilih kategori dan kartu dulu ya.',
      );
      return;
    }
    setState(() => _saving = true);
    await ref.read(recurringRepositoryProvider).save(
          title: title,
          amount: amount,
          type: _type,
          categoryId: _categoryId!,
          cardId: _cardId!,
          frequency: _period,
          nextDueDate: _nextDue,
        );
    if (mounted) Navigator.of(context).pop();
  }

  String _periodLabel(RecurringPeriod period, bool isEn) {
    if (!isEn) return period.label;
    return switch (period) {
      RecurringPeriod.daily => 'Daily',
      RecurringPeriod.weekly => 'Weekly',
      RecurringPeriod.monthly => 'Monthly',
      RecurringPeriod.yearly => 'Yearly',
    };
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final categoriesAsync = ref.watch(categoriesByTypeProvider(_type));
    final cardsAsync = ref.watch(cardsListProvider);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEn ? 'Add Recurring Transaction' : 'Tambah Transaksi Berulang',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                MihuuChip(
                  label: isEn ? 'Expense' : 'Pengeluaran',
                  selected: _type == TransactionKind.expense,
                  onTap: () => setState(() {
                    _type = TransactionKind.expense;
                    _categoryId = null;
                  }),
                ),
                MihuuChip(
                  label: isEn ? 'Income' : 'Pemasukan',
                  selected: _type == TransactionKind.income,
                  onTap: () => setState(() {
                    _type = TransactionKind.income;
                    _categoryId = null;
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _titleCtrl,
              label: isEn ? 'Title' : 'Judul',
              hint: isEn
                  ? 'e.g. Rent, Spotify, Salary'
                  : 'Mis. Uang kos, Spotify, Gaji',
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _amountCtrl,
              label: isEn ? 'Amount (Rp)' : 'Nominal (Rp)',
              hint: isEn ? 'e.g. 500000' : 'Mis. 500000',
              textCapitalization: TextCapitalization.none,
            ),
            const SizedBox(height: 12),
            Text(
              isEn ? 'Frequency' : 'Frekuensi',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: RecurringPeriod.values.map((p) {
                return MihuuChip(
                  label: _periodLabel(p, isEn),
                  selected: _period == p,
                  onTap: () => setState(() => _period = p),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            categoriesAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (cats) {
                if (cats.isNotEmpty && _categoryId == null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && _categoryId == null) {
                      setState(() => _categoryId = cats.first.id);
                    }
                  });
                }
                return Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: cats.map((c) {
                    return MihuuChip(
                      label: c.name,
                      selected: _categoryId == c.id,
                      onTap: () => setState(() => _categoryId = c.id),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 10),
            cardsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (cards) {
                if (cards.isNotEmpty && _cardId == null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && _cardId == null) {
                      setState(() => _cardId = cards.first.id);
                    }
                  });
                }
                return Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: cards.map((card) {
                    return MihuuChip(
                      label: card.name,
                      selected: _cardId == card.id,
                      onTap: () => setState(() => _cardId = card.id),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 12),
            MihuuButton(
              label: isEn
                  ? 'Start: ${DateFormat('d MMM yyyy', 'en_US').format(_nextDue)}'
                  : 'Mulai: ${DateFormat('d MMM yyyy', 'id_ID').format(_nextDue)}',
              icon: LucideIcons.calendar,
              variant: MihuuButtonVariant.secondary,
              alignment: Alignment.centerLeft,
              expand: true,
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _nextDue,
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2032),
                );
                if (picked != null && mounted) {
                  setState(() => _nextDue = picked);
                }
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            MihuuButton(
              label: isEn ? 'Save Schedule' : 'Simpan Jadwal',
              icon: LucideIcons.check,
              expand: true,
              onPressed: _saving ? null : () => _save(isEn),
            ),
          ],
        ),
      ),
    );
  }
}
