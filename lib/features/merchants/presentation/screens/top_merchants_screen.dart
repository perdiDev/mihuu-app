import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/top_merchant_calculator.dart';

class TopMerchantsScreen extends ConsumerStatefulWidget {
  const TopMerchantsScreen({super.key});

  @override
  ConsumerState<TopMerchantsScreen> createState() => _TopMerchantsScreenState();
}

class _TopMerchantsScreenState extends ConsumerState<TopMerchantsScreen> {
  bool _yearly = false;

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final now = DateTime.now();
    final start =
        _yearly ? DateTime(now.year, 1, 1) : DateTime(now.year, now.month, 1);
    final end = _yearly
        ? DateTime(now.year + 1, 1, 1)
        : DateTime(now.year, now.month + 1, 1);

    final txAsync = ref.watch(
      transactionsInRangeProvider(start: start, end: end),
    );
    final isHidden = ref.watch(
      userProfileProvider.select((s) => s.balanceHidden),
    );
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final periodText = _yearly
        ? (isEn ? 'this year' : 'tahun ini')
        : (isEn ? 'this month' : 'bulan ini');

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Top Merchants' : 'Top Merchant',
            subtitle: isEn
                ? 'Where you spend the most'
                : 'Tempat paling sering kamu jajan',
            showBack: true,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                MihuuChip(
                  label: isEn ? 'This Month' : 'Bulan Ini',
                  selected: !_yearly,
                  onTap: () => setState(() => _yearly = false),
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: isEn ? 'This Year' : 'Tahun Ini',
                  selected: _yearly,
                  onTap: () => setState(() => _yearly = true),
                ),
              ],
            ),
          ),
          Expanded(
            child: txAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    isEn
                        ? 'Could not load merchant leaderboard.'
                        : 'Leaderboard merchant belum bisa dimuat.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              data: (txs) {
                final ranked = TopMerchantCalculator.compute(txs);
                if (ranked.isEmpty) {
                  return Center(
                    child: MihuuSurfaceCard(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 34,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.store,
                            size: 36,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isEn
                                ? 'No spending data $periodText yet'
                                : 'Belum ada data jajan $periodText',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Log expenses with merchant/store names to fill the leaderboard automatically.'
                                : 'Catat pengeluaran dengan nama tempat/toko supaya leaderboard otomatis terisi.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final top = ranked.first;
                final maxAmount = top.totalAmount > 0 ? top.totalAmount : 1;

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
                  itemCount: ranked.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      final amountLabel = isHidden
                          ? 'Rp ••••'
                          : CurrencyFormatter.format(top.totalAmount);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: MihuuSurfaceCard(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  LucideIcons.trophy,
                                  size: 22,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isEn
                                          ? '#1 Winner $periodText'
                                          : 'Juara #1 $periodText',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isEn
                                          ? 'Spent $amountLabel at ${top.merchantName} $periodText'
                                          : 'Sudah habis $amountLabel di ${top.merchantName} $periodText',
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final entry = ranked[index - 1];
                    final ratio =
                        (entry.totalAmount / maxAmount).clamp(0.04, 1.0);
                    final amountText = isHidden
                        ? 'Rp ••••'
                        : CurrencyFormatter.format(entry.totalAmount);

                    return MihuuSurfaceCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: index <= 3
                                      ? theme.colorScheme.primary
                                          .withValues(alpha: 0.16)
                                      : theme.colorScheme.onSurface
                                          .withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '#$index',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: index <= 3
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.merchantName,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      isEn
                                          ? '${entry.visitCount}x transactions'
                                          : '${entry.visitCount}x transaksi',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                amountText,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: ds.expenseColor,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              height: 6,
                              width: double.infinity,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.07),
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: ratio,
                                child: ColoredBox(
                                  color: index == 1
                                      ? theme.colorScheme.primary
                                      : ds.expenseColor.withValues(alpha: 0.78),
                                ),
                              ),
                            ),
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
