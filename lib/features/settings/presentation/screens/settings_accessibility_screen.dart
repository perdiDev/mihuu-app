import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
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
    final strings = AppStrings.of(profile.language);
    final theme = Theme.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: strings.settingsAccessibilityTitle,
            subtitle: strings.accessibilitySubtitle,
            showBack: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                SettingsSectionLabel(strings.sectionAmountReadability),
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
                                  strings.amountScaleTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  strings.amountScaleSubtitle,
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
                            label: strings.scaleNormal,
                            selected: profile.amountFontScale < 1.1,
                            onTap: () => ref
                                .read(userProfileProvider.notifier)
                                .setAmountFontScale(1.0),
                          ),
                          MihuuChip(
                            label: strings.scaleLarge,
                            selected: profile.amountFontScale >= 1.1 &&
                                profile.amountFontScale < 1.25,
                            onTap: () => ref
                                .read(userProfileProvider.notifier)
                                .setAmountFontScale(1.15),
                          ),
                          MihuuChip(
                            label: strings.scaleExtra,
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
                                  strings.amountStyleTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  strings.amountStyleSubtitle,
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
                SettingsSectionLabel(strings.sectionBatteryContrast),
                SettingsGroupCard(
                  children: [
                    SettingsToggleTile(
                      icon: LucideIcons.batteryCharging,
                      title: strings.reduceMotionTitle,
                      subtitle:
                          strings.reduceMotionSubtitle(profile.reduceMotion),
                      valueLabel: profile.reduceMotion
                          ? strings.active
                          : strings.scaleNormal,
                      selected: profile.reduceMotion,
                      onToggle: () => ref
                          .read(userProfileProvider.notifier)
                          .setReduceMotion(reduceMotion: !profile.reduceMotion),
                    ),
                    SettingsToggleTile(
                      icon: LucideIcons.sun,
                      title: strings.outdoorContrastTitle,
                      subtitle: strings
                          .outdoorContrastSubtitle(profile.outdoorContrastMode),
                      valueLabel: profile.outdoorContrastMode
                          ? strings.active
                          : strings.inactive,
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
