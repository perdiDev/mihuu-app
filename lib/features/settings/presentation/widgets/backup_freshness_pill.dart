import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';

/// Concise backup status pill shown at the top of SettingsScreen.
class BackupFreshnessPill extends StatelessWidget {
  const BackupFreshnessPill({
    super.key,
    required this.lastBackupAt,
    required this.onTap,
  });

  final DateTime? lastBackupAt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final now = DateTime.now().toUtc();

    final int? daysAgo =
        lastBackupAt == null ? null : now.difference(lastBackupAt!).inDays;
    final bool isStale = daysAgo == null || daysAgo > 30;
    final accent = isStale ? const Color(0xFFD9822B) : ds.incomeColor;
    final icon = isStale ? LucideIcons.cloudAlert : LucideIcons.shieldCheck;
    final label = daysAgo == null
        ? 'Belum pernah backup • Ketuk untuk amankan data'
        : (daysAgo == 0
            ? 'Data aman • Backup hari ini'
            : (isStale
                ? 'Sudah $daysAgo hari belum backup • Yuk ekspor'
                : 'Data aman • Backup $daysAgo hari lalu'));

    return MihuuPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accent.withValues(alpha: 0.28),
            width: ds.borderWidth,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 17, color: accent),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
