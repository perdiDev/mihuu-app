import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/contrast_helper.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../tips/domain/entities/financial_tip.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/widgets/transaction_form_sheet.dart';
import '../../domain/weekly_report_calculator.dart';
import '../providers/weekly_report_reminder_provider.dart';
import '../widgets/weekly_budget_rule_bar.dart';
import '../widgets/weekly_expense_chart.dart';
import '../widgets/weekly_stamp_badge.dart';

class WeeklyReportScreen extends ConsumerWidget {
  const WeeklyReportScreen({
    super.key,
    this.targetDate,
  });

  /// Optional end date for viewing an archived weekly report. When omitted,
  /// shows the current week.
  final DateTime? targetDate;

  static final _dateFmtId = DateFormat('d MMM', 'id_ID');
  static final _dateFmtEn = DateFormat('d MMM', 'en_US');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final weekStartsOnMonday = ref.watch(
      userProfileProvider.select((s) => s.weekStartsOnMonday),
    );
    final activeDateFmt = isEn ? _dateFmtEn : _dateFmtId;
    final isArchived = targetDate != null;
    final effectiveNow = targetDate ?? DateTime.now();
    final effectiveDay = DateTime(
      effectiveNow.year,
      effectiveNow.month,
      effectiveNow.day,
    );
    final rangeStart = isArchived
        ? effectiveDay.subtract(const Duration(days: 13))
        : effectiveDay.subtract(const Duration(days: 14));
    final rangeEndExclusive = effectiveDay.add(const Duration(days: 7));

    final periodLabel = isArchived
        ? (isEn ? 'Saved weekly report' : 'Arsip rapor mingguan')
        : (isEn
            ? (weekStartsOnMonday
                ? 'This week (Mon–Sun)'
                : 'This week (Sun–Sat)')
            : (weekStartsOnMonday
                ? 'Minggu ini (Sen–Min)'
                : 'Minggu ini (Min–Sab)'));

