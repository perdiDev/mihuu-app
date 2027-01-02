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
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/price_book_entry_entity.dart';
import '../providers/price_book_providers.dart';

class PriceBookScreen extends ConsumerStatefulWidget {
  const PriceBookScreen({super.key});

  @override
  ConsumerState<PriceBookScreen> createState() => _PriceBookScreenState();
}

class _PriceBookScreenState extends ConsumerState<PriceBookScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _trendLabel(PriceTrend trend, bool isEn) {
    if (!isEn) return trend.label;
    return switch (trend) {
      PriceTrend.up => 'Up',
      PriceTrend.down => 'Down',
      PriceTrend.steady => 'Steady',
    };
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final dateFmt = DateFormat('d MMM yyyy', isEn ? 'en_US' : 'id_ID');
    final entriesAsync = ref.watch(priceBookEntriesProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final query = _searchCtrl.text.trim().toLowerCase();

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 4, bottom: 12),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: isEn ? 'Log Item Price' : 'Catat Harga Barang',
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            useRootNavigator: true,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const _PriceBookFormSheet(),
          ),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Price Notebook' : 'Buku Catatan Harga',
            subtitle: isEn
                ? 'Compare routine prices across stores'
                : 'Bandingkan harga rutin antar toko',
            showBack: true,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: MihuuTextField(
              controller: _searchCtrl,
              label: isEn ? 'Search item or store' : 'Cari barang atau toko',
              hint: isEn
                  ? 'Search items (coffee, skincare, soap...)'
                  : 'Cari barang (kopi, skincare, sabun...)',
              prefixIcon: LucideIcons.search,
              textCapitalization: TextCapitalization.none,
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: entriesAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn
                      ? 'Failed to load price notebook.'
                      : 'Gagal memuat buku harga.',
                ),
              ),
              data: (entries) {
                final summaries = PriceBookItemSummary.groupEntries(entries)
                    .where(
                      (s) =>
                          query.isEmpty ||
                          s.itemName.toLowerCase().contains(query) ||
                          s.entries.any(
                            (e) => e.storeName.toLowerCase().contains(query),
                          ),
                    )
                    .toList();

                if (summaries.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Text(
                        isEn
                            ? 'No price history yet. Log your routine item prices to see which store is cheapest.'
                            : 'Belum ada riwayat harga. Catat harga barang rutinmu supaya tahu toko mana yang paling murah.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: summaries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final s = summaries[index];
                    final trendColor = switch (s.trend) {
                      PriceTrend.up => ds.expenseColor,
                      PriceTrend.down => ds.incomeColor,
                      PriceTrend.steady => theme.colorScheme.onSurfaceVariant,
                    };
                    return MihuuSurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  s.itemName,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: trendColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _trendLabel(s.trend, isEn),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: trendColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Cheapest: ${CurrencyFormatter.format(s.cheapest.price)} at ${s.cheapest.storeName}${s.cheapest.unitLabel != null ? ' (${s.cheapest.unitLabel})' : ''}'
                                : 'Termurah: ${CurrencyFormatter.format(s.cheapest.price)} di ${s.cheapest.storeName}${s.cheapest.unitLabel != null ? ' (${s.cheapest.unitLabel})' : ''}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: ds.incomeColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          ...s.entries.take(3).map((e) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${e.storeName} • ${dateFmt.format(e.recordedAt.toLocal())}',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    CurrencyFormatter.format(e.price),
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  MihuuIconButton(
                                    icon: LucideIcons.x,
                                    tooltip: isEn ? 'Delete' : 'Hapus',
                                    size: 26,
                                    iconSize: 13,
                                    bordered: false,
                                    backgroundColor: Colors.transparent,
                                    onPressed: () => ref
                                        .read(priceBookRepositoryProvider)
                                        .deleteEntry(e.id),
                                  ),
                                ],
                              ),
                            );
                          }),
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

class _PriceBookFormSheet extends ConsumerStatefulWidget {
  const _PriceBookFormSheet();

  @override
  ConsumerState<_PriceBookFormSheet> createState() =>
      _PriceBookFormSheetState();
}

class _PriceBookFormSheetState extends ConsumerState<_PriceBookFormSheet> {
  final _itemCtrl = TextEditingController();
  final _storeCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();

  @override
  void dispose() {
    _itemCtrl.dispose();
    _storeCtrl.dispose();
    _priceCtrl.dispose();
    _unitCtrl.dispose();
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
              isEn ? 'Log Item Price' : 'Catat Harga Barang',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _itemCtrl,
              label: isEn ? 'Item name' : 'Nama barang',
              hint: isEn
                  ? 'e.g. Oat Milk, Sunscreen, Coffee'
                  : 'Mis. Susu Oat, Sunscreen, Kopi Bubuk',
            ),
            const SizedBox(height: 10),
            MihuuTextField(
              controller: _storeCtrl,
              label: isEn ? 'Store / Marketplace' : 'Toko / Marketplace',
              hint: isEn
                  ? 'e.g. Indomaret, Alfamart, Shopee'
                  : 'Mis. Indomaret, Alfamart, Shopee',
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: MihuuTextField(
                    controller: _priceCtrl,
                    label: isEn ? 'Price (Rp)' : 'Harga (Rp)',
                    hint: '35000',
                    textCapitalization: TextCapitalization.none,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MihuuTextField(
                    controller: _unitCtrl,
                    label: isEn ? 'Size (optional)' : 'Ukuran (opsional)',
                    hint: '1L / 50ml / 200g',
                    textCapitalization: TextCapitalization.none,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            MihuuButton(
              label: isEn ? 'Save Price' : 'Simpan Harga',
              icon: LucideIcons.check,
              expand: true,
              onPressed: () async {
                final price = int.tryParse(
                      _priceCtrl.text.replaceAll(RegExp(r'\D'), ''),
                    ) ??
                    0;
                try {
                  await ref.read(priceBookRepositoryProvider).addEntry(
                        itemName: _itemCtrl.text,
                        storeName: _storeCtrl.text,
                        price: price,
                        unitLabel: _unitCtrl.text,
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
