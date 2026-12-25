import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/mihuu_design_system.dart';
import 'mihuu_ui.dart';

/// Shows a minimalist Cupertino-style wheel time picker bottom sheet
/// styled with Mihuu's design tokens (no default Material time picker chrome).
Future<TimeOfDay?> showMihuuTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  String? title,
  bool isEn = false,
}) {
  final ds = MihuuDesignSystem.of(context);
  return showModalBottomSheet<TimeOfDay>(
    context: context,
    useRootNavigator: true,
    backgroundColor: ds.cardBackground,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _MihuuTimePickerSheet(
      initialTime: initialTime,
      title: title ?? (isEn ? 'Select time' : 'Pilih waktu'),
      isEn: isEn,
    ),
  );
}

class _MihuuTimePickerSheet extends StatefulWidget {
  const _MihuuTimePickerSheet({
    required this.initialTime,
    required this.title,
    required this.isEn,
  });

  final TimeOfDay initialTime;
  final String title;
  final bool isEn;

  @override
  State<_MihuuTimePickerSheet> createState() => _MihuuTimePickerSheetState();
}

class _MihuuTimePickerSheetState extends State<_MihuuTimePickerSheet> {
  static const _quickPresetsId = <(String, int, int)>[
    ('Pagi', 8, 0),
    ('Siang', 12, 0),
    ('Sore', 17, 0),
    ('Malam', 20, 0),
  ];
  static const _quickPresetsEn = <(String, int, int)>[
    ('Morning', 8, 0),
    ('Noon', 12, 0),
    ('Afternoon', 17, 0),
    ('Evening', 20, 0),
  ];

  late int _selectedHour;
  late int _selectedMinute;
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;

  @override
  void initState() {
    super.initState();
    _selectedHour = widget.initialTime.hour;
    _selectedMinute = widget.initialTime.minute;
    _hourController = FixedExtentScrollController(initialItem: _selectedHour);
    _minuteController =
        FixedExtentScrollController(initialItem: _selectedMinute);
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  void _jumpToTime(int hour, int minute) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedHour = hour;
      _selectedMinute = minute;
    });
    _hourController.animateToItem(
      hour,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
    _minuteController.animateToItem(
      minute,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final now = TimeOfDay.now();

    final overlayDecoration = BoxDecoration(
      color: theme.colorScheme.primary.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: theme.colorScheme.primary.withValues(alpha: 0.28),
      ),
    );

    final wheelTextStyle = theme.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: theme.colorScheme.onSurface,
    );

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
                Text(
                  '${_twoDigits(_selectedHour)}:${_twoDigits(_selectedMinute)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 8),
                MihuuIconButton(
                  icon: LucideIcons.x,
                  tooltip: widget.isEn ? 'Close' : 'Tutup',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  MihuuChip(
                    label: widget.isEn ? 'Now' : 'Sekarang',
                    selected: _selectedHour == now.hour &&
                        _selectedMinute == now.minute,
                    onTap: () => _jumpToTime(now.hour, now.minute),
                  ),
                  for (final preset in (widget.isEn
                      ? _quickPresetsEn
                      : _quickPresetsId)) ...[
                    const SizedBox(width: 8),
                    MihuuChip(
                      label: preset.$1,
                      selected: _selectedHour == preset.$2 &&
                          _selectedMinute == preset.$3,
                      onTap: () => _jumpToTime(preset.$2, preset.$3),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 188,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.4,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: ds.cardBorder),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: IgnorePointer(
                      child: Container(
                        height: 44,
                        decoration: overlayDecoration,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 84,
                        child: ListWheelScrollView.useDelegate(
                          controller: _hourController,
                          itemExtent: 44,
                          diameterRatio: 1.25,
                          squeeze: 1.15,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (index) {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedHour = index);
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: 24,
                            builder: (_, index) => Center(
                              child: Text(
                                _twoDigits(index),
                                style: wheelTextStyle,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          ':',
                          style: wheelTextStyle?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 84,
                        child: ListWheelScrollView.useDelegate(
                          controller: _minuteController,
                          itemExtent: 44,
                          diameterRatio: 1.25,
                          squeeze: 1.15,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (index) {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedMinute = index);
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: 60,
                            builder: (_, index) => Center(
                              child: Text(
                                _twoDigits(index),
                                style: wheelTextStyle,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: MihuuButton(
                    label: widget.isEn ? 'Cancel' : 'Batal',
                    variant: MihuuButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: MihuuButton(
                    label: widget.isEn ? 'Select time' : 'Pilih waktu',
                    variant: MihuuButtonVariant.primary,
                    onPressed: () => Navigator.of(context).pop(
                      TimeOfDay(hour: _selectedHour, minute: _selectedMinute),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
