import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';

class WorthItScreen extends ConsumerWidget {
  const WorthItScreen({super.key});

  static const int maxWorthItPerMonth = 3;
  static final _monthFmt = DateFormat('MMMM yyyy', 'id_ID');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final txAsync = ref.watch(
      monthlyTransactionsProvider(year: now.year, month: now.month),
    );
    final theme = Theme.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: 'Pembelian Paling Worth It',
            subtitle:
                'Pilih 1–$maxWorthItPerMonth pembelian terbaik ${_monthFmt.format(now)}',
            showBack: true,
          ),
          Expanded(
            child: txAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => const Center(
                child: Text('Gagal memuat transaksi bulan ini.'),
              ),
              data: (allTxs) {
                final expenses = allTxs
                    .where((t) => t.type == TransactionKind.expense)
                    .toList();
                final starred = expenses.where((t) => t.isWorthIt).toList();
                final starredTotal =
                    starred.fold<int>(0, (sum, t) => sum + t.amount);

                if (expenses.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Text(
                        'Belum ada pengeluaran bulan ini untuk diberi bintang.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
                  children: [
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFD99A1E)
                                  .withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              LucideIcons.star,
                              color: Color(0xFFD99A1E),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${starred.length} / $maxWorthItPerMonth dipilih',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Total yang paling bikin senang: ${CurrencyFormatter.format(starredTotal)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...expenses.map((tx) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _WorthItRow(
                          transaction: tx,
                          onToggle: () async {
                            final next = !tx.isWorthIt;
                            if (next && starred.length >= maxWorthItPerMonth) {
                              showMihuuToast(
                                context,
                                'Maksimal $maxWorthItPerMonth pembelian paling worth it per bulan ya.',
                              );
                              return;
                            }
                            await ref
                                .read(transactionRepositoryProvider)
                                .setWorthIt(tx.id, isWorthIt: next);
                          },
                        ),
                      );
                    }),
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

class _WorthItRow extends StatelessWidget {
  const _WorthItRow({
    required this.transaction,
    required this.onToggle,
  });

  final TransactionEntity transaction;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = transaction.isWorthIt;
    return MihuuPressable(
      onTap: onToggle,
      pressedScale: 0.985,
      child: MihuuSurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        borderColor: selected
            ? const Color(0xFFD99A1E).withValues(alpha: 0.6)
            : null,
        child: Row(
          children: [
            Icon(
              LucideIcons.star,
              size: 20,
              color: selected
                  ? const Color(0xFFD99A1E)
                  : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    transaction.categoryName ?? 'Lainnya',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              CurrencyFormatter.format(transaction.amount),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
