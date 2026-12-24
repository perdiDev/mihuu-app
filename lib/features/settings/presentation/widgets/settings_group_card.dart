import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';

class SettingsSectionLabel extends StatelessWidget {
  const SettingsSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}

/// Groups multiple settings rows inside one themed surface card with hairline
/// dividers to reduce visual clutter and card borders.
class SettingsGroupCard extends StatelessWidget {
  const SettingsGroupCard({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      items.add(children[i]);
      if (i < children.length - 1) {
        items.add(
          Padding(
            padding: const EdgeInsets.only(left: 65, right: 16),
            child: Container(
              height: 1,
              color: ds.cardBorder.withValues(alpha: 0.55),
            ),
          ),
        );
      }
    }

    return MihuuSurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: items,
      ),
    );
  }
}

class SettingsIconBadge extends StatelessWidget {
  const SettingsIconBadge({
    super.key,
    required this.icon,
    this.color,
    this.size = 38,
    this.iconSize = 18,
  });

  final IconData icon;
  final Color? color;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);
    final resolvedColor = color ?? colorScheme.primary;
    final radius = (ds.buttonRadius * 0.78).clamp(9.0, 14.0);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: resolvedColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(icon, color: resolvedColor, size: iconSize),
    );
  }
}

class SettingsRowTile extends StatelessWidget {
  const SettingsRowTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.trailing,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.99,
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            SettingsIconBadge(icon: icon, color: iconColor),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                Icon(
                  LucideIcons.chevronRight,
                  size: 17,
                  color: colorScheme.onSurfaceVariant,
                ),
          ],
        ),
      ),
    );
  }
}

class SettingsToggleTile extends StatelessWidget {
  const SettingsToggleTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.valueLabel,
    required this.selected,
    required this.onToggle,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String valueLabel;
  final bool selected;
  final VoidCallback onToggle;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          SettingsIconBadge(icon: icon, color: iconColor),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          MihuuChip(
            label: valueLabel,
            selected: selected,
            onTap: onToggle,
          ),
        ],
      ),
    );
  }
}

class SettingsReminderCard extends ConsumerWidget {
  const SettingsReminderCard({super.key, required this.profile});

  final UserProfileState profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isEn = profile.language.isEnglish;
    final timeStr =
        '${profile.reminderHour.toString().padLeft(2, '0')}:${profile.reminderMinute.toString().padLeft(2, '0')}';

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SettingsIconBadge(
                icon: profile.reminderEnabled
                    ? LucideIcons.bellRing
                    : LucideIcons.bell,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Cute Daily Reminder' : 'Pengingat Harian Lucu',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      profile.reminderEnabled
                          ? (isEn
                              ? 'Active every day at $timeStr'
                              : 'Aktif setiap jam $timeStr')
                          : (isEn
                              ? 'Off — so you never forget to log spending'
                              : 'Nonaktif — biar nggak lupa catat jajan'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              MihuuChip(
                label: profile.reminderEnabled
                    ? (isEn ? 'On' : 'Aktif')
                    : (isEn ? 'Off' : 'Mati'),
                selected: profile.reminderEnabled,
                onTap: () async {
                  final next = !profile.reminderEnabled;
                  await ref
                      .read(userProfileProvider.notifier)
                      .setReminder(enabled: next);
                  final notif = ref.read(notificationServiceProvider);
                  if (next) {
                    await notif.scheduleDailyReminder(
                      hour: profile.reminderHour,
                      minute: profile.reminderMinute,
                      nickname: profile.nickname,
                    );
                  } else {
                    await notif.cancelDailyReminder();
                  }
                },
              ),
            ],
          ),
          if (profile.reminderEnabled) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                MihuuChip(
                  label: '20:00',
                  selected: profile.reminderHour == 20,
                  onTap: () async {
                    await ref
                        .read(userProfileProvider.notifier)
                        .setReminder(enabled: true, hour: 20, minute: 0);
                    await ref
                        .read(notificationServiceProvider)
                        .scheduleDailyReminder(
                          hour: 20,
                          minute: 0,
                          nickname: profile.nickname,
                        );
                  },
                ),
                const SizedBox(width: 8),
                MihuuChip(
                  label: '21:00',
                  selected: profile.reminderHour == 21,
                  onTap: () async {
                    await ref
                        .read(userProfileProvider.notifier)
                        .setReminder(enabled: true, hour: 21, minute: 0);
                    await ref
                        .read(notificationServiceProvider)
                        .scheduleDailyReminder(
                          hour: 21,
                          minute: 0,
                          nickname: profile.nickname,
                        );
                  },
                ),
                const Spacer(),
                MihuuButton(
                  label: isEn ? 'Test' : 'Tes',
                  variant: MihuuButtonVariant.soft,
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  onPressed: () async {
                    await ref
                        .read(notificationServiceProvider)
                        .showTestNotification(nickname: profile.nickname);
                    if (context.mounted) {
                      showMihuuToast(
                        context,
                        isEn
                            ? 'Test notification sent!'
                            : 'Notifikasi tes dikirim!',
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