    final txRangeAsync = ref.watch(
      transactionsInRangeProvider(
        start: rangeStart,
        end: rangeEndExclusive,
      ),
    );

    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final secondaryText = ContrastHelper.ensureReadable(
      background: ds.cardBackground,
      preferred: theme.colorScheme.onSurfaceVariant,
      minRatio: 4.5,
    );
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom + 28;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Weekly Report' : 'Rapor Mingguan',
            subtitle: isEn
                ? '$periodLabel · Mihuu ink stamp'
                : '$periodLabel · cap kucing Mihuu',
            showBack: true,
            trailing: kDebugMode
                ? MihuuIconButton(
                    tooltip: isEn
                        ? 'Reset report reminder'
                        : 'Munculkan ulang pengingat rapor',
                    icon: LucideIcons.rotateCcw,
                    size: 40,
                    iconSize: 18,
                    onPressed: () async {
                      await ref
                          .read(weeklyReportReminderProvider.notifier)
                          .resetSeen();
                      if (!context.mounted) return;
                      showMihuuToast(
                        context,
                        isEn
                            ? 'Reminder reset. Look at the Analytics tab!'
                            : 'Pengingat direset. Lihat Kuki di tab Analitik!',
                      );
                      context.go('/beranda');
                    },
                  )
                : null,
          ),
          Expanded(
            child: txRangeAsync.when(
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
              data: (rangeTxs) {
                final report = WeeklyReportCalculator.compute(
                  allTransactions: rangeTxs,
                  now: effectiveDay,
                  weekStartsOnMonday: isArchived ? null : weekStartsOnMonday,
                );
                final dateRange =
                    '${activeDateFmt.format(report.startDate)} – ${activeDateFmt.format(report.endDate)}';

                if (report.transactionCount == 0) {
                  return ListView(
                    padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
                    children: [
                      _WeeklyEmptyState(
                        dateRange: dateRange,
                        isEn: isEn,
                        secondaryText: secondaryText,
                        mascotCharacter: ds.mascotCharacter,
                        onAddTransaction: () => showTransactionFormSheet(context),
                      ),
                    ],
                  );
                }

                final stampColor = switch (report.stamp) {
                  WeeklyStampKind.frugalQueen => ds.incomeColor,
                  WeeklyStampKind.tinyLeakWarning => ds.expenseColor,
                  WeeklyStampKind.stableWeek => theme.colorScheme.primary,
                };
                final expenseValueColor = report.totalExpense > 0
                    ? ContrastHelper.ensureReadable(
                        background: ds.cardBackground,
                        preferred: ds.expenseColor,
                        minRatio: 4.5,
                      )
                    : theme.colorScheme.onSurface;
                final incomeValueColor = report.totalIncome > 0
                    ? ContrastHelper.ensureReadable(
                        background: ds.cardBackground,
                        preferred: ds.incomeColor,
                        minRatio: 4.5,
                      )
                    : theme.colorScheme.onSurface;

                return ListView(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPadding),
                  children: [
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                      child: Column(
                        children: [
                          Text(
                            dateRange,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: secondaryText,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 18),
                          WeeklyStampBadge(
                            label: report.stamp.label,
                            stampColor: stampColor,
                            surfaceColor: ds.cardBackground,
                            mascotCharacter: ds.mascotCharacter,
                          ),
                          const SizedBox(height: 18),
                          Text(
                            report.stamp.subtitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: secondaryText,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn ? 'Expense this week' : 'Pengeluaran minggu ini',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: secondaryText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              CurrencyFormatter.format(report.totalExpense),
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: expenseValueColor,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Divider(
                            height: 1,
                            color: ds.cardBorder.withValues(alpha: 0.65),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _CompactMetric(
                                  label: isEn ? 'Income' : 'Pemasukan',
                                  value: CurrencyFormatter.format(
                                    report.totalIncome,
                                  ),
                                  valueColor: incomeValueColor,
                                  labelColor: secondaryText,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _CompactMetric(
                                  label: isEn ? 'Daily avg' : 'Rata-rata/hari',
                                  value: CurrencyFormatter.format(
                                    report.dailyAverageExpense,
                                  ),
                                  valueColor: theme.colorScheme.onSurface,
                                  labelColor: secondaryText,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _CompactMetric(
                            label: isEn ? 'Top category' : 'Kategori terbesar',
                            value: report.topCategoryName,
                            valueColor: theme.colorScheme.onSurface,
                            labelColor: secondaryText,
                          ),
                          const SizedBox(height: 16),
                          Divider(
                            height: 1,
                            color: ds.cardBorder.withValues(alpha: 0.65),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isEn
                                ? '${report.transactionCount} transactions · ${report.smallExpenseCount} small treats (≤ Rp50k)'
                                : '${report.transactionCount} transaksi · ${report.smallExpenseCount} jajan kecil (≤ Rp50rb)',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: secondaryText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(20),
                      child: WeeklyExpenseChart(
                        dailyExpenses: report.dailyExpenses,
                        peakDayIndex: report.peakExpenseDayIndex,
                        weekStartsOnMonday: weekStartsOnMonday,
                        isEn: isEn,
                        secondaryTextColor: secondaryText,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Builder(
                      builder: (context) {
                        final tip = pickContextualFinancialTip(
                          now: effectiveDay,
                          categoryHint: report.topCategoryName,
                        );
                        return MihuuSurfaceCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    LucideIcons.lightbulb,
                                    size: 17,
                                    color: ContrastHelper.ensureReadable(
                                      background: ds.cardBackground,
                                      preferred: theme.colorScheme.primary,
                                      minRatio: 4.5,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      isEn
                                          ? '1-Min Tip · ${tip.category}'
                                          : 'Tips 1 Menit · ${tip.category}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelMedium?.copyWith(
                                        color: ContrastHelper.ensureReadable(
                                          background: ds.cardBackground,
                                          preferred: theme.colorScheme.primary,
                                          minRatio: 4.5,
                                        ),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                tip.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 12),
                              WeeklyBudgetRuleBar(
                                isEn: isEn,
                                secondaryTextColor: secondaryText,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                tip.body,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: secondaryText,
                                  height: 1.45,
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

class _WeeklyEmptyState extends StatelessWidget {
  const _WeeklyEmptyState({
    required this.dateRange,
    required this.isEn,
    required this.secondaryText,
    required this.mascotCharacter,
    required this.onAddTransaction,
  });

  final String dateRange;
  final bool isEn;
  final Color secondaryText;
  final MihuuMascotCharacter mascotCharacter;
  final VoidCallback onAddTransaction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedMascot = mascotCharacter == MihuuMascotCharacter.none
        ? MihuuMascotCharacter.pastelCat
        : mascotCharacter;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 8),
      child: Column(
        children: [
          Text(
            dateRange,
            style: theme.textTheme.labelMedium?.copyWith(
              color: secondaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 112,
            height: 88,
            child: Center(
              child: MihuuAnimatedMascot(
                character: resolvedMascot,
                pose: MihuuMascotPose.miniBadge,
                size: 84,
                animate: true,
                interactive: true,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isEn ? 'No entries this week yet' : 'Belum ada catatan minggu ini',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isEn
                ? 'Mihuu is waiting for your first note before stamping your report.'
                : 'Mihuu menunggu catatan pertamamu sebelum memberi cap minggu ini.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: secondaryText,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: MihuuButton(
              label: isEn ? 'Add transaction' : 'Catat transaksi',
              icon: LucideIcons.plus,
              onPressed: onAddTransaction,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactMetric extends StatelessWidget {
  const _CompactMetric({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.labelColor,
  });

  final String label;
  final String value;
  final Color valueColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: labelColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: theme.textTheme.titleSmall?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
