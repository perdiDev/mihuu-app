import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/settings/presentation/providers/user_profile_provider.dart';
import '../theme/mihuu_design_system.dart';
import 'mihuu_ui.dart';

/// A subtle, one-time inline coach mark tip that disappears permanently
/// once the user taps "Mengerti" or the close icon.
class GentleCoachMark extends ConsumerWidget {
  const GentleCoachMark({
    super.key,
    required this.markKey,
    required this.message,
    this.icon = LucideIcons.sparkles,
    this.margin = const EdgeInsets.fromLTRB(20, 0, 20, 12),
  });

  final String markKey;
  final String message;
  final IconData icon;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dismissed = ref.watch(
      userProfileProvider.select(
        (s) => s.dismissedCoachMarks.contains(markKey),
      ),
    );
    if (dismissed) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return Padding(
      padding: margin,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.25),
            width: ds.borderWidth,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 17, color: theme.colorScheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(width: 6),
            MihuuPressable(
              onTap: () => ref
                  .read(userProfileProvider.notifier)
                  .dismissCoachMark(markKey),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  'Mengerti',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
