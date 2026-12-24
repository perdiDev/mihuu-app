import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../security/presentation/providers/app_lock_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/settings_group_card.dart';

class SettingsSystemScreen extends ConsumerWidget {
  const SettingsSystemScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lockState = ref.watch(appLockProvider);
    final language = ref.watch(
      userProfileProvider.select((s) => s.language),
    );
    final strings = AppStrings.of(language);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: strings.settingsSystemTitle,
            subtitle: strings.systemSubtitle,
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                SettingsSectionLabel(strings.sectionSecurity),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: lockState.isEnabled
                          ? LucideIcons.shieldCheck
                          : LucideIcons.lock,
                      title: strings.privacyLockTitle,
                      subtitle: strings.privacyLockSubtitle(lockState.isEnabled),
                      onTap: () => context.push('/pengaturan/privasi'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SettingsSectionLabel(strings.sectionBackupStorage),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.database,
                      title: strings.localBackupTitle,
                      subtitle: strings.localBackupSubtitle,
                      onTap: () => context.push('/pengaturan/backup'),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.hardDrive,
                      title: strings.storageManagerTitle,
                      subtitle: strings.storageManagerSubtitle,
                      onTap: () => context.push('/penyimpanan'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SettingsSectionLabel(strings.sectionDiagnostics),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.bug,
                      title: strings.errorLogTitle,
                      subtitle: strings.errorLogSubtitle,
                      onTap: () => context.push('/pengaturan/log-error'),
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
