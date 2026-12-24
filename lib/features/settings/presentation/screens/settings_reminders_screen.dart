import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/settings_group_card.dart';

class SettingsRemindersScreen extends ConsumerWidget {
  const SettingsRemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Pengingat & Notifikasi',
            subtitle: 'Atur jadwal harian & kesehatan izin perangkat',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                const SettingsSectionLabel('Jadwal Pengingat'),
                SettingsReminderCard(profile: profile),
                const SizedBox(height: 18),
                const SettingsSectionLabel('Izin Perangkat'),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.shieldCheck,
                      title: 'Cek Izin & Notifikasi',
                      subtitle:
                          'Pastikan pengingat, kamera, biometrik & baterai tidak memblokir Mihuu',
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
