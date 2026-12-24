import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/reward_voucher.dart';
import '../providers/gamification_providers.dart';
import '../providers/reward_voucher_provider.dart';

class RewardVouchersScreen extends ConsumerWidget {
  const RewardVouchersScreen({super.key});

  static final _dateFormat = DateFormat('d MMM yyyy', 'id_ID');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final activeDateFmt = isEn ? DateFormat('d MMM yyyy', 'en_US') : _dateFormat;
    final streakAsync = ref.watch(streakBadgeSummaryProvider);
    final claimedMap = ref.watch(claimedVouchersProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Reward Vouchers' : 'Kupon Hadiah',
            subtitle: isEn
                ? 'Little treats for your saving habit'
                : 'Hadiah kecil buat kamu yang rajin hemat',
            showBack: true,
          ),
          Expanded(
            child: streakAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn
                      ? 'Could not load vouchers. Please try again later.'
                      : 'Kupon belum bisa dimuat. Coba lagi nanti ya.',
                ),
              ),
              data: (summary) {
                final vouchers = defaultRewardVouchers
                    .map(
                      (v) => v.resolve(
                        currentStreak: summary.currentStreak,
                        longestStreak: summary.longestStreak,
                        totalTransactions: summary.totalTransactions,
                        claimedAt: claimedMap[v.id],
                      ),
                    )
                    .toList();
                final unlockedCount =
                    vouchers.where((v) => v.isUnlocked).length;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
                  children: [
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              LucideIcons.gift,
                              size: 22,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEn
                                      ? '$unlockedCount of ${vouchers.length} vouchers unlocked'
                                      : '$unlockedCount dari ${vouchers.length} kupon terbuka',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isEn
                                      ? 'Once unlocked, tap Claim and show this screen!'
                                      : 'Kalau sudah terbuka, ketuk Klaim lalu tunjukkan layar ini ya!',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (final voucher in vouchers) ...[
                      _VoucherTicketCard(
                        voucher: voucher,
                        isEn: isEn,
                        claimedDateLabel: voucher.claimedAt == null
                            ? null
                            : activeDateFmt.format(voucher.claimedAt!.toLocal()),
                        onClaim: () =>
                            _confirmClaim(context, ref, voucher, ds, isEn: isEn),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClaim(
    BuildContext context,
    WidgetRef ref,
    RewardVoucher voucher,
    MihuuDesignSystem ds, {
    required bool isEn,
  }) async {
    final title = voucher.localizedTitle(isEn: isEn);
    final confirmed = await showMihuuConfirmDialog(
      context,
      title: isEn ? 'Claim $title?' : 'Klaim $title?',
      message: isEn
          ? 'Show this voucher after claiming as proof of your special reward!'
          : 'Tunjukkan kupon ini setelah diklaim sebagai bukti hadiah spesialmu!',
      confirmLabel: isEn ? 'Claim Now' : 'Klaim Sekarang',
      destructive: false,
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(claimedVouchersProvider.notifier).claim(voucher.id);
    if (context.mounted) {
      showMihuuToast(
        context,
        isEn
            ? '$title claimed!'
            : '$title berhasil diklaim!',
      );
    }
  }
}

class _VoucherTicketCard extends StatelessWidget {
  const _VoucherTicketCard({
    required this.voucher,
    required this.isEn,
    required this.claimedDateLabel,
    required this.onClaim,
  });

  final RewardVoucher voucher;
  final bool isEn;
  final String? claimedDateLabel;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final accent = Color(voucher.accentHex);

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Opacity(
        opacity: voucher.isUnlocked ? 1.0 : 0.65,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                _voucherIcon(voucher.iconKey),
                size: 22,
                color: accent,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    voucher.localizedTitle(isEn: isEn),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    voucher.localizedSubtitle(isEn: isEn),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (voucher.isClaimed)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: ds.incomeSurface,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.circleCheck,
                            size: 14,
                            color: ds.incomeColor,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isEn
                                ? 'Claimed • $claimedDateLabel'
                                : 'Diklaim • $claimedDateLabel',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: ds.incomeColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (voucher.isUnlocked)
                    MihuuButton(
                      label: isEn ? 'Claim Voucher' : 'Klaim Kupon',
                      icon: LucideIcons.ticket,
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      onPressed: onClaim,
                    )
                  else
                    Row(
                      children: [
                        Icon(
                          LucideIcons.lock,
                          size: 13,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            voucher.localizedRequirementLabel(isEn: isEn),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _voucherIcon(String key) {
    return switch (key) {
      'ice_cream' => LucideIcons.iceCreamCone,
      'utensils' => LucideIcons.utensils,
      'sparkles' => LucideIcons.sparkles,
      'coffee' => LucideIcons.coffee,
      'film' => LucideIcons.film,
      _ => LucideIcons.gift,
    };
  }
}
