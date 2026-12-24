import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../domain/entities/special_date_entity.dart';
import '../providers/special_dates_providers.dart';

class SpecialDateBanner extends ConsumerWidget {
  const SpecialDateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(todaySpecialDatesProvider);
    if (matches.isEmpty) return const SizedBox.shrink();

    final item = matches.first;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = switch (item.kind) {
      SpecialDateKind.birthday => const Color(0xFFD96B98),
      SpecialDateKind.anniversary => const Color(0xFFD94F70),
      SpecialDateKind.graduation => const Color(0xFF4A78B8),
      SpecialDateKind.other => theme.colorScheme.primary,
    };
    final icon = switch (item.kind) {
      SpecialDateKind.birthday => LucideIcons.cake,
      SpecialDateKind.anniversary => LucideIcons.heart,
      SpecialDateKind.graduation => LucideIcons.graduationCap,
      SpecialDateKind.other => LucideIcons.sparkles,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: MihuuSurfaceCard(
        padding: const EdgeInsets.all(14),
        borderColor: accent.withValues(alpha: 0.45),
        backgroundColor: accent.withValues(alpha: isDark ? 0.2 : 0.11),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.message,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(LucideIcons.partyPopper, size: 18, color: accent),
          ],
        ),
      ),
    );
  }
}
