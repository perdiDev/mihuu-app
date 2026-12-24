import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../domain/entities/changelog_entry.dart';
import '../providers/user_profile_provider.dart';

const _kSeenVersionKey = 'mihuu_last_seen_changelog_version';

class WhatsNewVisibilityNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final seen = prefs.getString(_kSeenVersionKey);
    return MihuuChangelog.shouldShow(lastSeenVersion: seen);
  }

  Future<void> dismiss() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kSeenVersionKey, MihuuChangelog.currentVersion);
    state = false;
  }
}

final whatsNewVisibleProvider =
    NotifierProvider<WhatsNewVisibilityNotifier, bool>(
  WhatsNewVisibilityNotifier.new,
);

/// Soft pastel card shown once per app version highlighting new updates.
class WhatsNewCard extends ConsumerWidget {
  const WhatsNewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = ref.watch(whatsNewVisibleProvider);
    if (!visible) return const SizedBox.shrink();

    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final entry = MihuuChangelog.latest;
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: MihuuSurfaceCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    LucideIcons.sparkles,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    entry.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                MihuuIconButton(
                  icon: LucideIcons.x,
                  tooltip: isEn ? 'Close' : 'Tutup',
                  size: 30,
                  iconSize: 15,
                  bordered: false,
                  backgroundColor: Colors.transparent,
                  onPressed: () =>
                      ref.read(whatsNewVisibleProvider.notifier).dismiss(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final line in entry.highlights)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6, right: 8),
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        line,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: ds.incomeSurface.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                entry.personalNote,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: MihuuButton(
                label: isEn ? 'Got It, Thanks!' : 'Siap, Terima Kasih',
                variant: MihuuButtonVariant.soft,
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                onPressed: () =>
                    ref.read(whatsNewVisibleProvider.notifier).dismiss(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
