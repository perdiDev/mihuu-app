import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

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
    final activePreset = themeState.activePreset;
    final customization = themeState.customizationFor(activePreset);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Tampilan & Tata Letak',
            subtitle: 'Tema, ikon aplikasi, beranda & navigasi bawah',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                const SettingsSectionLabel('Tema Aktif'),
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
                      title: 'Studio Tema',
                      subtitle: customization.isEmpty
                          ? '${activePreset.displayName} • Font ${themeState.fontFamily.displayName}'
                          : '${activePreset.displayName} (Kustom) • Font ${themeState.fontFamily.displayName}',
                      onTap: () => context.push('/pengaturan/tema'),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.cat,
                      title: 'Ikon Aplikasi (Dynamic Icon)',
                      subtitle: 'Pilih wajah kucing Mihuu di layar utama HP',
                      onTap: () => context.push('/pengaturan/ikon'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const SettingsSectionLabel('Tata Letak & Kepadatan'),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.layoutDashboard,
                      title: 'Tata Letak Beranda Modular',
                      subtitle:
                          'Urutkan, sembunyikan kartu & pilih pintasan sematan',
                      onTap: () => context.push('/pengaturan/beranda'),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.panelBottom,
                      title: 'Kustomisasi Navbar Bawah',
                      subtitle:
                          '${profile.bottomNavItemIds.length} tab aktif • Pilih 3–6 menu & atur urutan',
                      onTap: () => context.push('/pengaturan/navbar'),
                    ),
                    SettingsToggleTile(
                      icon: profile.compactDensity
                          ? LucideIcons.alignJustify
                          : LucideIcons.layoutList,
                      title: 'Kepadatan Daftar Transaksi',
                      subtitle: profile.compactDensity
                          ? 'Compact — baris ringkas padat informasi'
                          : 'Cozy — kartu lega yang nyaman dibaca',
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
