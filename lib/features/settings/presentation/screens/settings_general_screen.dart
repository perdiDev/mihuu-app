import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/demo_mode_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/language_sheet.dart';
import '../widgets/nickname_sheet.dart';
import '../widgets/reality_check_sheet.dart';
import '../widgets/settings_group_card.dart';

class SettingsGeneralScreen extends ConsumerWidget {
  const SettingsGeneralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final demoMode = ref.watch(demoModeProvider);
    final strings = AppStrings.of(profile.language);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: strings.generalTitle,
            subtitle: strings.generalSubtitle,
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                SettingsSectionLabel(strings.sectionProfileHabits),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.user,
                      title: strings.nicknameTitle,
                      subtitle: strings.nicknameSubtitle(profile.nickname),
                      onTap: () =>
                          showNicknameSheet(context, ref, profile.nickname),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.languages,
                      title: strings.languageTitle,
                      subtitle: profile.language.displayName,
                      onTap: () =>
                          showLanguageSheet(context, ref, profile.language),
                    ),
                    SettingsToggleTile(
                      icon: LucideIcons.calendarDays,
                      title: strings.weekStartTitle,
                      subtitle: strings
                          .weekStartSubtitle(profile.weekStartsOnMonday),
                      valueLabel:
                          strings.weekStartValue(profile.weekStartsOnMonday),
                      selected: profile.weekStartsOnMonday,
                      onToggle: () => ref
                          .read(userProfileProvider.notifier)
                          .setWeekStartsOnMonday(!profile.weekStartsOnMonday),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.coffee,
                      title: strings.realityCheckTitle,
                      subtitle: profile.realityCheckEnabled
                          ? 'Reality Check: 1 ${profile.realityCheckLabel} = ${CurrencyFormatter.format(profile.realityCheckUnitPrice)}'
                          : (profile.language.isEnglish
                              ? 'Off — tap to configure'
                              : 'Nonaktif — ketuk untuk mengatur'),
                      onTap: () =>
                          showRealityCheckSheet(context, ref, profile),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SettingsSectionLabel(strings.sectionAppMode),
                SettingsGroupCard(
                  children: [
                    SettingsToggleTile(
                      icon: LucideIcons.feather,
                      title: strings.zenModeTitle,
                      subtitle: strings.zenModeSubtitle(profile.zenModeEnabled),
                      valueLabel: profile.zenModeEnabled
                          ? strings.active
                          : strings.inactive,
                      selected: profile.zenModeEnabled,
                      onToggle: () => ref
                          .read(userProfileProvider.notifier)
                          .setZenModeEnabled(!profile.zenModeEnabled),
                    ),
                    SettingsToggleTile(
                      icon: LucideIcons.flaskConical,
                      title: strings.demoModeTitle,
                      subtitle: strings.demoModeSubtitle(demoMode),
                      valueLabel: demoMode ? strings.active : strings.inactive,
                      selected: demoMode,
                      onToggle: () {
                        final next = !demoMode;
                        ref.read(demoModeProvider.notifier).setEnabled(next);
                        showMihuuToast(context, strings.demoModeToast(next));
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SettingsSectionLabel(strings.sectionFeedback),
                SettingsGroupCard(
                  children: [
                    SettingsToggleTile(
                      icon: profile.soundEffectsEnabled
                          ? LucideIcons.volume2
                          : LucideIcons.volumeX,
                      title: strings.soundTitle,
                      subtitle:
                          strings.soundSubtitle(profile.soundEffectsEnabled),
                      valueLabel: profile.soundEffectsEnabled
                          ? strings.active
                          : strings.muted,
                      selected: profile.soundEffectsEnabled,
                      onToggle: () async {
                        final next = !profile.soundEffectsEnabled;
                        await ref
                            .read(userProfileProvider.notifier)
                            .setSoundEffectsEnabled(next);
                        if (next) {
                          await ref
                              .read(soundEffectsServiceProvider)
                              .playCoinCling(enabled: true);
                        }
                      },
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.slidersHorizontal,
                      title: strings.feedbackCustomizeTitle,
                      subtitle: strings.feedbackCustomizeSubtitle,
                      onTap: () => context.push('/pengaturan/feedback'),
                    ),
                    SettingsToggleTile(
                      icon: LucideIcons.smartphone,
                      title: strings.shakeToHideTitle,
                      subtitle: strings
                          .shakeToHideSubtitle(profile.shakeToHideEnabled),
                      valueLabel: profile.shakeToHideEnabled
                          ? strings.active
                          : strings.inactive,
                      selected: profile.shakeToHideEnabled,
                      onToggle: () => ref
                          .read(userProfileProvider.notifier)
                          .setShakeToHideEnabled(!profile.shakeToHideEnabled),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
