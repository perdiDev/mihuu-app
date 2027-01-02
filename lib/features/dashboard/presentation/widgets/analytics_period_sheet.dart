import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/month_year_grid_picker.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/analytics_period.dart';

/// Formats a concise localized display label for an [AnalyticsPeriod].
String formatAnalyticsPeriodLabel({
  required AnalyticsPeriod period,
  required AppStrings strings,
  required String localeCode,
}) {
  final monthYearFmt = DateFormat('MMMM yyyy', localeCode);
  final dayMonthFmt = DateFormat('d MMM', localeCode);
  final fullDayFmt = DateFormat('d MMM yyyy', localeCode);

  return switch (period.preset) {
    AnalyticsPeriodPreset.month => monthYearFmt.format(period.anchorDate),
    AnalyticsPeriodPreset.week => () {
        final start = period.startDate();
        final end = period.endDateInclusive();
        if (start.year == end.year) {
          return '${dayMonthFmt.format(start)} – ${fullDayFmt.format(end)}';
        }
        return '${fullDayFmt.format(start)} – ${fullDayFmt.format(end)}';
      }(),
    AnalyticsPeriodPreset.last7Days => strings.analyticsPeriod7Days,
    AnalyticsPeriodPreset.last30Days => strings.analyticsPeriod30Days,
    AnalyticsPeriodPreset.quarter =>
      'Q${period.quarterNumber} ${period.anchorDate.year}',
    AnalyticsPeriodPreset.year => '${period.anchorDate.year}',
    AnalyticsPeriodPreset.allTime => strings.analyticsPeriodAllTime,
    AnalyticsPeriodPreset.custom => () {
        final start = period.startDate();
        final end = period.endDateInclusive();
        if (start.year == end.year) {
          return '${dayMonthFmt.format(start)} – ${fullDayFmt.format(end)}';
        }
        return '${fullDayFmt.format(start)} – ${fullDayFmt.format(end)}';
      }(),
  };
}

/// Formats the exact date span subtitle for presets whose primary label does
/// not already spell out exact calendar boundaries (e.g. quarter, 7 days,
/// 30 days, year, and all-time). Returns `null` when the primary label is
/// already unambiguous.
String? formatAnalyticsPeriodRangeSubtitle({
  required AnalyticsPeriod period,
  required String localeCode,
  DateTime? now,
  DateTime? allTimeEarliest,
  DateTime? allTimeLatest,
}) {
  final dayMonthFmt = DateFormat('d MMM', localeCode);
  final fullDayFmt = DateFormat('d MMM yyyy', localeCode);

  String formatSpan(DateTime start, DateTime end) {
    if (start.year == end.year) {
      return '${dayMonthFmt.format(start)} – ${fullDayFmt.format(end)}';
    }
    return '${fullDayFmt.format(start)} – ${fullDayFmt.format(end)}';
  }

  return switch (period.preset) {
    AnalyticsPeriodPreset.month ||
    AnalyticsPeriodPreset.week ||
    AnalyticsPeriodPreset.custom =>
      null,
    AnalyticsPeriodPreset.last7Days ||
    AnalyticsPeriodPreset.last30Days ||
    AnalyticsPeriodPreset.quarter ||
    AnalyticsPeriodPreset.year =>
      formatSpan(period.startDate(now), period.endDateInclusive(now)),
    AnalyticsPeriodPreset.allTime => () {
        if (allTimeEarliest == null || allTimeLatest == null) return null;
        return formatSpan(allTimeEarliest, allTimeLatest);
      }(),
  };
}

Future<AnalyticsPeriod?> showAnalyticsPeriodSheet(
  BuildContext context, {
  required AnalyticsPeriod initialPeriod,
  required Set<String> monthsWithData,
}) {
  return showModalBottomSheet<AnalyticsPeriod>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AnalyticsPeriodSheet(
      initialPeriod: initialPeriod,
      monthsWithData: monthsWithData,
    ),
  );
}

class _AnalyticsPeriodSheet extends ConsumerStatefulWidget {
  const _AnalyticsPeriodSheet({
    required this.initialPeriod,
    required this.monthsWithData,
  });

  final AnalyticsPeriod initialPeriod;
  final Set<String> monthsWithData;

  @override
  ConsumerState<_AnalyticsPeriodSheet> createState() =>
      _AnalyticsPeriodSheetState();
}

class _AnalyticsPeriodSheetState extends ConsumerState<_AnalyticsPeriodSheet> {
  Future<void> _pickMonth() async {
    final baseMonth = widget.initialPeriod.isSingleMonth
        ? widget.initialPeriod.anchorDate
        : DateTime(
            widget.initialPeriod.anchorDate.year,
            widget.initialPeriod.anchorDate.month,
          );
    final picked = await showMonthYearGridPicker(
      context,
      initialMonth: baseMonth,
      monthsWithData: widget.monthsWithData,
    );
    if (picked != null && mounted) {
      Navigator.of(context).pop(AnalyticsPeriod.month(picked));
    }
  }

