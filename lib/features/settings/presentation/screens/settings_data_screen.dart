import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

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

    return MihuuThemedScaffold(
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Kategori & Data Transaksi',
            subtitle: 'Kelola kategori, impor mutasi & tong sampah',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                const SettingsSectionLabel('Kategori'),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.tags,
                      title: 'Kelola Kategori',
                      subtitle:
                          'Tambah, ubah ikon, warna, dan deskripsi kategori',
                      onTap: () => context.push('/kategori'),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.merge,
                      title: 'Gabung Kategori Aman',
                      subtitle:
                          'Satukan kategori mirip tanpa kehilangan riwayat transaksi',
                      onTap: () => showCategoryMergeSheet(context),
                    ),
                    SettingsToggleTile(
                      icon: LucideIcons.arrowUpDown,
                      title: 'Urutan Kategori Adaptif',
                      subtitle: profile.adaptiveCategorySort
                          ? 'Paling sering dipakai 30 hari terakhir di depan'
                          : 'Urutan manual tetap',
                      valueLabel:
                          profile.adaptiveCategorySort ? 'Otomatis' : 'Manual',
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
                      title: 'Tampilan Kategori',
                      subtitle: profile.categoryAsDrawer
                          ? 'List drawer saat catat transaksi'
                          : 'Scroll horizontal saat catat transaksi',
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
                const SettingsSectionLabel('Pemeliharaan Data'),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.fileInput,
                      title: 'Impor Mutasi CSV / PDF (Offline)',
                      subtitle:
                          'Pindai ekspor bank & e-wallet jadi draf transaksi',
                      onTap: () => context.push('/impor-mutasi'),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.trash2,
                      title: 'Tong Sampah 30 Hari',
                      subtitle: 'Pulihkan transaksi yang baru saja terhapus',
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
