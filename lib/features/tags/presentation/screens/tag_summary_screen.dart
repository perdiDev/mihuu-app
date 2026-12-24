import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/widgets/transaction_detail_sheet.dart';
import '../../../transactions/presentation/widgets/transaction_list_tile.dart';
import '../../domain/compute_tag_summary.dart';

class TagSummaryScreen extends ConsumerStatefulWidget {
  const TagSummaryScreen({super.key});

  @override
  ConsumerState<TagSummaryScreen> createState() => _TagSummaryScreenState();
}

class _TagSummaryScreenState extends ConsumerState<TagSummaryScreen> {
  String? _selectedTag;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final txAsync = ref.watch(
      monthlyTransactionsProvider(year: now.year, month: now.month),
    );
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom + 28;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Tag & Hashtag',
            subtitle: 'Ringkasan pengeluaran lintas kategori bulan ini',
            showBack: true,
          ),
          Expanded(
            child: txAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Maaf, data tag belum bisa dimuat.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              data: (txs) {
                final items = const ComputeTagSummaryUseCase().call(txs);
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.hash,
                            size: 40,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada hashtag bulan ini',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tambahkan #jastip, #diskon, atau #barengteman saat mencatat transaksi.',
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

                final selectedItem = _selectedTag == null
                    ? null
                    : items.where((i) => i.tag == _selectedTag).firstOrNull;

                return ListView(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, bottomPadding),
                  children: [
                    for (final item in items) ...[
                      MihuuPressable(
                        onTap: () {
                          setState(() {
                            _selectedTag =
                                _selectedTag == item.tag ? null : item.tag;
                          });
                        },
                        pressedScale: 0.985,
                        child: MihuuSurfaceCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      item.tag,
                                      style:
                                          theme.textTheme.labelLarge?.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${item.transactionCount} transaksi',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const Spacer(),
                                  Icon(
                                    _selectedTag == item.tag
                                        ? LucideIcons.chevronUp
                                        : LucideIcons.chevronDown,
                                    size: 18,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Keluar: ${CurrencyFormatter.format(item.totalExpense)}',
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: ds.expenseColor,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (item.totalIncome > 0)
                                    Text(
                                      'Masuk: ${CurrencyFormatter.format(item.totalIncome)}',
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: ds.incomeColor,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (selectedItem != null &&
                          selectedItem.tag == item.tag) ...[
                        const SizedBox(height: 6),
                        for (final tx in selectedItem.transactions)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: TransactionListTile(
                              transaction: tx,
                              onTap: () => showTransactionDetailSheet(
                                context,
                                transaction: tx,
                              ),
                              onDelete: () async {
                                final confirmed = await showMihuuConfirmDialog(
                                  context,
                                  title: 'Hapus transaksi?',
                                  message:
                                      'Transaksi "${tx.title}" akan dihapus.',
                                );
                                if (!confirmed || !context.mounted) return;
                                await ref
                                    .read(transactionRepositoryProvider)
                                    .deleteTransaction(tx.id);
                              },
                            ),
                          ),
                      ],
                      const SizedBox(height: 10),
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