  Future<void> _pickDateRange() async {
    final strings = AppStrings.of(
      ref.read(userProfileProvider.select((p) => p.language)),
    );
    final now = DateTime.now();
    final firstDate = DateTime(2020);
    final lastDate = DateTime(now.year + 1, 12, 31);
    final rawStart = widget.initialPeriod.preset ==
            AnalyticsPeriodPreset.allTime
        ? DateTime(now.year, now.month, 1)
        : widget.initialPeriod.startDate(now);
    final rawEnd = widget.initialPeriod.preset ==
            AnalyticsPeriodPreset.allTime
        ? now
        : widget.initialPeriod.endDateInclusive(now);
    DateTime clampDate(DateTime d) {
      if (d.isBefore(firstDate)) return firstDate;
      if (d.isAfter(lastDate)) return lastDate;
      return d;
    }

    final clampedStart = clampDate(rawStart);
    final clampedEnd = clampDate(rawEnd);
    final initialRange = DateTimeRange(
      start: clampedStart.isAfter(clampedEnd) ? clampedEnd : clampedStart,
      end: clampedEnd.isBefore(clampedStart) ? clampedStart : clampedEnd,
    );
    final picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: initialRange,
      helpText: strings.filterPickDateRange,
      saveText: strings.filterUse,
      cancelText: strings.cancel,
    );
    if (picked != null && mounted) {
      Navigator.of(context).pop(
        AnalyticsPeriod.custom(start: picked.start, end: picked.end),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;
    final now = DateTime.now();
    final current = widget.initialPeriod;
    final rangeSubtitle = formatAnalyticsPeriodRangeSubtitle(
      period: current,
      localeCode: language.localeCode,
      now: now,
    );

    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 14, 20, 24 + bottomPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: ds.cardBorder,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                s.analyticsPeriodTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              MihuuButton(
                label: s.analyticsResetToday,
                variant: MihuuButtonVariant.ghost,
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                onPressed: () => Navigator.of(context).pop(
                  AnalyticsPeriod.month(DateTime(now.year, now.month)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                MihuuChip(
                  label: s.analyticsPeriodMonth,
                  selected: current.preset == AnalyticsPeriodPreset.month,
                  onTap: () => Navigator.of(context).pop(
                    AnalyticsPeriod.month(DateTime(now.year, now.month)),
                  ),
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: s.analyticsPeriodWeek,
                  selected: current.preset == AnalyticsPeriodPreset.week,
                  onTap: () => Navigator.of(context).pop(
                    AnalyticsPeriod.week(now),
                  ),
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: s.analyticsPeriod7Days,
                  selected: current.preset == AnalyticsPeriodPreset.last7Days,
                  onTap: () => Navigator.of(context).pop(
                    AnalyticsPeriod.last7Days(now),
                  ),
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: s.analyticsPeriod30Days,
                  selected: current.preset == AnalyticsPeriodPreset.last30Days,
                  onTap: () => Navigator.of(context).pop(
                    AnalyticsPeriod.last30Days(now),
                  ),
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: s.analyticsPeriodQuarter,
                  selected: current.preset == AnalyticsPeriodPreset.quarter,
                  onTap: () => Navigator.of(context).pop(
                    AnalyticsPeriod.quarter(now),
                  ),
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: s.analyticsPeriodYear,
                  selected: current.preset == AnalyticsPeriodPreset.year,
                  onTap: () => Navigator.of(context).pop(
                    AnalyticsPeriod.year(now.year),
                  ),
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: s.analyticsPeriodAllTime,
                  selected: current.preset == AnalyticsPeriodPreset.allTime,
                  onTap: () => Navigator.of(context).pop(
                    AnalyticsPeriod.allTime(now),
                  ),
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: s.analyticsPeriodCustom,
                  selected: current.preset == AnalyticsPeriodPreset.custom,
                  icon: LucideIcons.calendarRange,
                  onTap: _pickDateRange,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: MihuuButton(
                  label: s.analyticsPickMonth,
                  icon: LucideIcons.calendar,
                  variant: MihuuButtonVariant.secondary,
                  onPressed: _pickMonth,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MihuuButton(
                  label: s.analyticsPickRange,
                  icon: LucideIcons.calendarRange,
                  onPressed: _pickDateRange,
                ),
              ),
            ],
          ),
          if (rangeSubtitle != null) ...[
            const SizedBox(height: 12),
            Text(
              rangeSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
