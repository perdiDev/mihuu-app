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
import '../../domain/entities/shopping_item_entity.dart';
import '../providers/shopping_list_providers.dart';

class ShoppingListScreen extends ConsumerWidget {
  const ShoppingListScreen({super.key, this.isShellTab = false});

  final bool isShellTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final itemsAsync = ref.watch(shoppingItemsProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    final navClearance = isShellTab ? MihuuBottomNav.visualHeight : 0.0;

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(right: 4, bottom: 92 + navClearance),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: isEn ? 'Add Item' : 'Tambah Barang',
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            useRootNavigator: true,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const _AddShoppingItemSheet(),
          ),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Shopping List' : 'Daftar Belanja',
            subtitle: isEn
                ? 'Check off at checkout, becomes 1 transaction'
                : 'Centang di kasir, otomatis jadi 1 transaksi',
            showBack: !isShellTab,
          ),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn
                      ? 'Failed to load shopping list.'
                      : 'Gagal memuat daftar belanja.',
                ),
              ),
              data: (items) {
                final totals = ShoppingListTotals.fromItems(items);
                return Column(
                  children: [
                    Expanded(
                      child: items.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(28),
                                child: Text(
                                  isEn
                                      ? 'Your shopping list is empty. Add monthly groceries or minimarket items here.'
                                      : 'Daftar belanja masih kosong. Tambahkan kebutuhan bulanan atau minimarket di sini.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                return _ShoppingItemTile(
                                  item: item,
                                  isEn: isEn,
                                  onToggle: () => ref
                                      .read(shoppingListRepositoryProvider)
                                      .toggleChecked(
                                        item.id,
                                        isChecked: !item.isChecked,
                                      ),
                                  onDelete: () => ref
                                      .read(shoppingListRepositoryProvider)
                                      .deleteItem(item.id),
                                );
                              },
                            ),
                    ),
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        12,
                        16,
                        16 +
                            MediaQuery.viewPaddingOf(context).bottom +
                            navClearance,
                      ),
                      decoration: BoxDecoration(
                        color: ds.cardBackground,
                        border: Border(
                          top: BorderSide(
                            color: ds.cardBorder.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  isEn
                                      ? 'Checked (${totals.checkedItems} items)'
                                      : 'Dicentang (${totals.checkedItems} item)',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.format(totals.checkedTotal),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          MihuuButton(
                            label: isEn ? 'Finish Shopping' : 'Selesai Belanja',
                            icon: LucideIcons.circleCheck,
                            onPressed: totals.checkedTotal <= 0
                                ? null
                                : () =>
                                    _finishShopping(context, ref, items, isEn),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _finishShopping(
    BuildContext context,
    WidgetRef ref,
    List<ShoppingItemEntity> allItems,
    bool isEn,
  ) async {
    final checked = allItems.where((i) => i.isChecked).toList();
    final total = checked.fold<int>(0, (sum, i) => sum + i.subtotal);
    if (checked.isEmpty || total <= 0) return;

    final confirmed = await showMihuuConfirmDialog(
      context,
      title: isEn ? 'Log shopping now?' : 'Catat belanja sekarang?',
      message: isEn
          ? '${checked.length} items (${CurrencyFormatter.format(total)}) will be logged as 1 expense transaction.'
          : '${checked.length} barang (${CurrencyFormatter.format(total)}) akan dicatat sebagai 1 transaksi pengeluaran.',
    );
    if (!confirmed || !context.mounted) return;

    try {
      final cards = await ref.read(cardRepositoryProvider).watchCards().first;
      final regularCards =
          cards.where((c) => !c.isPaylater).toList(growable: false);
      final activeCards = regularCards.isNotEmpty ? regularCards : cards;
      final categories = await ref
          .read(transactionRepositoryProvider)
          .watchCategoriesByType(TransactionKind.expense)
          .first;
      if (activeCards.isEmpty || categories.isEmpty) {
        if (context.mounted) {
          showMihuuToast(
            context,
            isEn
                ? 'Make sure cards & categories are available.'
                : 'Pastikan kartu & kategori sudah tersedia.',
          );
        }
        return;
      }

      final shoppingCategory = categories.firstWhere(
        (c) =>
            c.name.toLowerCase().contains('belanja') ||
            c.name.toLowerCase().contains('shop'),
        orElse: () => categories.first,
      );
      final noteLines = checked
          .map(
            (i) =>
                '${i.name} x${i.quantity} (${CurrencyFormatter.format(i.subtotal)})',
          )
          .join('\n');

      await ref.read(transactionRepositoryProvider).saveTransaction(
            title: isEn
                ? 'Shopping (${checked.length} items)'
                : 'Belanja (${checked.length} item)',
            amount: total,
            type: TransactionKind.expense,
            categoryId: shoppingCategory.id,
            cardId: activeCards.first.id,
            occurredAt: DateTime.now().toUtc(),
            note: noteLines,
            tag: 'belanja',
          );
      await ref.read(shoppingListRepositoryProvider).clearChecked();

      if (context.mounted) {
        showMihuuToast(
          context,
          isEn
              ? 'Shopping transaction ${CurrencyFormatter.format(total)} saved!'
              : 'Transaksi belanja ${CurrencyFormatter.format(total)} berhasil dicatat!',
        );
      }
    } on Exception catch (e) {
      if (context.mounted) {
        showMihuuToast(
          context,
          isEn
              ? 'Failed to log shopping: $e'
              : 'Gagal mencatat belanja: $e',
        );
      }
    }
  }
}

class _ShoppingItemTile extends StatelessWidget {
  const _ShoppingItemTile({
    required this.item,
    required this.isEn,
    required this.onToggle,
    required this.onDelete,
  });

  final ShoppingItemEntity item;
  final bool isEn;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MihuuPressable(
      onTap: onToggle,
      pressedScale: 0.985,
      child: MihuuSurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(
              item.isChecked ? LucideIcons.circleCheck : LucideIcons.circle,
              color: item.isChecked
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              size: 21,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      decoration:
                          item.isChecked ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(
                    '${item.quantity}x • ${CurrencyFormatter.format(item.estimatedPrice)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              CurrencyFormatter.format(item.subtotal),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            MihuuIconButton(
              icon: LucideIcons.trash2,
              tooltip: isEn ? 'Delete' : 'Hapus',
              size: 32,
              iconSize: 15,
              bordered: false,
              backgroundColor: Colors.transparent,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddShoppingItemSheet extends ConsumerStatefulWidget {
  const _AddShoppingItemSheet();

  @override
  ConsumerState<_AddShoppingItemSheet> createState() =>
      _AddShoppingItemSheetState();
}

class _AddShoppingItemSheetState extends ConsumerState<_AddShoppingItemSheet> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final ds = MihuuDesignSystem.of(context);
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
              isEn ? 'Add Shopping Item' : 'Tambah Barang Belanja',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _nameCtrl,
              label: isEn ? 'Item name' : 'Nama barang',
              hint: isEn
                  ? 'e.g. Rice 5kg, Laundry Soap'
                  : 'Mis. Beras 5kg, Sabun Cuci',
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: MihuuTextField(
                    controller: _priceCtrl,
                    label: isEn
                        ? 'Estimated price (Rp)'
                        : 'Estimasi harga (Rp)',
                    hint: '15000',
                    textCapitalization: TextCapitalization.none,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 96,
                  child: MihuuTextField(
                    controller: _qtyCtrl,
                    label: isEn ? 'Qty' : 'Jumlah',
                    textCapitalization: TextCapitalization.none,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            MihuuButton(
              label: isEn ? 'Add to List' : 'Tambah ke Daftar',
              icon: LucideIcons.plus,
              expand: true,
              onPressed: () async {
                final price = int.tryParse(
                      _priceCtrl.text.replaceAll(RegExp(r'\D'), ''),
                    ) ??
                    0;
                final qty = int.tryParse(
                      _qtyCtrl.text.replaceAll(RegExp(r'\D'), ''),
                    ) ??
                    1;
                try {
                  await ref.read(shoppingListRepositoryProvider).addItem(
                        name: _nameCtrl.text,
                        estimatedPrice: price,
                        quantity: qty,
                      );
                  if (context.mounted) Navigator.of(context).pop();
                } on ArgumentError catch (e) {
                  if (context.mounted) {
                    showMihuuToast(context, e.message.toString());
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
