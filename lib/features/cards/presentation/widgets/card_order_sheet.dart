import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/card_entity.dart';
import '../providers/card_order_provider.dart';
import 'card_icon_helper.dart';

Future<void> showCardOrderSheet(
  BuildContext context, {
  required List<CardBalanceSummary> summaries,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _CardOrderSheetContent(summaries: summaries),
  );
}

class _CardOrderSheetContent extends ConsumerStatefulWidget {
  const _CardOrderSheetContent({required this.summaries});

  final List<CardBalanceSummary> summaries;

  @override
  ConsumerState<_CardOrderSheetContent> createState() =>
      _CardOrderSheetContentState();
}

class _CardOrderSheetContentState
    extends ConsumerState<_CardOrderSheetContent> {
  late List<CardBalanceSummary> _items;

  @override
  void initState() {
    super.initState();
    _items = List<CardBalanceSummary>.of(widget.summaries);
  }

  void _sortByBalanceDesc() {
    setState(() {
      _items.sort((a, b) => b.currentBalance.compareTo(a.currentBalance));
    });
  }

  void _sortByBalanceAsc() {
    setState(() {
      _items.sort((a, b) => a.currentBalance.compareTo(b.currentBalance));
    });
  }

  void _sortByName() {
    setState(() {
      _items.sort(
        (a, b) => a.card.name.toLowerCase().compareTo(b.card.name.toLowerCase()),
      );
    });
  }

  Future<void> _save() async {
    final ids = _items.map((e) => e.card.id).toList(growable: false);
    await ref.read(cardOrderProvider.notifier).setOrder(ids);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEn = ref.watch(
      userProfileProvider.select((p) => p.language == AppLanguage.en),
    );
    final balanceHidden = ref.watch(
      userProfileProvider.select((p) => p.balanceHidden),
    );

    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Text(
            isEn ? 'Reorder wallets' : 'Atur urutan dompet',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isEn
                ? 'Drag items or pick a quick sort option.'
                : 'Geser daftar atau pilih urutan cepat di bawah.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                MihuuChip(
                  label: isEn ? 'Highest balance' : 'Saldo terbesar',
                  icon: LucideIcons.arrowDownWideNarrow,
                  selected: false,
                  onTap: _sortByBalanceDesc,
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: isEn ? 'Lowest balance' : 'Saldo terkecil',
                  icon: LucideIcons.arrowUpNarrowWide,
                  selected: false,
                  onTap: _sortByBalanceAsc,
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: isEn ? 'Name A–Z' : 'Nama A–Z',
                  icon: LucideIcons.arrowDownAZ,
                  selected: false,
                  onTap: _sortByName,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: ReorderableListView.builder(
              shrinkWrap: true,
              buildDefaultDragHandles: false,
              itemCount: _items.length,
              onReorderItem: (oldIndex, newIndex) {
                setState(() {
                  final moved = _items.removeAt(oldIndex);
                  _items.insert(newIndex, moved);
                });
              },
              itemBuilder: (context, index) {
                final summary = _items[index];
                final card = summary.card;
                final accent = Color(card.colorHex);
                return Container(
                  key: ValueKey<int>(card.id),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.45,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          cardIconFromKey(card.iconKey),
                          size: 17,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              card.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              balanceHidden
                                  ? 'Rp••••••'
                                  : CurrencyFormatter.format(
                                      summary.currentBalance,
                                    ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      ReorderableDragStartListener(
                        index: index,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            LucideIcons.gripVertical,
                            size: 18,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          MihuuButton(
            label: isEn ? 'Save order' : 'Simpan urutan',
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
