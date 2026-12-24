import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/services/feedback_config.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/settings_group_card.dart';

class FeedbackCustomizerScreen extends ConsumerWidget {
  const FeedbackCustomizerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(feedbackConfigProvider);
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final notifier = ref.read(feedbackConfigProvider.notifier);
    final soundService = ref.read(soundEffectsServiceProvider);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Sound & Haptics' : 'Suara & Haptic',
            subtitle: isEn
                ? 'Customize vibration & sound for each component'
                : 'Atur getaran & suara tiap komponen',
            showBack: true,
            trailing: MihuuIconButton(
              icon: LucideIcons.rotateCcw,
              tooltip: isEn ? 'Reset to default' : 'Reset ke default',
              onPressed: () async {
                await notifier.resetDefaults();
                if (context.mounted) {
                  showMihuuToast(
                    context,
                    isEn
                        ? 'Settings reset to default.'
                        : 'Pengaturan dikembalikan ke default.',
                  );
                }
              },
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                SettingsSectionLabel(isEn ? 'Master' : 'Utama'),
                SettingsGroupCard(
                  children: [
                    SettingsToggleTile(
                      icon: LucideIcons.vibrate,
                      title: isEn
                          ? 'Haptic Feedback (Vibration)'
                          : 'Haptic Feedback (Getaran)',
                      subtitle: config.masterHapticEnabled
                          ? (isEn
                              ? 'Enabled across all components'
                              : 'Aktif di seluruh komponen')
                          : (isEn
                              ? 'All vibrations turned off'
                              : 'Semua getaran dimatikan'),
                      valueLabel: config.masterHapticEnabled
                          ? (isEn ? 'On' : 'Aktif')
                          : (isEn ? 'Off' : 'Mati'),
                      selected: config.masterHapticEnabled,
                      onToggle: () async {
                        final next = !config.masterHapticEnabled;
                        await notifier.setMasterHapticEnabled(next);
                        if (next) {
                          await soundService.playHaptic(HapticStrength.medium);
                        }
                      },
                    ),
                    SettingsToggleTile(
                      icon: config.masterSoundEnabled
                          ? LucideIcons.volume2
                          : LucideIcons.volumeX,
                      title: isEn ? 'Unique Sound Effects' : 'Efek Suara Unik',
                      subtitle: config.masterSoundEnabled
                          ? (isEn
                              ? 'Each component plays a distinct sound'
                              : 'Tiap komponen memakai suara berbeda')
                          : (isEn
                              ? 'All sounds muted'
                              : 'Semua suara dimatikan (Mute)'),
                      valueLabel: config.masterSoundEnabled
                          ? (isEn ? 'On' : 'Aktif')
                          : 'Mute',
                      selected: config.masterSoundEnabled,
                      onToggle: () async {
                        final next = !config.masterSoundEnabled;
                        await notifier.setMasterSoundEnabled(next);
                        if (next) {
                          await soundService.playSound(FeedbackSound.chime);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SettingsSectionLabel(
                  isEn ? 'Per Component' : 'Atur per Komponen',
                ),
                for (final component in FeedbackComponent.values)
                  _ComponentFeedbackCard(
                    component: component,
                    setting: config.settingFor(component),
                    isEn: isEn,
                    onSelectHaptic: (haptic) async {
                      await notifier.setComponentHaptic(component, haptic);
                      await soundService.playHaptic(haptic);
                    },
                    onSelectSound: (sound) async {
                      await notifier.setComponentSound(component, sound);
                      await soundService.playSound(sound);
                    },
                    onPreview: () => soundService.preview(
                      haptic: config.settingFor(component).haptic,
                      sound: config.settingFor(component).sound,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComponentFeedbackCard extends StatelessWidget {
  const _ComponentFeedbackCard({
    required this.component,
    required this.setting,
    required this.isEn,
    required this.onSelectHaptic,
    required this.onSelectSound,
    required this.onPreview,
  });

  final FeedbackComponent component;
  final ComponentFeedbackSetting setting;
  final bool isEn;
  final ValueChanged<HapticStrength> onSelectHaptic;
  final ValueChanged<FeedbackSound> onSelectSound;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tokens = MihuuDesignSystem.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      component.localizedLabel(isEn: isEn),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isEn
                          ? 'Haptic ${setting.haptic.localizedLabel(isEn: true)} • Sound ${setting.sound.localizedLabel(isEn: true)}'
                          : 'Getaran ${setting.haptic.label} • Suara ${setting.sound.label}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              MihuuIconButton(
                icon: LucideIcons.play,
                tooltip: isEn ? 'Preview' : 'Coba',
                onPressed: onPreview,
                size: 36,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isEn ? 'Haptic' : 'Getaran',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final haptic in HapticStrength.values)
                MihuuChip(
                  label: haptic.localizedLabel(isEn: isEn),
                  selected: setting.haptic == haptic,
                  onTap: () => onSelectHaptic(haptic),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isEn ? 'Sound' : 'Suara',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final sound in FeedbackSound.values)
                MihuuChip(
                  label: sound.localizedLabel(isEn: isEn),
                  selected: setting.sound == sound,
                  onTap: () => onSelectSound(sound),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
