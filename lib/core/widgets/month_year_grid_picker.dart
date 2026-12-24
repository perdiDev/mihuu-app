import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/mihuu_design_system.dart';
import 'mihuu_ui.dart';

/// Opens a 12-month grid picker sheet with year navigation and dots indicating
/// months that contain recorded transactions.
Future<DateTime?> showMonthYearGridPicker(
  BuildContext context, {
  required DateTime initialMonth,
  required Set<String> monthsWithData,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _MonthYearGridSheet(
      initialMonth: initialMonth,
      monthsWithData: monthsWithData,
    ),
  );
}

class _MonthYearGridSheet extends StatefulWidget {
  const _MonthYearGridSheet({
    required this.initialMonth,
    required this.monthsWithData,
  });

  final DateTime initialMonth;
  final Set<String> monthsWithData;

  @override
  State<_MonthYearGridSheet> createState() => _MonthYearGridSheetState();
}

class _MonthYearGridSheetState extends State<_MonthYearGridSheet> {
  late int _year;

  static const _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  @override
  void initState() {
    super.initState();
    _year = widget.initialMonth.year;
  }

  String _key(int year, int month) =>
      '$year-${month.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final now = DateTime.now();

    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 4,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Row(
            children: [
              MihuuIconButton(
                icon: LucideIcons.chevronLeft,
                tooltip: 'Tahun sebelumnya',
                size: 38,
                iconSize: 18,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(() => _year--);
                },
              ),
              Expanded(
                child: Text(
                  '$_year',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              MihuuIconButton(
                icon: LucideIcons.chevronRight,
                tooltip: 'Tahun berikutnya',
                size: 38,
                iconSize: 18,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(() => _year++);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.45,
            ),
            itemCount: 12,
            itemBuilder: (context, index) {
              final month = index + 1;
              final isSelected = _year == widget.initialMonth.year &&
                  month == widget.initialMonth.month;
              final isCurrent = _year == now.year && month == now.month;
              final hasData = widget.monthsWithData.contains(_key(_year, month));

              return MihuuPressable(
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pop(DateTime(_year, month));
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : (isCurrent
                              ? theme.colorScheme.primary
                                  .withValues(alpha: 0.5)
                              : ds.cardBorder.withValues(alpha: 0.5)),
                      width: ds.borderWidth,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _shortMonths[index],
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? ds.onPrimarySafe
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hasData
                              ? (isSelected
                                  ? ds.onPrimarySafe
                                  : theme.colorScheme.primary)
                              : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Ada catatan transaksi',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              MihuuPressable(
                onTap: () => Navigator.of(context).pop(
                  DateTime(now.year, now.month),
                ),
                child: Text(
                  'Bulan ini',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
