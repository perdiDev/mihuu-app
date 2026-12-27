import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/mihuu_empty_state.dart';

/// Unified empty state shown on Analytics when the active period has zero records.
class AnalyticsEmptyState extends StatelessWidget {
  const AnalyticsEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    required this.recordLabel,
    required this.onRecord,
    this.resetPeriodLabel,
    this.onResetPeriod,
  });

  final String title;
  final String subtitle;
  final String recordLabel;
  final VoidCallback onRecord;
  final String? resetPeriodLabel;
  final VoidCallback? onResetPeriod;

  @override
  Widget build(BuildContext context) {
    return MihuuEmptyState(
      icon: LucideIcons.chartNoAxesCombined,
      title: title,
      subtitle: subtitle,
      actionLabel: recordLabel,
      actionIcon: LucideIcons.plus,
      onAction: onRecord,
      secondaryLabel: resetPeriodLabel,
      onSecondary: onResetPeriod,
    );
  }
}
