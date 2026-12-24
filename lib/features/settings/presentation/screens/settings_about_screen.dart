import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/about_mihuu_easter_egg_card.dart';
import '../widgets/settings_group_card.dart';

class SettingsAboutScreen extends ConsumerWidget {
  const SettingsAboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nickname = ref.watch(
      userProfileProvider.select((s) => s.nickname),
    );

    return MihuuThemedScaffold(
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Bantuan & Tentang',
            subtitle: 'Pintasan cepat, cerita sambutan & info aplikasi',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                const SettingsSectionLabel('Panduan'),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.hand,
                      title: 'Contekan Gestur',
                      subtitle:
                          'Tahan +, swipe kartu, goyang HP & elus kucing Mihuu',
                      onTap: () => context.push('/pengaturan/gestur'),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.sparkles,
                      title: 'Cerita Sambutan Mihuu',
                      subtitle: 'Putar ulang intro & atur ulang tanggal gajian',
                      onTap: () => context.push('/welcome-story'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const SettingsSectionLabel('Tentang Aplikasi'),
                AboutMihuuEasterEggCard(nickname: nickname),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
