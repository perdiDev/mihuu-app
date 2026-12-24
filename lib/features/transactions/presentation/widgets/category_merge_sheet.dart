import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../providers/transaction_providers.dart';
import 'category_icon_helper.dart';

Future<void> showCategoryMergeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _CategoryMergeSheet(),
  );
}

class _CategoryMergeSheet extends ConsumerStatefulWidget {
  const _CategoryMergeSheet();

  @override
  ConsumerState<_CategoryMergeSheet> createState() =>
      _CategoryMergeSheetState();
}

class _CategoryMergeSheetState extends ConsumerState<_CategoryMergeSheet> {
  TransactionKind _type = TransactionKind.expense;
  int? _sourceId;
  int? _targetId;
  bool _merging = false;

  Future<void> _confirmMerge(List<CategoryEntity> categories) async {
    final source =
        categories.where((c) => c.id == _sourceId).firstOrNull;
    final target =
        categories.where((c) => c.id == _targetId).firstOrNull;
    if (source == null || target == null) return;
    if (source.id == target.id) {
      showMihuuToast(context, 'Pilih dua kategori yang berbeda ya.');
      return;
    }

    final confirmed = await showMihuuConfirmDialog(
      context,
      title: 'Gabung "${source.name}" → "${target.name}"?',
      message:
          'Semua transaksi, split, budget, template, dan aturan berulang dari "${source.name}" akan dipindahkan ke "${target.name}" tanpa kehilangan riwayat. Kategori "${source.name}" lalu dihapus.',
      confirmLabel: 'Gabung Aman',
    );
    if (!confirmed || !mounted) return;

    setState(() => _merging = true);
    try {
      final moved = await ref
          .read(transactionRepositoryProvider)
          .mergeCategories(
            sourceCategoryId: source.id,
            targetCategoryId: target.id,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      showMihuuToast(
        context,
        'Berhasil! $moved transaksi dari "${source.name}" pindah ke "${target.name}".',
      );
    } on TransactionFailure catch (e) {
      if (mounted) {
        setState(() => _merging = false);
        showMihuuToast(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final categoriesAsync = ref.watch(categoriesByTypeProvider(_type));

    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        24 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Gabung Kategori Aman',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Satukan dua kategori yang mirip tanpa kehilangan satu pun riwayat transaksi.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                MihuuChip(
                  label: 'Pengeluaran',
                  selected: _type == TransactionKind.expense,
                  onTap: () => setState(() {
                    _type = TransactionKind.expense;
                    _sourceId = null;
                    _targetId = null;
                  }),
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: 'Pemasukan',
                  selected: _type == TransactionKind.income,
                  onTap: () => setState(() {
                    _type = TransactionKind.income;
                    _sourceId = null;
                    _targetId = null;
                  }),
                ),
              ],
            ),
            const SizedBox(height: 16),
            categoriesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: MihuuLoader()),
              ),
              error: (_, _) => const Text('Gagal memuat daftar kategori.'),
              data: (categories) {
                if (categories.length < 2) {
                  return Text(
                    'Butuh minimal 2 kategori untuk bisa digabung.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '1. Kategori yang akan dipindah (asal):',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final cat in categories)
                          MihuuChip(
                            label: cat.name,
                            icon: categoryIconFromKey(cat.iconKey),
                            selected: _sourceId == cat.id,
                            onTap: () => setState(() {
                              _sourceId = cat.id;
                              if (_targetId == cat.id) _targetId = null;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '2. Gabungkan ke kategori (tujuan):',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final cat in categories)
                          if (cat.id != _sourceId)
                            MihuuChip(
                              label: cat.name,
                              icon: categoryIconFromKey(cat.iconKey),
                              selected: _targetId == cat.id,
                              onTap: () =>
                                  setState(() => _targetId = cat.id),
                            ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    MihuuButton(
                      label: _merging ? 'Menggabungkan...' : 'Gabung Sekarang',
                      icon: LucideIcons.merge,
                      expand: true,
                      height: 48,
                      onPressed: (_merging ||
                              _sourceId == null ||
                              _targetId == null)
                          ? null
                          : () => _confirmMerge(categories),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
