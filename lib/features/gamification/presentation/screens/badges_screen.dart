import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../providers/gamification_providers.dart';

class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final summaryAsync = ref.watch(streakBadgeSummaryProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Streak & Badges' : 'Streak & Lencana',
            subtitle: isEn
                ? 'Small rewards to keep you motivated'
                : 'Apresiasi kecil biar makin semangat mencatat',
            showBack: true,
          ),
          Expanded(
            child: summaryAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn
                      ? 'Could not load badges.'
                      : 'Lencana belum bisa dimuat.',
                ),
              ),
              data: (summary) => ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
                children: [
                  MihuuSurfaceCard(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD9822B).withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            LucideIcons.flame,
                            size: 26,
                            color: Color(0xFFD9822B),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEn
                                    ? '${summary.currentStreak} days in a row'
                                    : '${summary.currentStreak} hari berturut-turut',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isEn
                                    ? 'Best streak: ${summary.longestStreak} days • ${summary.unlockedCount}/${summary.badges.length} badges unlocked'
                                    : 'Rekor terbaik: ${summary.longestStreak} hari • ${summary.unlockedCount}/${summary.badges.length} lencana terbuka',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  MihuuPressable(
                    onTap: () => context.push('/kupon'),
                    child: MihuuSurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              LucideIcons.gift,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEn
                                      ? 'Special Reward Vouchers'
                                      : 'Kupon Hadiah Spesial',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  isEn
                                      ? 'Check & claim your unlocked vouchers!'
                                      : 'Cek & klaim kupon yang sudah terbuka!',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            LucideIcons.chevronRight,
                            size: 18,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.05,
                    ),
                    itemCount: summary.badges.length,
                    itemBuilder: (context, index) {
                      final badge = summary.badges[index];
                      final accent = badge.unlocked
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant;
                      return MihuuSurfaceCard(
                        padding: const EdgeInsets.all(14),
                        child: Opacity(
                          opacity: badge.unlocked ? 1.0 : 0.55,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _badgeIcon(badge.iconKey),
                                      size: 19,
                                      color: accent,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (badge.unlocked)
                                    Icon(
                                      LucideIcons.circleCheck,
                                      size: 16,
                                      color: ds.incomeColor,
                                    )
                                  else
                                    Icon(
                                      LucideIcons.lock,
                                      size: 14,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                ],
                              ),
                              const Spacer(),
                              Text(
                                _badgeTitle(badge.id, badge.title, isEn: isEn),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _badgeDescription(
                                  badge.id,
                                  badge.description,
                                  isEn: isEn,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _badgeTitle(String id, String fallback, {required bool isEn}) {
    if (!isEn) return fallback;
    return switch (id) {
      'first_step' => 'First Step',
      'streak_7' => '7-Day Streak',
      'streak_30' => '30-Day Consistent',
      'receipt_hunter' => 'Receipt Hunter',
      'saving_queen' => 'Saving Queen',
      'goal_chaser' => 'Goal Chaser',
      _ => fallback,
    };
  }

  String _badgeDescription(String id, String fallback, {required bool isEn}) {
    if (!isEn) return fallback;
    return switch (id) {
      'first_step' => 'Log your first transaction in Mihuu.',
      'streak_7' => 'Keep logging for 7 days in a row.',
      'streak_30' => 'Amazing! 30 straight days without missing a log.',
      'receipt_hunter' => 'Attach a receipt photo to 5 transactions.',
      'saving_queen' =>
        'Keep this month\'s expenses under income (min. 5 logs).',
      'goal_chaser' => 'Start saving in a goal jar or complete 1 goal.',
      _ => fallback,
    };
  }

  IconData _badgeIcon(String key) {
    return switch (key) {
      'sparkles' => LucideIcons.sparkles,
      'flame' => LucideIcons.flame,
      'trophy' => LucideIcons.trophy,
      'receipt' => LucideIcons.receipt,
      'award' => LucideIcons.award,
      'piggy_bank' => LucideIcons.coins,
      _ => LucideIcons.star,
    };
  }
}
