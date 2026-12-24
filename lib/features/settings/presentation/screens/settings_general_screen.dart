import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/demo_mode_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/nickname_sheet.dart';
import '../widgets/reality_check_sheet.dart';
import '../widgets/settings_group_card.dart';

class SettingsGeneralScreen extends ConsumerWidget {
  const SettingsGeneralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final demoMode = ref.watch(demoModeProvider);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Profil & Umum',
            subtitle: 'Sapaan, kebiasaan, suara & mode latihan',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                const SettingsSectionLabel('Profil & Kebiasaan'),
                SettingsGroupCard(
                  children: [
                    SettingsRowTile(
                      icon: LucideIcons.user,
                      title: 'Nama Panggilan',
                      subtitle: profile.nickname.isEmpty
                          ? 'Atur sapaan hangat di Beranda'
                          : 'Dipanggil "${profile.nickname}"',
                      onTap: () =>
                          showNicknameSheet(context, ref, profile.nickname),
                    ),
                    SettingsToggleTile(
                      icon: LucideIcons.calendarDays,
                      title: 'Hari Awal Minggu',
                      subtitle: profile.weekStartsOnMonday
                          ? 'Kalender & rapor mulai Senin'
                          : 'Kalender & rapor mulai Minggu',
                      valueLabel:
                          profile.weekStartsOnMonday ? 'Senin' : 'Minggu',
                      selected: profile.weekStartsOnMonday,
                      onToggle: () => ref
                          .read(userProfileProvider.notifier)
                          .setWeekStartsOnMonday(!profile.weekStartsOnMonday),
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.coffee,
                      title: 'Konverter Nilai Barang',
                      subtitle: profile.realityCheckEnabled
                          ? 'Reality Check: 1 ${profile.realityCheckLabel} = ${CurrencyFormatter.format(profile.realityCheckUnitPrice)}'
                          : 'Nonaktif — ketuk untuk mengatur',
                      onTap: () =>
                          showRealityCheckSheet(context, ref, profile),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const SettingsSectionLabel('Mode Aplikasi'),
                SettingsGroupCard(
                  children: [
                    SettingsToggleTile(
                      icon: LucideIcons.feather,
                      title: 'Mode Tenang (Zen Mode)',
                      subtitle: profile.zenModeEnabled
                          ? 'Hanya tampilkan saldo & tombol catat di Beranda'
                          : 'Tampilkan semua modul & statistik',
                      valueLabel: profile.zenModeEnabled ? 'Aktif' : 'Mati',
                      selected: profile.zenModeEnabled,
                      onToggle: () => ref
                          .read(userProfileProvider.notifier)
                          .setZenModeEnabled(!profile.zenModeEnabled),
                    ),
                    SettingsToggleTile(
                      icon: LucideIcons.flaskConical,
                      title: 'Mode Pamer / Latihan',
                      subtitle: demoMode
                          ? 'Aktif • Menampilkan data contoh aman di Beranda'
                          : 'Coba fitur atau pamer app tanpa saldo asli',
                      valueLabel: demoMode ? 'Aktif' : 'Mati',
                      selected: demoMode,
                      onToggle: () {
                        final next = !demoMode;
                        ref.read(demoModeProvider.notifier).setEnabled(next);
                        showMihuuToast(
                          context,
                          next
                              ? 'Mode Pamer aktif! Saldo aslimu aman tersembunyi.'
                              : 'Kembali ke data catatan aslimu.',
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const SettingsSectionLabel('Interaksi & Umpan Balik'),
                SettingsGroupCard(
                  children: [
                    SettingsToggleTile(
                      icon: profile.soundEffectsEnabled
                          ? LucideIcons.volume2
                          : LucideIcons.volumeX,
                      title: 'Efek Suara Imut & Haptic',
                      subtitle: profile.soundEffectsEnabled
                          ? 'Cling koin, meong celengan & getaran halus aktif'
                          : 'Senyap (Mute)',
                      valueLabel:
                          profile.soundEffectsEnabled ? 'Aktif' : 'Mute',
                      selected: profile.soundEffectsEnabled,
                      onToggle: () async {
                        final next = !profile.soundEffectsEnabled;
                        await ref
                            .read(userProfileProvider.notifier)
                            .setSoundEffectsEnabled(next);
                        if (next) {
                          await ref
                              .read(soundEffectsServiceProvider)
                              .playCoinCling(enabled: true);
                        }
                      },
                    ),
                    SettingsRowTile(
                      icon: LucideIcons.slidersHorizontal,
                      title: 'Kustomisasi Suara & Haptic',
                      subtitle: 'Atur getaran & suara berbeda untuk tiap komponen',
                      onTap: () => context.push('/pengaturan/feedback'),
                    ),
                    SettingsToggleTile(
                      icon: LucideIcons.smartphone,
                      title: 'Goyang HP untuk Sensor Saldo',
                      subtitle: profile.shakeToHideEnabled
                          ? 'Goyang HP sedikit untuk menyembunyikan semua nominal'
                          : 'Nonaktif',
                      valueLabel: profile.shakeToHideEnabled ? 'Aktif' : 'Mati',
                      selected: profile.shakeToHideEnabled,
                      onToggle: () => ref
                          .read(userProfileProvider.notifier)
                          .setShakeToHideEnabled(!profile.shakeToHideEnabled),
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
