import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../security/presentation/providers/app_lock_provider.dart';
import '../widgets/settings_group_card.dart';

class SettingsSystemScreen extends ConsumerWidget {
  const SettingsSystemScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lockState = ref.watch(appLockProvider);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Keamanan, Backup & Sistem',
            subtitle: 'Privasi, cadangan offline, penyimpanan & diagnostik',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                const SettingsSectionLabel('Keamanan'),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: lockState.isEnabled
                          ? LucideIcons.shieldCheck
                          : LucideIcons.lock,
                      title: 'Kunci Privasi (PIN / Sidik Jari)',
                      subtitle: lockState.isEnabled
                          ? 'Aktif melindungi catatanmu'
                          : 'Belum aktif — ketuk untuk mengatur',
                      onTap: () => context.push('/pengaturan/privasi'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const SettingsSectionLabel('Cadangan & Penyimpanan'),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.database,
                      title: 'Backup & Restore Lokal',
                      subtitle:
                          'Auto-backup JSON berkala, rotasi 3 versi & ekspor CSV',
                      onTap: () => context.push('/pengaturan/backup'),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.hardDrive,
                      title: 'Manajer Penyimpanan Lokal',
                      subtitle:
                          'Cek ukuran database & bersihkan foto struk lama',
                      onTap: () => context.push('/penyimpanan'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const SettingsSectionLabel('Diagnostik'),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.bug,
                      title: 'Log Error & Diagnostik',
                      subtitle: 'Bagikan catatan teknis saat ada kendala',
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
