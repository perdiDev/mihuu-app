import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/about_mihuu_easter_egg_card.dart';
import '../widgets/settings_group_card.dart';

class SettingsAboutScreen extends ConsumerWidget {
  const SettingsAboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final nickname = profile.nickname;
    final strings = AppStrings.of(profile.language);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: strings.settingsAboutTitle,
            subtitle: strings.aboutSubtitle,
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                SettingsSectionLabel(strings.sectionGuide),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.hand,
                      title: strings.gestureCheatSheetTitle,
                      subtitle: strings.gestureCheatSheetSubtitle,
                      onTap: () => context.push('/pengaturan/gestur'),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.sparkles,
                      title: strings.welcomeStoryTitle,
                      subtitle: strings.welcomeStorySubtitle,
                      onTap: () => context.push('/welcome-story'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SettingsSectionLabel(strings.sectionAboutApp),
                AboutMihuuEasterEggCard(nickname: nickname),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
