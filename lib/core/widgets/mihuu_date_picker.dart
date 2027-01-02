import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/mihuu_design_system.dart';
import 'mihuu_ui.dart';

/// Shows a minimalist custom Mihuu calendar bottom sheet for picking a date.
Future<DateTime?> showMihuuDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  String? title,
  bool isEn = false,
}) {
  final ds = MihuuDesignSystem.of(context);
  return showModalBottomSheet<DateTime>(
    context: context,
    useRootNavigator: true,
    backgroundColor: ds.cardBackground,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _MihuuDatePickerSheet(
      initialDate: initialDate,
      firstDate: DateTime(firstDate.year, firstDate.month, firstDate.day),
      lastDate: DateTime(lastDate.year, lastDate.month, lastDate.day),
      title: title ?? (isEn ? 'Select date' : 'Pilih tanggal'),
      isEn: isEn,
    ),
  );
}

class _MihuuDatePickerSheet extends StatefulWidget {
  const _MihuuDatePickerSheet({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.title,
    required this.isEn,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final String title;
  final bool isEn;

  @override
  State<_MihuuDatePickerSheet> createState() => _MihuuDatePickerSheetState();
}

class _MihuuDatePickerSheetState extends State<_MihuuDatePickerSheet> {
  static final _monthYearFormatId = DateFormat('MMMM yyyy', 'id_ID');
  static final _monthYearFormatEn = DateFormat('MMMM yyyy', 'en_US');
  static const _weekdaysId = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _weekdaysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    _displayedMonth = DateTime(widget.initialDate.year, widget.initialDate.month);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isInRange(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return !normalized.isBefore(widget.firstDate) &&
        !normalized.isAfter(widget.lastDate);
  }

  bool get _canGoPrev {
    final prevMonthEnd = DateTime(_displayedMonth.year, _displayedMonth.month, 0);
    return !prevMonthEnd.isBefore(widget.firstDate);
  }

  bool get _canGoNext {
    final nextMonthStart =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 1);
    return !nextMonthStart.isAfter(widget.lastDate);
  }

  void _changeMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final firstOfMonth = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    // Monday = 1 -> leading blanks = 0; Sunday = 7 -> leading blanks = 6.
    final leadingBlanks = firstOfMonth.weekday - 1;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (_isInRange(today))
                  MihuuChip(
                    label: widget.isEn ? 'Today' : 'Hari ini',
                    selected: _isSameDay(widget.initialDate, today),
                    onTap: () => Navigator.of(context).pop(
                      DateTime(
                        today.year,
                        today.month,
                        today.day,
                        widget.initialDate.hour,
                        widget.initialDate.minute,
                      ),
                    ),
                  ),
                const SizedBox(width: 4),
                MihuuIconButton(
                  icon: LucideIcons.x,
                  tooltip: widget.isEn ? 'Close' : 'Tutup',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MihuuIconButton(
                  icon: LucideIcons.chevronLeft,
                  tooltip: widget.isEn ? 'Previous month' : 'Bulan sebelumnya',
                  onPressed: _canGoPrev ? () => _changeMonth(-1) : null,
                ),
                Text(
                  (widget.isEn ? _monthYearFormatEn : _monthYearFormatId)
                      .format(_displayedMonth),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                MihuuIconButton(
                  icon: LucideIcons.chevronRight,
                  tooltip: widget.isEn ? 'Next month' : 'Bulan berikutnya',
                  onPressed: _canGoNext ? () => _changeMonth(1) : null,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: (widget.isEn ? _weekdaysEn : _weekdaysId)
                  .map(
                    (day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 1.05,
              ),
              itemCount: totalCells,
              itemBuilder: (_, index) {
                final dayNumber = index - leadingBlanks + 1;
                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  return const SizedBox.shrink();
                }
                final date = DateTime(
                  _displayedMonth.year,
                  _displayedMonth.month,
                  dayNumber,
                );
                final enabled = _isInRange(date);
                final isSelected = _isSameDay(date, widget.initialDate);
                final isToday = _isSameDay(date, today);

                final bgColor = isSelected
                    ? theme.colorScheme.primary
                    : isToday
                        ? theme.colorScheme.primary.withValues(alpha: 0.12)
                        : Colors.transparent;
                final fgColor = isSelected
                    ? theme.colorScheme.onPrimary
                    : !enabled
                        ? theme.colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.35)
                        : isToday
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface;
                final borderColor = isToday && !isSelected
                    ? theme.colorScheme.primary.withValues(alpha: 0.45)
                    : isSelected
                        ? Colors.transparent
                        : ds.cardBorder.withValues(alpha: 0.25);

                return MihuuPressable(
                  onTap: enabled
                      ? () => Navigator.of(context).pop(
                            DateTime(
                              date.year,
                              date.month,
                              date.day,
                              widget.initialDate.hour,
                              widget.initialDate.minute,
                            ),
                          )
                      : null,
                  pressedScale: 0.9,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Center(
                      child: Text(
                        '$dayNumber',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: fgColor,
                          fontWeight: isSelected || isToday
                              ? FontWeight.w800
                              : FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
