import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/subscription_entity.dart';
import '../providers/subscriptions_providers.dart';

class SubscriptionsScreen extends ConsumerWidget {
  const SubscriptionsScreen({super.key, this.isShellTab = false});

  final bool isShellTab;

  String _cycleLabel(SubscriptionCycle cycle, bool isEn) {
    if (!isEn) return cycle.label;
    return switch (cycle) {
      SubscriptionCycle.weekly => 'Weekly',
      SubscriptionCycle.monthly => 'Monthly',
      SubscriptionCycle.yearly => 'Yearly',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final dateFmt = DateFormat('d MMM yyyy', isEn ? 'en_US' : 'id_ID');
    final subsAsync = ref.watch(subscriptionsProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final now = DateTime.now();

    final fabBottom = isShellTab
        ? MihuuBottomNav.visualHeight + MediaQuery.viewPaddingOf(context).bottom + 4
        : 12.0;

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(right: 4, bottom: fabBottom),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: isEn ? 'Add Subscription' : 'Tambah Langganan',
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            useRootNavigator: true,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const _SubscriptionFormSheet(),
          ),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Subscription Radar' : 'Radar Langganan',
            subtitle: isEn
                ? 'Track D-2 free trials & annual costs'
                : 'Pantau free trial H-2 & total biaya per tahun',
            showBack: !isShellTab,
          ),
          Expanded(
            child: subsAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn
                      ? 'Failed to load subscriptions.'
                      : 'Gagal memuat daftar langganan.',
                ),
              ),
              data: (items) {
                final totalAnnual =
                    items.fold<int>(0, (sum, s) => sum + s.annualCost);
                final trialsSoon =
                    items.where((s) => s.isTrialEndingSoon(now)).toList();

                return ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    4,
                    16,
                    isShellTab ? fabBottom + 76 : 96,
                  ),
                  children: [
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn
                                ? 'Total Subscription Cost / Year'
                                : 'Total Biaya Langganan / Tahun',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyFormatter.format(totalAnnual),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: ds.expenseColor,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isEn
                                ? 'Equals ${CurrencyFormatter.format((totalAnnual + 6) ~/ 12)} per month'
                                : 'Setara ${CurrencyFormatter.format((totalAnnual + 6) ~/ 12)} per bulan',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (trialsSoon.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      MihuuSurfaceCard(
                        padding: const EdgeInsets.all(14),
                        borderColor: ds.expenseColor.withValues(alpha: 0.5),
                        backgroundColor:
                            ds.expenseSurface.withValues(alpha: 0.45),
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.triangleAlert,
                              color: ds.expenseColor,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                isEn
                                    ? '${trialsSoon.length} free trial(s) ending in ≤ 2 days! Check before auto-charging.'
                                    : '${trialsSoon.length} free trial hampir habis dalam ≤ 2 hari! Cek sebelum otomatis memotong saldo.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          isEn
                              ? 'No subscriptions logged yet. Add Spotify, Canva, iCloud, or any free trials.'
                              : 'Belum ada langganan dicatat. Tambahkan Spotify, Canva, iCloud, atau free trial lainnya.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      ...items.map((sub) {
                        final endingSoon = sub.isTrialEndingSoon(now);
                        final daysLeft = sub.trialDaysRemaining(now);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: MihuuSurfaceCard(
                            padding: const EdgeInsets.all(14),
                            borderColor: endingSoon
                                ? ds.expenseColor.withValues(alpha: 0.55)
                                : null,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        sub.name,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        isEn
                                            ? '${CurrencyFormatter.format(sub.amount)} / ${_cycleLabel(sub.billingCycle, true)} • ${CurrencyFormatter.format(sub.annualCost)}/yr'
                                            : '${CurrencyFormatter.format(sub.amount)} / ${sub.billingCycle.label} • ${CurrencyFormatter.format(sub.annualCost)}/thn',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                      if (sub.isFreeTrial &&
                                          sub.trialEndsAt != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          isEn
                                              ? (daysLeft != null && daysLeft >= 0
                                                  ? 'Free Trial ends ${daysLeft == 0 ? 'today' : 'in $daysLeft days'} (${dateFmt.format(sub.trialEndsAt!.toLocal())})'
                                                  : 'Free Trial ended (${dateFmt.format(sub.trialEndsAt!.toLocal())})')
                                              : (daysLeft != null && daysLeft >= 0
                                                  ? 'Free Trial berakhir ${daysLeft == 0 ? 'hari ini' : '$daysLeft hari lagi'} (${dateFmt.format(sub.trialEndsAt!.toLocal())})'
                                                  : 'Free Trial selesai (${dateFmt.format(sub.trialEndsAt!.toLocal())})'),
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: endingSoon
                                                ? ds.expenseColor
                                                : theme.colorScheme.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                MihuuIconButton(
                                  icon: LucideIcons.trash2,
                                  tooltip: isEn ? 'Delete' : 'Hapus',
                                  size: 36,
                                  iconSize: 17,
                                  bordered: false,
                                  backgroundColor: Colors.transparent,
                                  onPressed: () async {
                                    await ref
                                        .read(subscriptionsRepositoryProvider)
                                        .deleteSubscription(sub.id);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionFormSheet extends ConsumerStatefulWidget {
  const _SubscriptionFormSheet();

  @override
  ConsumerState<_SubscriptionFormSheet> createState() =>
      _SubscriptionFormSheetState();
}

class _SubscriptionFormSheetState
    extends ConsumerState<_SubscriptionFormSheet> {
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  SubscriptionCycle _cycle = SubscriptionCycle.monthly;
  bool _isFreeTrial = false;
  DateTime _date = DateTime.now().add(const Duration(days: 7));

  String _cycleLabel(SubscriptionCycle cycle, bool isEn) {
    if (!isEn) return cycle.label;
    return switch (cycle) {
      SubscriptionCycle.weekly => 'Weekly',
      SubscriptionCycle.monthly => 'Monthly',
      SubscriptionCycle.yearly => 'Yearly',
    };
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final ds = MihuuDesignSystem.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEn ? 'Add Subscription' : 'Tambah Langganan',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: kSubscriptionPresets.map((p) {
                return MihuuChip(
                  label: p.name,
                  selected: _nameCtrl.text == p.name,
                  onTap: () => setState(() {
                    _nameCtrl.text = p.name;
                    _amountCtrl.text = p.defaultAmount.toString();
                    _cycle = p.cycle;
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            MihuuTextField(
              controller: _nameCtrl,
              label: isEn ? 'Service name' : 'Nama layanan',
              hint: isEn
                  ? 'e.g. Spotify, Canva, iCloud'
                  : 'Mis. Spotify, Canva, iCloud',
            ),
            const SizedBox(height: 10),
            MihuuTextField(
              controller: _amountCtrl,
              label: isEn ? 'Billing amount (Rp)' : 'Biaya per tagihan (Rp)',
              hint: '54990',
              textCapitalization: TextCapitalization.none,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: SubscriptionCycle.values.map((c) {
                return MihuuChip(
                  label: _cycleLabel(c, isEn),
                  selected: _cycle == c,
                  onTap: () => setState(() => _cycle = c),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                MihuuChip(
                  label: isEn
                      ? (_isFreeTrial ? 'Free Trial: Yes' : 'Free Trial: No')
                      : (_isFreeTrial ? 'Free Trial: Ya' : 'Free Trial: Tidak'),
                  selected: _isFreeTrial,
                  onTap: () => setState(() => _isFreeTrial = !_isFreeTrial),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MihuuButton(
                    label: '${_date.day}/${_date.month}/${_date.year}',
                    icon: LucideIcons.calendar,
                    variant: MihuuButtonVariant.soft,
                    height: 38,
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 30),
                        ),
                        lastDate: DateTime.now().add(
                          const Duration(days: 365 * 2),
                        ),
                      );
                      if (picked != null && mounted) {
                        setState(() => _date = picked);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            MihuuButton(
              label: isEn ? 'Save Subscription' : 'Simpan Langganan',
              icon: LucideIcons.check,
              expand: true,
              onPressed: () async {
                final amount = int.tryParse(
                      _amountCtrl.text.replaceAll(RegExp(r'\D'), ''),
                    ) ??
                    0;
                try {
                  await ref
                      .read(subscriptionsRepositoryProvider)
                      .addSubscription(
                        name: _nameCtrl.text,
                        amount: amount,
                        billingCycle: _cycle,
                        isFreeTrial: _isFreeTrial,
                        trialEndsAt: _isFreeTrial ? _date : null,
                        nextBillingDate: _date,
                      );
                  if (context.mounted) Navigator.of(context).pop();
                } on ArgumentError catch (e) {
                  if (context.mounted) {
                    showMihuuToast(context, e.message.toString());
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
