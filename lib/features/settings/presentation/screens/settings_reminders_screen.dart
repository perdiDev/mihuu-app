import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/settings_group_card.dart';

class SettingsRemindersScreen extends ConsumerWidget {
  const SettingsRemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final strings = AppStrings.of(profile.language);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: strings.settingsRemindersTitle,
            subtitle: strings.remindersSubtitle,
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                SettingsSectionLabel(strings.sectionReminderSchedule),
                SettingsReminderCard(profile: profile),
                const SizedBox(height: 18),
                SettingsSectionLabel(strings.sectionDevicePermissions),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.shieldCheck,
                      title: strings.permissionCheckTitle,
                      subtitle: strings.permissionCheckSubtitle,
                      onTap: () => context.push('/pengaturan/cek-izin'),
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
