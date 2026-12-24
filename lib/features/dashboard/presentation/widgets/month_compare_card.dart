import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/month_year_grid_picker.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/usecases/compute_month_comparison.dart';

/// Side-by-side comparison of two freely selected months showing category deltas.
class MonthCompareCard extends ConsumerStatefulWidget {
  const MonthCompareCard({
    super.key,
    required this.initialBaseMonth,
    this.hideAmount = false,
  });

  final DateTime initialBaseMonth;
  final bool hideAmount;

  @override
  ConsumerState<MonthCompareCard> createState() => _MonthCompareCardState();
}

class _MonthCompareCardState extends ConsumerState<MonthCompareCard> {
  static final _shortMonthFmt = DateFormat('MMM yyyy', 'id_ID');

  late DateTime _baseMonth;
  late DateTime _compareMonth;

  @override
  void initState() {
    super.initState();
    _compareMonth =
        DateTime(widget.initialBaseMonth.year, widget.initialBaseMonth.month);
    _baseMonth = DateTime(_compareMonth.year, _compareMonth.month - 1);
  }

  Future<void> _pickMonth({required bool isBase}) async {
    final current = isBase ? _baseMonth : _compareMonth;
    final picked = await showMonthYearGridPicker(
      context,
      initialMonth: current,
      monthsWithData: const <String>{},
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isBase) {
        _baseMonth = picked;
      } else {
        _compareMonth = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final baseAsync = ref.watch(
      monthlyTransactionsProvider(
        year: _baseMonth.year,
        month: _baseMonth.month,
      ),
    );
    final compareAsync = ref.watch(
      monthlyTransactionsProvider(
        year: _compareMonth.year,
        month: _compareMonth.month,
      ),
    );

    final result = (baseAsync.hasValue && compareAsync.hasValue)
        ? ComputeMonthComparison.compare(
            baseTransactions: baseAsync.value ?? const [],
            compareTransactions: compareAsync.value ?? const [],
          )
        : null;

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.gitCompareArrows,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Bandingkan Dua Bulan',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MonthPillButton(
                  label: _shortMonthFmt.format(_baseMonth),
                  caption: 'Bulan Acuan',
                  onTap: () => _pickMonth(isBase: true),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  LucideIcons.arrowRight,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Expanded(
                child: _MonthPillButton(
                  label: _shortMonthFmt.format(_compareMonth),
                  caption: 'Pembanding',
                  onTap: () => _pickMonth(isBase: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (result == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: MihuuLoader()),
            )
          else ...[
            _TotalDeltaBanner(
              diff: result.expenseDiff,
              baseTotal: result.baseExpense,
              compareTotal: result.compareExpense,
              hideAmount: widget.hideAmount,
            ),
            if (result.categoryDeltas.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final delta in result.categoryDeltas.take(5))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          delta.categoryName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.hideAmount
                            ? 'Rp ••••'
                            : '${delta.diff > 0 ? '+' : delta.diff < 0 ? '-' : ''}${CurrencyFormatter.format(delta.diff.abs())}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: delta.diff > 0
                              ? ds.expenseColor
                              : delta.diff < 0
                                  ? ds.incomeColor
                                  : theme.colorScheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (delta.percentChange != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          '(${delta.percentChange! > 0 ? '+' : ''}${delta.percentChange}%)',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ] else
              Text(
                'Belum ada pengeluaran untuk dibandingkan di kedua bulan ini.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _MonthPillButton extends StatelessWidget {
  const _MonthPillButton({
    required this.label,
    required this.caption,
    required this.onTap,
  });

  final String label;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    return MihuuPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.65),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              caption,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 1),
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  LucideIcons.chevronDown,
                  size: 13,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalDeltaBanner extends StatelessWidget {
  const _TotalDeltaBanner({
    required this.diff,
    required this.baseTotal,
    required this.compareTotal,
    required this.hideAmount,
  });

  final int diff;
  final int baseTotal;
  final int compareTotal;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isMore = diff > 0;
    final accent =
        diff == 0 ? theme.colorScheme.onSurfaceVariant : (isMore ? ds.expenseColor : ds.incomeColor);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            diff == 0
                ? LucideIcons.minus
                : (isMore ? LucideIcons.trendingUp : LucideIcons.trendingDown),
            size: 16,
            color: accent,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              hideAmount
                  ? 'Selisih pengeluaran disembunyikan'
                  : (diff == 0
                      ? 'Pengeluaran kedua bulan sama persis'
                      : '${isMore ? 'Naik' : 'Turun'} ${CurrencyFormatter.format(diff.abs())}'),
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
