import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/mihuu_design_system.dart';
import '../../../../../core/widgets/mihuu_ui.dart';

enum AnalyticsTab {
  overview,
  trends,
  habits,
}

/// Minimalist 3-way segmented pill switcher for the Analytics screen.
class AnalyticsSegmentedTabs extends StatelessWidget {
  const AnalyticsSegmentedTabs({
    super.key,
    required this.activeTab,
    required this.overviewLabel,
    required this.trendsLabel,
    required this.habitsLabel,
    required this.onChanged,
  });

  final AnalyticsTab activeTab;
  final String overviewLabel;
  final String trendsLabel;
  final String habitsLabel;
  final ValueChanged<AnalyticsTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final items = <(AnalyticsTab, String)>[
      (AnalyticsTab.overview, overviewLabel),
      (AnalyticsTab.trends, trendsLabel),
      (AnalyticsTab.habits, habitsLabel),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.72),
            width: ds.borderWidth,
          ),
        ),
        child: Row(
          children: [
            for (final (tab, label) in items)
              Expanded(
                child: _SegmentPill(
                  label: label,
                  selected: tab == activeTab,
                  onTap: () {
                    if (tab == activeTab) return;
                    HapticFeedback.selectionClick();
                    onChanged(tab);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SegmentPill extends StatelessWidget {
  const _SegmentPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MihuuPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
