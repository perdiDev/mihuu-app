import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/settings_group_card.dart';

class SettingsAccessibilityScreen extends ConsumerWidget {
  const SettingsAccessibilityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final theme = Theme.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          const MihuuHeader(
            title: 'Aksesibilitas & Kenyamanan',
            subtitle: 'Ukuran nominal, kontras luar ruangan & hemat daya',
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                const SettingsSectionLabel('Keterbacaan Nominal'),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const SettingsIconBadge(icon: LucideIcons.type),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Skala Ukuran Huruf Nominal',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Buat angka saldo makin jelas dibaca di Beranda',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          MihuuChip(
                            label: 'Normal',
                            selected: profile.amountFontScale < 1.1,
                            onTap: () => ref
                                .read(userProfileProvider.notifier)
                                .setAmountFontScale(1.0),
                          ),
                          MihuuChip(
                            label: 'Besar',
                            selected: profile.amountFontScale >= 1.1 &&
                                profile.amountFontScale < 1.25,
                            onTap: () => ref
                                .read(userProfileProvider.notifier)
                                .setAmountFontScale(1.15),
                          ),
                          MihuuChip(
                            label: 'Ekstra',
                            selected: profile.amountFontScale >= 1.25,
                            onTap: () => ref
                                .read(userProfileProvider.notifier)
                                .setAmountFontScale(1.3),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const SettingsIconBadge(icon: LucideIcons.hash),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Gaya Penulisan Nominal',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Pilih tampilan angka di daftar transaksi padat',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final style in AmountDisplayStyle.values)
                            MihuuChip(
                              label: '${style.label} (${style.example})',
                              selected: profile.amountDisplayStyle == style,
                              onTap: () => ref
                                  .read(userProfileProvider.notifier)
                                  .setAmountDisplayStyle(style),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const SettingsSectionLabel('Baterai & Kontras'),
                SettingsGroupCard(
                  children: [
                    SettingsToggleTile(
                      icon: LucideIcons.batteryCharging,
                      title: 'Kurangi Animasi (Hemat Baterai)',
                      subtitle: profile.reduceMotion
                          ? 'Aktif — transisi lebih ringan & hemat daya'
                          : 'Normal — animasi penuh',
                      valueLabel: profile.reduceMotion ? 'Aktif' : 'Normal',
                      selected: profile.reduceMotion,
                      onToggle: () => ref
                          .read(userProfileProvider.notifier)
                          .setReduceMotion(reduceMotion: !profile.reduceMotion),
                    ),
                    SettingsToggleTile(
                      icon: LucideIcons.sun,
                      title: 'Mode Kontras Luar Ruangan',
                      subtitle: profile.outdoorContrastMode
                          ? 'Aktif — pola arsiran pada grafik & progress bar'
                          : 'Normal — tampilan lembut standar',
                      valueLabel:
                          profile.outdoorContrastMode ? 'Aktif' : 'Mati',
                      selected: profile.outdoorContrastMode,
                      onToggle: () => ref
                          .read(userProfileProvider.notifier)
                          .setOutdoorContrastMode(!profile.outdoorContrastMode),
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
