import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/mihuu_design_system.dart';
import '../../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../../core/widgets/mihuu_ui.dart';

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
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 140),
        child: MihuuSurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  LucideIcons.chartColumn,
                  size: 30,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              MihuuButton(
                label: recordLabel,
                icon: LucideIcons.plus,
                onPressed: onRecord,
              ),
              if (resetPeriodLabel != null && onResetPeriod != null) ...[
                const SizedBox(height: 10),
                MihuuPressable(
                  onTap: onResetPeriod,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      resetPeriodLabel!,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: ds.incomeColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
