import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/gentle_coach_mark.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/demo_mode_provider.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../settings/presentation/widgets/whats_new_card.dart';
import '../../../special_dates/presentation/widgets/special_date_banner.dart';
import '../../../subscriptions/presentation/providers/subscriptions_providers.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../weekly_report/domain/weekly_report_calculator.dart';
import '../../domain/entities/monthly_wrapped_data.dart';
import 'dashboard_layout_tokens.dart';

/// Displays contextual notices on the dashboard, keeping at most one
/// priority actionable banner visible below the hero balance card.
class DashboardNoticeStrip extends ConsumerWidget {
  const DashboardNoticeStrip({
    super.key,
    required this.now,
    required this.isZen,
    required this.demoMode,
  });

  final DateTime now;
  final bool isZen;
  final bool demoMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn = ref.watch(
      userProfileProvider.select((s) => s.language == AppLanguage.en),
    );
    final weekStartsOnMonday = ref.watch(
      userProfileProvider.select((s) => s.weekStartsOnMonday),
    );
    final endingTrials = ref.watch(endingSoonTrialsProvider);
    final txCount = ref
            .watch(monthlyTransactionsProvider(year: now.year, month: now.month))
            .asData
            ?.value
            .length ??
        0;
    final theme = Theme.of(context);

    Widget? priorityBanner;
    if (!isZen) {
      if (endingTrials.isNotEmpty) {
        priorityBanner = _NoticeBannerCard(
          icon: LucideIcons.triangleAlert,
          text: isEn
              ? '${endingTrials.length} free trial(s) ending within 2 days. Tap to check.'
              : '${endingTrials.length} free trial berakhir dalam ≤ 2 hari. Ketuk untuk cek.',
          onTap: () => context.push('/langganan'),
        );
      } else if (shouldShowMonthlyWrappedBanner(now, transactionCount: txCount)) {
        priorityBanner = _NoticeBannerCard(
          icon: LucideIcons.sparkles,
          text: isEn
              ? 'Mihuu Wrapped is ready! See your financial recap.'
              : 'Mihuu Wrapped sudah siap! Lihat rekap keuanganmu.',
          onTap: () => context.push('/wrapped'),
        );
      } else if (WeeklyReportCalculator.shouldShowBanner(
        now,
        weekStartsOnMonday: weekStartsOnMonday,
      )) {
        priorityBanner = _NoticeBannerCard(
          icon: LucideIcons.award,
          text: isEn
              ? 'Weekly Report is ready! See your Mihuu cat stamp.'
              : 'Rapor Mingguan sudah siap! Lihat stempel kucing Mihuu minggu ini.',
          onTap: () => context.push('/rapor-mingguan'),
        );
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const GentleCoachMark(
          markKey: 'dashboard_hidden_gestures',
          icon: LucideIcons.sparkles,
          message:
              'Tip: Goyang HP untuk sensor saldo, tarik ke bawah atau ketuk ikon cari untuk Command Palette, dan elus kucing Mihuu!',
        ),
        const WhatsNewCard(),
        if (demoMode)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DashboardLayoutTokens.horizontalPadding,
              0,
              DashboardLayoutTokens.horizontalPadding,
              DashboardLayoutTokens.tightGap,
            ),
            child: MihuuPressable(
              onTap: () {
                ref.read(demoModeProvider.notifier).setEnabled(false);
                showMihuuToast(
                  context,
                  isEn
                      ? 'Returned to your real records.'
                      : 'Kembali ke data catatan aslimu.',
                );
              },
              child: MihuuSurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.flaskConical,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isEn
                            ? 'Demo Mode active — showing sample data. Tap to exit.'
                            : 'Mode Pamer aktif — menampilkan data contoh. Ketuk untuk kembali.',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      LucideIcons.x,
                      size: 15,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (!isZen) const SpecialDateBanner(),
        ?priorityBanner,
      ],
    );
  }
}

class _NoticeBannerCard extends StatelessWidget {
  const _NoticeBannerCard({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DashboardLayoutTokens.horizontalPadding,
        0,
        DashboardLayoutTokens.horizontalPadding,
        DashboardLayoutTokens.tightGap,
      ),
      child: MihuuPressable(
        onTap: onTap,
        child: MihuuSurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                LucideIcons.chevronRight,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
