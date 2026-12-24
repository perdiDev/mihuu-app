import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../transactions/presentation/widgets/category_merge_sheet.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/settings_group_card.dart';

class SettingsDataScreen extends ConsumerWidget {
  const SettingsDataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final strings = AppStrings.of(profile.language);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: strings.settingsDataTitle,
            subtitle: strings.dataSubtitle,
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                SettingsSectionLabel(strings.sectionCategories),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.tags,
                      title: strings.manageCategoriesTitle,
                      subtitle: strings.manageCategoriesSubtitle,
                      onTap: () => context.push('/kategori'),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.merge,
                      title: strings.mergeCategoriesTitle,
                      subtitle: strings.mergeCategoriesSubtitle,
                      onTap: () => showCategoryMergeSheet(context),
                    ),
                    SettingsToggleTile(
                      icon: LucideIcons.arrowUpDown,
                      title: strings.adaptiveSortTitle,
                      subtitle: strings
                          .adaptiveSortSubtitle(profile.adaptiveCategorySort),
                      valueLabel: profile.adaptiveCategorySort
                          ? strings.adaptiveSortAuto
                          : strings.adaptiveSortManual,
                      selected: profile.adaptiveCategorySort,
                      onToggle: () => ref
                          .read(userProfileProvider.notifier)
                          .setAdaptiveCategorySort(
                            !profile.adaptiveCategorySort,
                          ),
                    ),
                    SettingsToggleTile(
                      icon: profile.categoryAsDrawer
                          ? LucideIcons.list
                          : LucideIcons.galleryHorizontal,
                      title: strings.categoryViewTitle,
                      subtitle:
                          strings.categoryViewSubtitle(profile.categoryAsDrawer),
                      valueLabel:
                          profile.categoryAsDrawer ? 'Drawer' : 'Horizontal',
                      selected: profile.categoryAsDrawer,
                      onToggle: () => ref
                          .read(userProfileProvider.notifier)
                          .setCategoryAsDrawer(!profile.categoryAsDrawer),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SettingsSectionLabel(strings.sectionDataMaintenance),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.fileInput,
                      title: strings.importStatementTitle,
                      subtitle: strings.importStatementSubtitle,
                      onTap: () => context.push('/impor-mutasi'),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.trash2,
                      title: strings.trashTitle,
                      subtitle: strings.trashSubtitle,
                      onTap: () => context.push('/sampah'),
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
