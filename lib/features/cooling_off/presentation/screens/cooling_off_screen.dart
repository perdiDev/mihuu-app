import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../post_purchase/domain/regret_risk_predictor.dart';
import '../../../post_purchase/presentation/providers/regret_risk_providers.dart';
import '../../../post_purchase/presentation/widgets/regret_risk_banner.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/cooling_off_item.dart';
import '../providers/cooling_off_providers.dart';

class CoolingOffScreen extends ConsumerStatefulWidget {
  const CoolingOffScreen({super.key});

  @override
  ConsumerState<CoolingOffScreen> createState() => _CoolingOffScreenState();
}

class _CoolingOffScreenState extends ConsumerState<CoolingOffScreen> {
  Timer? _ticker;
  DateTime _nowUtc = DateTime.now().toUtc();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _nowUtc = DateTime.now().toUtc());
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final itemsAsync = ref.watch(coolingOffItemsProvider);
    final totalSaved = ref.watch(coolingOffSavedTotalProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          right: 4,
          bottom: MediaQuery.viewPaddingOf(context).bottom + 12,
        ),
        child: MihuuFab(
          icon: LucideIcons.plus,
          label: isEn ? 'Hold Item' : 'Tahan Barang',
          onPressed: () => _showAddSheet(context, isEn: isEn),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Cooling-Off Timer' : 'Tahan Beli Dulu',
            subtitle: isEn
                ? 'Pause 24–72 hours before an impulse checkout'
                : 'Beri jeda 24–72 jam sebelum checkout impulsif',
            showBack: true,
          ),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Text(
                  isEn
                      ? 'Could not load list. Please try again later.'
                      : 'Daftar belum bisa dimuat. Coba lagi nanti ya.',
                ),
              ),
              data: (items) {
                final waiting = items
                    .where((i) => i.status == CoolingOffStatus.waiting)
                    .toList();
                final resolved = items
                    .where((i) => i.status != CoolingOffStatus.waiting)
                    .toList();

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                  children: [
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: ds.incomeSurface,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              LucideIcons.shieldCheck,
                              size: 24,
                              color: ds.incomeColor,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEn
                                      ? 'Successfully Saved'
                                      : 'Berhasil Diselamatkan',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  CurrencyFormatter.format(totalSaved),
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    color: ds.incomeColor,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (items.isEmpty)
                      MihuuSurfaceCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 34,
                        ),
                        child: Column(
                          children: [
                            Icon(
                              LucideIcons.hourglass,
                              size: 36,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              isEn
                                  ? 'No items on hold yet'
                                  : 'Belum ada barang yang ditahan',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isEn
                                  ? 'Tempted to buy something? Add it here to think calmly for 24 or 72 hours!'
                                  : 'Lagi kepengin beli sesuatu? Masukkan ke sini dulu biar bisa mikir tenang 24 atau 72 jam!',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (waiting.isNotEmpty) ...[
                      Text(
                        isEn
                            ? 'Waiting (${waiting.length})'
                            : 'Sedang Menunggu (${waiting.length})',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final item in waiting) ...[
                        _CoolingOffTile(
                          item: item,
                          nowUtc: _nowUtc,
                          isEn: isEn,
                          onResisted: () => _markStatus(
                            item,
                            CoolingOffStatus.resisted,
                            isEn
                                ? 'Yay! You saved ${CurrencyFormatter.format(item.price)}!'
                                : 'Yeay! Kamu berhasil menyelamatkan ${CurrencyFormatter.format(item.price)}!',
                          ),
                          onBought: () => _markStatus(
                            item,
                            CoolingOffStatus.bought,
                            isEn
                                ? '"${item.name}" marked as bought.'
                                : '"${item.name}" ditandai jadi dibeli.',
                          ),
                          onDelete: () => ref
                              .read(coolingOffRepositoryProvider)
                              .deleteItem(item.id),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                    if (resolved.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        isEn
                            ? 'Decision History (${resolved.length})'
                            : 'Riwayat Keputusan (${resolved.length})',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final item in resolved) ...[
                        _CoolingOffTile(
                          item: item,
                          nowUtc: _nowUtc,
                          isEn: isEn,
                          onDelete: () => ref
                              .read(coolingOffRepositoryProvider)
                              .deleteItem(item.id),
                        ),
                        const SizedBox(height: 10),
                      ],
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

  Future<void> _markStatus(
    CoolingOffItemEntity item,
    CoolingOffStatus status,
    String toastMessage,
  ) async {
    await ref.read(coolingOffRepositoryProvider).markStatus(item.id, status);
    if (mounted) {
      showMihuuToast(context, toastMessage);
    }
  }

  Future<void> _showAddSheet(BuildContext context, {required bool isEn}) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final noteController = TextEditingController();
    final history = ref.read(regretRiskHistoryProvider).asData?.value ?? const [];
    var durationHours = 24;

    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final ds = MihuuDesignSystem.of(sheetContext);
            final bottom = MediaQuery.viewInsetsOf(sheetContext).bottom;
            final parsedPrice = int.tryParse(
                  priceController.text.replaceAll(RegExp(r'[^0-9]'), ''),
                ) ??
                0;
            final assessment = RegretRiskPredictor.assess(
              transactions: history,
              amount: parsedPrice,
              atTime: DateTime.now(),
            );
            return Container(
              decoration: BoxDecoration(
                color: ds.cardBackground,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isEn ? 'Cooling-Off Timer' : 'Tahan Beli Dulu',
                      style: Theme.of(sheetContext)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    MihuuTextField(
                      controller: nameController,
                      label: isEn ? 'Item Name' : 'Nama Barang',
                      hint: isEn
                          ? 'e.g. Cute bag, new keyboard'
                          : 'Mis. Tas lucuu, keyboard baru',
                    ),
                    const SizedBox(height: 10),
                    MihuuTextField(
                      controller: priceController,
                      label: isEn
                          ? 'Estimated Price (Rp)'
                          : 'Perkiraan Harga (Rp)',
                      hint: isEn ? 'e.g. 150000' : 'Mis. 150000',
                      textCapitalization: TextCapitalization.none,
                      onChanged: (_) => setSheetState(() {}),
                    ),
                    const SizedBox(height: 10),
                    MihuuTextField(
                      controller: noteController,
                      label: isEn
                          ? 'Why do you want it? (optional)'
                          : 'Kenapa ingin beli? (opsional)',
                      hint: isEn
                          ? 'e.g. On 12.12 sale'
                          : 'Mis. Lagi diskon 12.12',
                    ),
                    const SizedBox(height: 12),
                    RegretRiskBanner(
                      assessment: assessment,
                      isEn: isEn,
                      showColdStartHint: true,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        MihuuChip(
                          label: isEn ? '24 Hours' : '24 Jam',
                          selected: durationHours == 24,
                          onTap: () =>
                              setSheetState(() => durationHours = 24),
                        ),
                        MihuuChip(
                          label: isEn ? '72 Hours' : '72 Jam',
                          selected: durationHours == 72,
                          onTap: () =>
                              setSheetState(() => durationHours = 72),
                        ),
                        if (assessment.hasEnoughData &&
                            assessment.level == RegretRiskLevel.high)
                          Text(
                            isEn ? 'Suggested: 72h' : 'Saran: 72 Jam',
                            style: Theme.of(sheetContext)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: ds.expenseColor,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    MihuuButton(
                      label: isEn ? 'Start Countdown' : 'Mulai Hitung Mundur',
                      icon: LucideIcons.timer,
                      expand: true,
                      onPressed: () async {
                        final name = nameController.text.trim();
                        final price = int.tryParse(
                          priceController.text
                              .replaceAll(RegExp(r'[^0-9]'), ''),
                        );
                        if (name.isEmpty || price == null || price <= 0) {
                          showMihuuToast(
                            sheetContext,
                            isEn
                                ? 'Please enter a valid item name and price.'
                                : 'Isi nama barang dan harga yang valid ya.',
                          );
                          return;
                        }
                        await ref.read(coolingOffRepositoryProvider).addItem(
                              name: name,
                              price: price,
                              durationHours: durationHours,
                              note: noteController.text,
                            );
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      priceController.dispose();
      noteController.dispose();
    });
  }
}

class _CoolingOffTile extends StatelessWidget {
  const _CoolingOffTile({
    required this.item,
    required this.nowUtc,
    required this.isEn,
    this.onResisted,
    this.onBought,
    required this.onDelete,
  });

  final CoolingOffItemEntity item;
  final DateTime nowUtc;
  final bool isEn;
  final VoidCallback? onResisted;
  final VoidCallback? onBought;
  final VoidCallback onDelete;

  String _formatRemaining(Duration d) {
    final hours = d.inHours;
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return isEn ? '${hours}h ${mins}m ${secs}s' : '${hours}j ${mins}m ${secs}d';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isWaiting = item.status == CoolingOffStatus.waiting;
    final isReady = item.isReadyAt(nowUtc);
    final remaining = item.remainingAt(nowUtc);

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.format(item.price),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              MihuuIconButton(
                icon: LucideIcons.trash2,
                tooltip: isEn ? 'Delete' : 'Hapus',
                size: 34,
                iconSize: 16,
                bordered: false,
                backgroundColor: Colors.transparent,
                onPressed: onDelete,
              ),
            ],
          ),
          if (item.note != null && item.note!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.note!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 10),
          if (isWaiting) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: (isReady ? ds.incomeSurface : theme.colorScheme.primary.withValues(alpha: 0.1)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isReady ? LucideIcons.circleCheck : LucideIcons.hourglass,
                    size: 15,
                    color: isReady ? ds.incomeColor : theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isReady
                        ? (isEn
                            ? 'Wait time is over! Still need it?'
                            : 'Waktu tunggu selesai! Masih butuh nggak?')
                        : (isEn
                            ? 'Time left: ${_formatRemaining(remaining)}'
                            : 'Sisa waktu: ${_formatRemaining(remaining)}'),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color:
                          isReady ? ds.incomeColor : theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: MihuuButton(
                    label: isEn ? 'Resisted!' : 'Berhasil Nahan!',
                    icon: LucideIcons.partyPopper,
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    onPressed: onResisted,
                  ),
                ),
                const SizedBox(width: 8),
                MihuuButton(
                  label: isEn ? 'Bought It' : 'Jadi Beli',
                  variant: MihuuButtonVariant.secondary,
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  onPressed: onBought,
                ),
              ],
            ),
          ] else if (item.status == CoolingOffStatus.resisted)
            Row(
              children: [
                Icon(LucideIcons.circleCheck, size: 15, color: ds.incomeColor),
                const SizedBox(width: 6),
                Text(
                  isEn
                      ? 'Resisted! Money saved'
                      : 'Berhasil nahan! Uang terselamatkan',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: ds.incomeColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Icon(
                  LucideIcons.shoppingBag,
                  size: 15,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  isEn ? 'Ended up buying it' : 'Akhirnya jadi dibeli',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
