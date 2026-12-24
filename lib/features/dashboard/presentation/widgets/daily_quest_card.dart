import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/services/feedback_config.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/daily_micro_quest.dart';

class DailyQuestCard extends ConsumerWidget {
  const DailyQuestCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final quest = DailyMicroQuest.forDate(now);
    final profile = ref.watch(userProfileProvider);
    final s = AppStrings.of(profile.language);
    final done = profile.isQuestCompletedToday(now);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: MihuuPressable(
        onTap: done
            ? null
            : () async {
                HapticFeedback.lightImpact();
                await ref
                    .read(userProfileProvider.notifier)
                    .markQuestCompletedToday(now);
                final soundEnabled =
                    ref.read(feedbackConfigProvider).masterSoundEnabled;
                await ref
                    .read(soundEffectsServiceProvider)
                    .playGoalCelebration(enabled: soundEnabled);
                if (context.mounted) {
                  showMihuuToast(
                    context,
                    s.dailyQuestToast,
                  );
                }
              },
        child: MihuuSurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: (done
                          ? const Color(0xFF3E9C6A)
                          : theme.colorScheme.primary)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  done ? LucideIcons.circleCheck : LucideIcons.sparkles,
                  size: 18,
                  color: done
                      ? const Color(0xFF3E9C6A)
                      : theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      done ? s.dailyQuestDone : s.dailyQuestPending,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: done
                            ? const Color(0xFF3E9C6A)
                            : theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.dailyQuestItem(quest.id).title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    Text(
                      s.dailyQuestItem(quest.id).subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                done ? LucideIcons.check : LucideIcons.circle,
                size: 20,
                color: done
                    ? const Color(0xFF3E9C6A)
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
