import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/safe_currency_text.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/repositories/card_repository.dart';
import '../providers/card_order_provider.dart';
import '../providers/card_providers.dart';
import '../widgets/card_action_sheet.dart';
import '../widgets/card_form_sheet.dart';
import '../widgets/card_icon_helper.dart';
import '../widgets/card_order_sheet.dart';
import '../widgets/card_visual_tile.dart';
import '../widgets/wallet_transfer_sheet.dart';

const String _maskedAmount = 'Rp••••••';

class CardsScreen extends ConsumerStatefulWidget {
  const CardsScreen({super.key, this.isShellTab = false});

  final bool isShellTab;

  @override
  ConsumerState<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends ConsumerState<CardsScreen> {
  CardType? _selectedKind;
  bool _hiddenOnly = false;

  @override
  Widget build(BuildContext context) {
    final isEn = ref.watch(
      userProfileProvider.select((p) => p.language == AppLanguage.en),
    );
    final balanceHidden = ref.watch(
      userProfileProvider.select((p) => p.balanceHidden),
    );
    final summariesAsync = ref.watch(cardBalanceSummariesProvider);
    ref.watch(cardOrderProvider);
    final orderedNotifier = ref.read(cardOrderProvider.notifier);
    final compute = ref.watch(computeCardBalancesUseCaseProvider);
    final headerSummaries = summariesAsync.value;
    final orderedHeaderSummaries = headerSummaries != null
        ? orderedNotifier.applyTo(headerSummaries)
        : const <CardBalanceSummary>[];
    final theme = Theme.of(context);
    final bottomPadding = widget.isShellTab
        ? MihuuBottomNav.visualHeight + MediaQuery.viewPaddingOf(context).bottom + 4
        : MediaQuery.viewPaddingOf(context).bottom + 24;

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          right: 4,
          bottom: widget.isShellTab ? bottomPadding : bottomPadding - 8,
        ),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: isEn ? 'Add Card' : 'Tambah Kartu',
          onPressed: () => showCardFormSheet(context),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Cards & Wallets' : 'Kartu & Dompet',
            subtitle: isEn
                ? 'Manage savings, cash, and accounts'
                : 'Kelola tabungan, cash, dan rekeningmu',
            showBack: !widget.isShellTab,
            trailing: orderedHeaderSummaries.length > 1
                ? MihuuIconButton(
                    icon: LucideIcons.listOrdered,
                    tooltip: isEn ? 'Reorder wallets' : 'Atur urutan dompet',
                    size: 38,
                    iconSize: 18,
                    onPressed: () => showCardOrderSheet(
                      context,
                      summaries: orderedHeaderSummaries,
                    ),
                  )
                : null,
          ),
          Expanded(
            child: summariesAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.wallet,
                        size: 36,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isEn
                            ? 'Sorry, cards could not be loaded. Please try again later.'
                            : 'Maaf, daftar kartu belum bisa dimuat. Coba lagi nanti ya.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      MihuuButton(
                        label: isEn ? 'Try again' : 'Coba lagi',
                        variant: MihuuButtonVariant.soft,
                        onPressed: () => ref.invalidate(cardsListProvider),
                      ),
                    ],
                  ),
                ),
              ),
              data: (rawSummaries) {
                final summaries = orderedNotifier.applyTo(rawSummaries);
                if (summaries.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.walletCards,
                            size: 40,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isEn ? 'No wallets yet' : 'Belum ada dompet',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Add cash, bank account, or e-wallet to start tracking balances.'
                                : 'Tambahkan cash, rekening bank, atau e-wallet untuk mulai melacak saldomu.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 18),
                          MihuuButton(
                            label: isEn ? 'Add first card' : 'Tambah kartu pertama',
                            icon: LucideIcons.plus,
                            onPressed: () => showCardFormSheet(context),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final totalBalance = compute.totalBalanceOf(summaries);
                final hiddenCount = compute.hiddenCountOf(summaries);
                final hiddenBalance = compute.hiddenBalanceOf(summaries);
                final presentKinds = <CardType>{
                  for (final s in summaries) s.card.kind,
                }.toList();

                final showAll = _selectedKind == null && !_hiddenOnly;
                final filtered = summaries.where((s) {
                  if (_hiddenOnly && !s.card.isHidden) return false;
                  if (_selectedKind != null && s.card.kind != _selectedKind) {
                    return false;
                  }
                  return true;
                }).toList();

                final visibleItems = showAll
                    ? filtered.where((s) => !s.card.isHidden).toList()
                    : filtered;
                final hiddenItems = showAll
                    ? filtered.where((s) => s.card.isHidden).toList()
                    : const <CardBalanceSummary>[];

                return ListView(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, bottomPadding + 76),
                  children: [
                    _WalletHeroSummaryCard(
                      summaries: summaries,
                      totalBalance: totalBalance,
                      hiddenCount: hiddenCount,
                      hiddenBalance: hiddenBalance,
                      balanceHidden: balanceHidden,
                      isEn: isEn,
                      onTogglePrivacy: () => ref
                          .read(userProfileProvider.notifier)
                          .toggleBalanceHidden(),
                      onTransfer: () => showWalletTransferSheet(context),
                      onReconcile: () => context.push('/cek-selisih'),
                    ),
                    if (summaries.length > 1) ...[
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            MihuuChip(
                              label: isEn ? 'All' : 'Semua',
                              selected: showAll,
                              onTap: () => setState(() {
                                _selectedKind = null;
                                _hiddenOnly = false;
                              }),
                            ),
                            for (final kind in presentKinds) ...[
                              const SizedBox(width: 8),
                              MihuuChip(
                                label: kind.label,
                                icon: cardIconFromKey(kind.defaultIconKey),
                                selected: !_hiddenOnly && _selectedKind == kind,
                                onTap: () => setState(() {
                                  _hiddenOnly = false;
                                  _selectedKind =
                                      _selectedKind == kind ? null : kind;
                                }),
                              ),
                            ],
                            if (hiddenCount > 0) ...[
                              const SizedBox(width: 8),
                              MihuuChip(
                                label: isEn ? 'Hidden' : 'Tersembunyi',
                                icon: LucideIcons.eyeOff,
                                selected: _hiddenOnly,
                                onTap: () => setState(() {
                                  _hiddenOnly = !_hiddenOnly;
                                  _selectedKind = null;
                                }),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            isEn
                                ? 'No wallets match this filter.'
                                : 'Tidak ada dompet yang cocok dengan filter ini.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    else ...[
                      for (final summary in visibleItems) ...[
                        _buildTile(
                          context: context,
                          summary: summary,
                          allSummaries: summaries,
                          balanceShare:
                              compute.positiveShareOf(summary, summaries),
                          balanceHidden: balanceHidden,
                          isEn: isEn,
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (hiddenItems.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.eyeOff,
                                size: 13,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isEn
                                    ? 'Hidden Wallets · ${hiddenItems.length}'
                                    : 'Dompet Tersembunyi · ${hiddenItems.length}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        for (final summary in hiddenItems) ...[
                          _buildTile(
                            context: context,
                            summary: summary,
                            allSummaries: summaries,
                            balanceShare: null,
                            balanceHidden: balanceHidden,
                            isEn: isEn,
                          ),
                          const SizedBox(height: 10),
                        ],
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

  Widget _buildTile({
    required BuildContext context,
    required CardBalanceSummary summary,
    required List<CardBalanceSummary> allSummaries,
    required double? balanceShare,
    required bool balanceHidden,
    required bool isEn,
  }) {
    void openActions() => showCardActionSheet(
          context,
          summary: summary,
          balanceShare: balanceShare,
          onDelete: () => _confirmDelete(context, summary.card, isEn),
        );

    return CardVisualTile(
      summary: summary,
      balanceShare: balanceShare,
      balanceHidden: balanceHidden,
      onTap: openActions,
      onMoreTap: openActions,
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    CardEntity card,
    bool isEn,
  ) async {
    final confirmed = await showMihuuConfirmDialog(
      context,
      title: isEn ? 'Delete card?' : 'Hapus kartu?',
      message: isEn
          ? 'Card "${card.name}" will be removed from Mihuu.'
          : 'Kartu "${card.name}" akan dihapus dari Mihuu.',
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(cardRepositoryProvider).deleteCard(card.id);
      if (!context.mounted) return;
      showMihuuToast(
        context,
        isEn
            ? 'Card "${card.name}" deleted.'
            : 'Kartu "${card.name}" dihapus.',
      );
    } on CardFailure catch (e) {
      if (!context.mounted) return;
      showMihuuToast(context, e.message);
    }
  }
}

class _WalletHeroSummaryCard extends StatelessWidget {
  const _WalletHeroSummaryCard({
    required this.summaries,
    required this.totalBalance,
    required this.hiddenCount,
    required this.hiddenBalance,
    required this.balanceHidden,
    required this.isEn,
    required this.onTogglePrivacy,
    required this.onTransfer,
    required this.onReconcile,
  });

  final List<CardBalanceSummary> summaries;
  final int totalBalance;
  final int hiddenCount;
  final int hiddenBalance;
  final bool balanceHidden;
  final bool isEn;
  final VoidCallback onTogglePrivacy;
  final VoidCallback onTransfer;
  final VoidCallback onReconcile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final positiveVisible = summaries
        .where(
          (s) => !s.card.isHidden && !s.card.isPaylater && s.currentBalance > 0,
        )
        .toList()
      ..sort((a, b) => b.currentBalance.compareTo(a.currentBalance));
    final totalPositiveVisible = positiveVisible.fold<int>(
      0,
      (sum, s) => sum + s.currentBalance,
    );
    final showAllocationBar =
        !balanceHidden && positiveVisible.length >= 2 && totalPositiveVisible > 0;
    final legendItems = positiveVisible.take(3).toList();
    final extraLegendCount = positiveVisible.length - legendItems.length;

    final isNegative = totalBalance < 0 && !balanceHidden;
    final tint = isNegative ? ds.expenseColor : theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  Color.alphaBlend(
                    tint.withValues(alpha: 0.14),
                    theme.colorScheme.surfaceContainerHigh,
                  ),
                  theme.colorScheme.surfaceContainer,
                ]
              : [
                  Colors.white,
                  Color.alphaBlend(
                    tint.withValues(alpha: 0.055),
                    theme.colorScheme.surfaceContainerLow,
                  ),
                ],
        ),
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(
            alpha: isDark ? 0.12 : 0.07,
          ),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -42,
            right: -36,
            child: IgnorePointer(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      tint.withValues(alpha: isDark ? 0.20 : 0.12),
                      tint.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: tint.withValues(alpha: isDark ? 0.22 : 0.10),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        LucideIcons.wallet,
                        size: 14,
                        color: tint,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        isEn ? 'Total Main Balance' : 'Total Saldo Utama',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                    MihuuIconButton(
                      icon: balanceHidden ? LucideIcons.eyeOff : LucideIcons.eye,
                      tooltip: balanceHidden
                          ? (isEn ? 'Show balance' : 'Tampilkan saldo')
                          : (isEn ? 'Hide balance' : 'Sembunyikan saldo'),
                      size: 34,
                      iconSize: 16,
                      bordered: true,
                      backgroundColor:
                          theme.colorScheme.surface.withValues(alpha: 0.7),
                      color: theme.colorScheme.onSurfaceVariant,
                      onPressed: onTogglePrivacy,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SafeCurrencyText(
                  balanceHidden
                      ? _maskedAmount
                      : CurrencyFormatter.format(totalBalance),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 32,
                    height: 1.08,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.1,
                    color: isNegative
                        ? ds.expenseColor
                        : theme.colorScheme.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(
                      alpha: isDark ? 0.08 : 0.045,
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.shieldCheck,
                        size: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          isEn
                              ? (hiddenCount > 0
                                  ? '${summaries.length} wallets · $hiddenCount hidden excluded'
                                  : '${summaries.length} active wallets saved offline')
                              : (hiddenCount > 0
                                  ? '${summaries.length} dompet · $hiddenCount tersembunyi tidak dihitung'
                                  : '${summaries.length} dompet aktif tersimpan offline'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (hiddenCount > 0) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.eyeOff,
                          size: 12,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            isEn
                                ? 'Hidden stash: ${balanceHidden ? _maskedAmount : CurrencyFormatter.format(hiddenBalance)}'
                                : 'Saldo tersembunyi: ${balanceHidden ? _maskedAmount : CurrencyFormatter.format(hiddenBalance)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (showAllocationBar) ...[
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      height: 6,
                      child: Row(
                        children: [
                          for (var i = 0; i < positiveVisible.length; i++) ...[
                            if (i > 0) const SizedBox(width: 2),
                            Expanded(
                              flex: positiveVisible[i].currentBalance,
                              child: ColoredBox(
                                color: Color(positiveVisible[i].card.colorHex),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      for (final item in legendItems)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: Color(item.card.colorHex),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              item.card.name,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      if (extraLegendCount > 0)
                        Text(
                          '+$extraLegendCount',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
                Container(
                  height: 1,
                  color: theme.colorScheme.onSurface.withValues(
                    alpha: isDark ? 0.08 : 0.055,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: MihuuButton(
                        label: 'Transfer',
                        icon: LucideIcons.arrowLeftRight,
                        variant: MihuuButtonVariant.primary,
                        height: 44,
                        onPressed: onTransfer,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: MihuuButton(
                        label: isEn ? 'Reconcile' : 'Cek Selisih',
                        icon: LucideIcons.scale,
                        variant: MihuuButtonVariant.secondary,
                        height: 44,
                        onPressed: onReconcile,
                      ),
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
