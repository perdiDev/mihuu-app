import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/contrast_helper.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/weekly_report_calculator.dart';
import '../providers/weekly_report_reminder_provider.dart';

enum _ReportEntryKind { weekly, monthly }

class _ReportNotificationEntry {
  const _ReportNotificationEntry({
    required this.kind,
    required this.key,
    required this.sortDate,
    required this.isUnread,
    required this.isLatest,
  });

  final _ReportEntryKind kind;
  final String key;
  final DateTime sortDate;
  final bool isUnread;
  final bool isLatest;
}

/// Dedicated notification feed combining saved Weekly Reports and Monthly
/// Wrapped recaps in one chronological list, distinguished by icon.
class ReportNotificationsScreen extends ConsumerWidget {
  const ReportNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ds = MihuuDesignSystem.of(context);
    final theme = Theme.of(context);
    final reminder = ref.watch(weeklyReportReminderProvider);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final isEn = language == AppLanguage.en;
    final locale = isEn ? 'en_US' : 'id_ID';
    final dayMonthFmt = DateFormat('d MMM', locale);
    final monthYearFmt = DateFormat('MMMM yyyy', locale);
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom + 24;

    final secondaryText = ContrastHelper.ensureReadable(
      background: ds.cardBackground,
      preferred: theme.colorScheme.onSurfaceVariant,
      minRatio: 4.5,
    );

    final entries = <_ReportNotificationEntry>[
      for (final key in reminder.savedWeeklyKeys)
        () {
          final parsed = WeeklyReportCalculator.parseReportWindowKey(key);
          return _ReportNotificationEntry(
            kind: _ReportEntryKind.weekly,
            key: key,
            sortDate: parsed ?? DateTime(1970),
            isUnread: reminder.isWeeklyUnread(key),
            isLatest: key == reminder.activeReportKey,
          );
        }(),
      for (final key in reminder.savedMonthlyWrappedKeys)
        () {
          final parsed = parseMonthlyWrappedKey(key);
          final endOfMonth = parsed == null
              ? DateTime(1970)
              : DateTime(parsed.year, parsed.month + 1, 0);
          return _ReportNotificationEntry(
            kind: _ReportEntryKind.monthly,
            key: key,
            sortDate: endOfMonth,
            isUnread: reminder.isWrappedUnread(key),
            isLatest: false,
          );
        }(),
    ]..sort((a, b) => b.sortDate.compareTo(a.sortDate));

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Notifications' : 'Notifikasi',
            subtitle: isEn
                ? 'Saved weekly reports & monthly wrapped'
                : 'Daftar rapor mingguan & monthly wrapped',
            showBack: true,
          ),
          Expanded(
            child: entries.isEmpty
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(28, 24, 28, bottomPadding),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              LucideIcons.bell,
                              size: 24,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            isEn
                                ? 'No notifications yet'
                                : 'Belum ada notifikasi',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Weekly reports and monthly wrapped will stay saved here.'
                                : 'Rapor mingguan dan monthly wrapped akan tersimpan di sini agar bisa dibuka kapan saja.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: secondaryText,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPadding),
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final isWeekly = entry.kind == _ReportEntryKind.weekly;
                      final icon = isWeekly
                          ? LucideIcons.fileText
                          : LucideIcons.sparkles;
                      final iconColor = isWeekly
                          ? theme.colorScheme.primary
                          : ds.incomeColor;

                      final String title;
                      final String subtitle;
                      if (isWeekly) {
                        final endDate =
                            WeeklyReportCalculator.parseReportWindowKey(
                          entry.key,
                        );
                        title = entry.isLatest
                            ? (isEn
                                ? 'Weekly Report · Latest'
                                : 'Rapor Mingguan · Terbaru')
                            : (isEn ? 'Weekly Report' : 'Rapor Mingguan');
                        subtitle = endDate == null
                            ? entry.key
                            : () {
                                final range =
                                    WeeklyReportCalculator.weekRangeForEndDate(
                                  endDate,
                                );
                                return '${dayMonthFmt.format(range.startDate)} – ${dayMonthFmt.format(range.endDate)} ${range.endDate.year}';
                              }();
                      } else {
                        final monthDate = parseMonthlyWrappedKey(entry.key);
                        title = 'Monthly Wrapped';
                        subtitle = monthDate == null
                            ? entry.key
                            : monthYearFmt.format(monthDate);
                      }

                      return _NotificationTile(
                        icon: icon,
                        iconColor: iconColor,
                        title: title,
                        subtitle: subtitle,
                        isUnread: entry.isUnread,
                        secondaryText: secondaryText,
                        onTap: () async {
                          HapticFeedback.selectionClick();
                          final router = GoRouter.of(context);
                          final notifier =
                              ref.read(weeklyReportReminderProvider.notifier);
                          if (isWeekly) {
                            await notifier.markWeeklyReportSeen(entry.key);
                            router.push('/rapor-mingguan?date=${entry.key}');
                          } else {
                            await notifier.markMonthlyWrappedSeen(entry.key);
                            router.push('/wrapped?month=${entry.key}');
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.isUnread,
    required this.secondaryText,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool isUnread;
  final Color secondaryText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final theme = Theme.of(context);
    return MihuuPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: isUnread
              ? theme.colorScheme.primary.withValues(alpha: 0.06)
              : ds.cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isUnread
                ? theme.colorScheme.primary.withValues(alpha: 0.35)
                : ds.cardBorder.withValues(alpha: 0.72),
            width: ds.borderWidth,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (isUnread) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: ds.expenseColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              LucideIcons.chevronRight,
              size: 18,
              color: secondaryText,
            ),
          ],
        ),
      ),
    );
  }
}
