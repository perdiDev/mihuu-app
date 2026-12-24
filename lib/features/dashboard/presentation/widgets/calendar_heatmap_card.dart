import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../domain/entities/calendar_heatmap_data.dart';

class CalendarHeatmapCard extends ConsumerStatefulWidget {
  const CalendarHeatmapCard({
    super.key,
    required this.year,
    required this.month,
    required this.transactions,
    this.weekStartsOnMonday = true,
  });

  final int year;
  final int month;
  final List<TransactionEntity> transactions;
  final bool weekStartsOnMonday;

  @override
  ConsumerState<CalendarHeatmapCard> createState() =>
      _CalendarHeatmapCardState();
}

class _CalendarHeatmapCardState extends ConsumerState<CalendarHeatmapCard> {
  int? _selectedDay;

  @override
  void didUpdateWidget(covariant CalendarHeatmapCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.year != widget.year || oldWidget.month != widget.month) {
      _selectedDay = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final language = ref.watch(
      userProfileProvider.select((p) => p.language),
    );
    final s = AppStrings.of(language);
    final data = buildCalendarHeatmap(
      year: widget.year,
      month: widget.month,
      transactions: widget.transactions,
      weekStartsOnMonday: widget.weekStartsOnMonday,
    );
    final weekdays =
        widget.weekStartsOnMonday ? s.calWeekdaysMon : s.calWeekdaysSun;

    final noSpendBg =
        isDark ? const Color(0xFF1F4736) : const Color(0xFFD8F3E5);
    final noSpendFg =
        isDark ? const Color(0xFFA7F3D0) : const Color(0xFF1B5E3C);
    final normalBg =
        isDark ? const Color(0xFF4A3D1B) : const Color(0xFFFEF3C7);
    final normalFg =
        isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E);
    final highBg =
        isDark ? const Color(0xFF522534) : const Color(0xFFFDE2E8);
    final highFg =
        isDark ? const Color(0xFFFBCFE8) : const Color(0xFF9F1239);

    final selectedInfo = _selectedDay == null
        ? null
        : data.days.where((d) => d.day == _selectedDay).firstOrNull;

    final totalCells = data.firstWeekdayOffset + data.days.length;

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.calendarHeart,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.calHeatmapTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: noSpendBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  s.calHeatmapGreenDays(data.noSpendDayCount),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: noSpendFg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final wd in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      wd,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 1.08,
            ),
            itemBuilder: (context, index) {
              if (index < data.firstWeekdayOffset) {
                return const SizedBox.shrink();
              }
              final item = data.days[index - data.firstWeekdayOffset];
              final isSelected = _selectedDay == item.day;

              final (bg, fg) = switch (item.level) {
                DaySpendLevel.future => (
                    theme.colorScheme.onSurface.withValues(alpha: 0.04),
                    theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                  ),
                DaySpendLevel.noSpend => (noSpendBg, noSpendFg),
                DaySpendLevel.normal => (normalBg, normalFg),
                DaySpendLevel.high => (highBg, highFg),
              };

              return GestureDetector(
                onTap: () => setState(() => _selectedDay = item.day),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : Colors.transparent,
                      width: isSelected ? 1.8 : 0,
                    ),
                  ),
                  child: Text(
                    '${item.day}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _LegendDot(
                color: noSpendBg,
                border: noSpendFg,
                label: s.calLegendNoSpend,
              ),
              _LegendDot(
                color: normalBg,
                border: normalFg,
                label: s.calLegendNormal,
              ),
              _LegendDot(
                color: highBg,
                border: highFg,
                label: s.calLegendHigh,
              ),
            ],
          ),
          if (selectedInfo != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: ds.cardBackground.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: ds.cardBorder.withValues(alpha: 0.65),
                ),
              ),
              child: Text(
                selectedInfo.level == DaySpendLevel.future
                    ? s.calDayFuture(selectedInfo.day)
                    : selectedInfo.expense == 0
                        ? s.calDayNoSpend(selectedInfo.day)
                        : s.calDayExpense(
                            selectedInfo.day,
                            CurrencyFormatter.format(selectedInfo.expense),
                          ),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.border,
    required this.label,
  });

  final Color color;
  final Color border;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: border.withValues(alpha: 0.5)),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
