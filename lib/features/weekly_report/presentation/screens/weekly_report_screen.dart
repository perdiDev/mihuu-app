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
import '../../../tips/domain/entities/financial_tip.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/weekly_report_calculator.dart';

class WeeklyReportScreen extends ConsumerWidget {
  const WeeklyReportScreen({super.key});

  static final _dateFmt = DateFormat('d MMM', 'id_ID');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final activeDateFmt = isEn ? DateFormat('d MMM', 'en_US') : _dateFmt;
    final now = DateTime.now();
    final weekStartsOnMonday = ref.watch(
      userProfileProvider.select((s) => s.weekStartsOnMonday),
    );
    final currentMonthAsync = ref.watch(
      monthlyTransactionsProvider(year: now.year, month: now.month),
    );
    final prevMonthDate = DateTime(now.year, now.month - 1);
    final prevMonthAsync = ref.watch(
      monthlyTransactionsProvider(
        year: prevMonthDate.year,
        month: prevMonthDate.month,
      ),
    );

    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom + 28;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Weekly Report' : 'Rapor Mingguan',
            subtitle: isEn
                ? 'Last 7 days review + Mihuu cat stamp'
                : 'Evaluasi 7 hari terakhir + stempel kucing Mihuu',
            showBack: true,
          ),
          Expanded(
            child: currentMonthAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    isEn
                        ? 'Sorry, weekly report could not be loaded.'
                        : 'Maaf, rapor mingguan belum bisa dimuat.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              data: (currentTxs) {
                final prevTxs = prevMonthAsync.asData?.value ?? const [];
                final report = WeeklyReportCalculator.compute(
                  allTransactions: [...currentTxs, ...prevTxs],
                  now: now,
                  weekStartsOnMonday: weekStartsOnMonday,
                );
                final stampColor = switch (report.stamp) {
                  WeeklyStampKind.frugalQueen => ds.incomeColor,
                  WeeklyStampKind.tinyLeakWarning => ds.expenseColor,
                  WeeklyStampKind.stableWeek => theme.colorScheme.primary,
                };

                return ListView(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPadding),
                  children: [
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            '${activeDateFmt.format(report.startDate)} – ${activeDateFmt.format(report.endDate)}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Transform.rotate(
                            angle: -0.06,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: stampColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: stampColor,
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.cat,
                                    size: 20,
                                    color: stampColor,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    report.stamp.label,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      color: stampColor,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            report.stamp.subtitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label:
                                isEn ? '7-Day Expense' : 'Pengeluaran 7 Hari',
                            value: CurrencyFormatter.format(report.totalExpense),
                            color: ds.expenseColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            label: isEn ? '7-Day Income' : 'Pemasukan 7 Hari',
                            value: CurrencyFormatter.format(report.totalIncome),
                            color: ds.incomeColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: isEn ? 'Daily Average' : 'Rata-rata / Hari',
                            value: CurrencyFormatter.format(
                              report.dailyAverageExpense,
                            ),
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            label: isEn ? 'Top Category' : 'Kategori Terbesar',
                            value: report.topCategoryName,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.sparkles,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              isEn
                                  ? '${report.transactionCount} transactions logged · ${report.smallExpenseCount} small treats (≤ Rp50k).'
                                  : '${report.transactionCount} transaksi tercatat · ${report.smallExpenseCount} jajan kecil (≤ Rp50rb).',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Builder(
                      builder: (context) {
                        final tip = pickContextualFinancialTip(
                          now: now,
                          categoryHint: report.topCategoryName,
                        );
                        return MihuuSurfaceCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    LucideIcons.lightbulb,
                                    size: 18,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    isEn
                                        ? '1-Min Tip · ${tip.category}'
                                        : 'Tips 1 Menit · ${tip.category}',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                tip.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tip.body,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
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
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
