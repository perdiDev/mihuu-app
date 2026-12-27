import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/router/bottom_nav_config.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../security/presentation/providers/app_lock_provider.dart';
import '../providers/demo_mode_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/backup_freshness_pill.dart';
import '../widgets/settings_group_card.dart';
import '../widgets/settings_search_catalog.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(appThemeProvider);
    final profile = ref.watch(userProfileProvider);
    final strings = AppStrings.of(profile.language);
    final lockState = ref.watch(appLockProvider);
    final demoMode = ref.watch(demoModeProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    final q = _query.trim().toLowerCase();
    final isEn = profile.language.isEnglish;
    final searchResults = q.isEmpty
        ? const <SettingsSearchEntry>[]
        : kSettingsSearchIndex.where((item) {
            return item.title.toLowerCase().contains(q) ||
                item.category.toLowerCase().contains(q) ||
                (item.titleEn?.toLowerCase().contains(q) ?? false) ||
                (item.categoryEn?.toLowerCase().contains(q) ?? false) ||
                item.keywords.any((k) => k.contains(q));
          }).toList(growable: false);

    final generalStatus = [
      if (profile.nickname.isNotEmpty) profile.nickname,
      profile.language.shortLabel,
      if (profile.zenModeEnabled) 'Zen',
      if (demoMode) 'Demo',
    ].join(' • ');

    final reminderTime =
        '${profile.reminderHour.toString().padLeft(2, '0')}:${profile.reminderMinute.toString().padLeft(2, '0')}';
    final isSettingsInNav =
        BottomNavConfig.normalizeIds(profile.bottomNavItemIds)
            .contains(BottomNavTabId.pengaturan.name);

    return MihuuThemedScaffold(
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 0, 16, isSettingsInNav ? 110 : 32),
        children: [
          MihuuHeader(
            title: strings.settingsTitle,
            subtitle: strings.settingsSubtitle,
            showBack: !isSettingsInNav,
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/beranda');
              }
            },
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 12),
          ),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: ds.cardBackground,
              borderRadius: BorderRadius.circular(ds.buttonRadius),
              border: Border.all(
                color: ds.cardBorder.withValues(alpha: 0.75),
                width: ds.borderWidth,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.search,
                  size: 17,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _query = v),
                    style: theme.textTheme.bodyMedium,
                    decoration: InputDecoration(
                      hintText: strings.settingsSearchHint,
                      hintStyle: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.7),
                      ),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                if (_query.isNotEmpty)
                  MihuuPressable(
                    onTap: () {
                      _searchCtrl.clear();
                      setState(() => _query = '');
                    },
                    child: Icon(
                      LucideIcons.x,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (q.isNotEmpty) ...[
            if (searchResults.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: Column(
                  children: [
                    Icon(
                      LucideIcons.searchX,
                      size: 34,
                      color: theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      strings.settingsSearchEmpty(_query),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              SettingsSectionLabel(
                strings.settingsSearchResults(searchResults.length),
              ),
              SettingsGroupCard(
                children: [
                  for (final entry in searchResults)
                    SettingsRowTile(
                      icon: entry.icon,
                      title: entry.displayTitle(isEn),
                      subtitle: entry.displayCategory(isEn),
                      onTap: () => context.push(entry.route),
                    ),
                ],
              ),
            ],
          ] else ...[
            BackupFreshnessPill(
              lastBackupAt: profile.lastAutoBackupAt,
              onTap: () => context.push('/pengaturan/backup'),
            ),
            const SizedBox(height: 14),
            MihuuPressable(
              onTap: () => context.push('/fitur'),
              pressedScale: 0.985,
              child: MihuuSurfaceCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Row(
                  children: [
                    const SettingsIconBadge(
                      icon: LucideIcons.layoutGrid,
                      size: 42,
                      iconSize: 20,
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.settingsHubTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            strings.settingsHubSubtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      LucideIcons.chevronRight,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SettingsSectionLabel(strings.settingsSectionPreferences),
            SettingsGroupCard(
              children: [
                SettingsRowTile(
                  icon: LucideIcons.userCog,
                  title: strings.generalTitle,
                  subtitle: strings.settingsGeneralSubtitle(generalStatus),
                  onTap: () => context.push('/pengaturan/umum'),
                ),
                SettingsRowTile(
                  icon: LucideIcons.palette,
                  title: strings.settingsAppearanceTitle,
                  subtitle: strings.settingsAppearanceSubtitle(
                    themeState.activePreset.displayName,
                    profile.bottomNavItemIds.length,
                  ),
                  onTap: () => context.push('/pengaturan/tampilan'),
                ),
                SettingsRowTile(
                  icon: LucideIcons.sunMedium,
                  title: strings.settingsAccessibilityTitle,
                  subtitle: strings.settingsAccessibilitySubtitle,
                  onTap: () => context.push('/pengaturan/kenyamanan'),
                ),
                SettingsRowTile(
                  icon: profile.reminderEnabled
                      ? LucideIcons.bellRing
                      : LucideIcons.bell,
                  title: strings.settingsRemindersTitle,
                  subtitle: strings.settingsRemindersSubtitle(
                    profile.reminderEnabled,
                    reminderTime,
                  ),
                  onTap: () => context.push('/pengaturan/pengingat'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SettingsSectionLabel(strings.settingsSectionDataSecurity),
            SettingsGroupCard(
              children: [
                SettingsRowTile(
                  icon: LucideIcons.tags,
                  title: strings.settingsDataTitle,
                  subtitle: strings.settingsDataSubtitle,
                  onTap: () => context.push('/pengaturan/kategori-data'),
                ),
                SettingsRowTile(
                  icon: lockState.isEnabled
                      ? LucideIcons.shieldCheck
                      : LucideIcons.lock,
                  title: strings.settingsSystemTitle,
                  subtitle: strings.settingsSystemSubtitle(lockState.isEnabled),
                  onTap: () => context.push('/pengaturan/sistem'),
                ),
                SettingsRowTile(
                  icon: LucideIcons.info,
                  title: strings.settingsAboutTitle,
                  subtitle: strings.settingsAboutSubtitle,
                  onTap: () => context.push('/pengaturan/tentang'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
