import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/settings_group_card.dart';
import '../widgets/theme_preview_card.dart';

class SettingsAppearanceScreen extends ConsumerWidget {
  const SettingsAppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(appThemeProvider);
    final profile = ref.watch(userProfileProvider);
    final strings = AppStrings.of(profile.language);
    final activePreset = themeState.activePreset;
    final customization = themeState.customizationFor(activePreset);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: strings.settingsAppearanceTitle,
            subtitle: strings.appearanceSubtitle,
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                SettingsSectionLabel(strings.sectionActiveTheme),
                ThemePreviewCard(
                  preset: activePreset,
                  customization: customization,
                  isActive: true,
                  isSelected: true,
                  isLarge: true,
                  onTap: () => context.push('/pengaturan/tema'),
                ),
                const SizedBox(height: 12),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.palette,
                      title: strings.themeStudioTitle,
                      subtitle: strings.themeStudioSubtitle(
                        activePreset.displayName,
                        !customization.isEmpty,
                        themeState.fontFamily.displayName,
                      ),
                      onTap: () => context.push('/pengaturan/tema'),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.sparkles,
                      title: strings.appIconTitle,
                      subtitle: strings.appIconSubtitle,
                      onTap: () => context.push('/pengaturan/ikon'),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.layoutGrid,
                      title: 'Widget Layar Utama',
                      subtitle: 'Atur karakter, transparansi, font & aksi cepat',
                      onTap: () => context.push('/pengaturan/widget'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SettingsSectionLabel(strings.sectionLayoutDensity),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.layoutDashboard,
                      title: strings.modularHomeTitle,
                      subtitle: strings.modularHomeSubtitle,
                      onTap: () => context.push('/pengaturan/beranda'),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.panelBottom,
                      title: strings.navbarCustomizeTitle,
                      subtitle: strings.navbarCustomizeSubtitle(
                        profile.bottomNavItemIds.length,
                      ),
                      onTap: () => context.push('/pengaturan/navbar'),
                    ),
                    SettingsToggleTile(
                      icon: profile.compactDensity
                          ? LucideIcons.alignJustify
                          : LucideIcons.layoutList,
                      title: strings.listDensityTitle,
                      subtitle:
                          strings.listDensitySubtitle(profile.compactDensity),
                      valueLabel: profile.compactDensity ? 'Compact' : 'Cozy',
                      selected: profile.compactDensity,
                      onToggle: () => ref
                          .read(userProfileProvider.notifier)
                          .setCompactDensity(!profile.compactDensity),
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
