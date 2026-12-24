import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/domain/entities/card_entity.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/cash_denomination.dart';

class CashCounterScreen extends ConsumerStatefulWidget {
  const CashCounterScreen({super.key});

  @override
  ConsumerState<CashCounterScreen> createState() => _CashCounterScreenState();
}

class _CashCounterScreenState extends ConsumerState<CashCounterScreen> {
  final Map<int, int> _counts = {};
  int? _selectedCardId;
  bool _syncing = false;

  int get _total => CashDenomination.computeTotal(_counts);
  int get _pieceCount => CashDenomination.computePieceCount(_counts);

  void _adjust(int denomValue, int delta) {
    final next = ((_counts[denomValue] ?? 0) + delta).clamp(0, 999);
    HapticFeedback.selectionClick();
    setState(() {
      if (next == 0) {
        _counts.remove(denomValue);
      } else {
        _counts[denomValue] = next;
      }
    });
  }

  void _resetAll() {
    setState(_counts.clear);
  }

  Future<void> _syncToWallet(
    List<CardBalanceSummary> summaries,
    bool isEn,
  ) async {
    if (_syncing || summaries.isEmpty) return;
    final target = summaries.firstWhere(
      (s) => s.card.id == _selectedCardId,
      orElse: () => summaries.firstWhere(
        (s) => s.card.kind == CardType.cash,
        orElse: () => summaries.first,
      ),
    );

    final diff = _total - target.currentBalance;
    final ok = await showMihuuConfirmDialog(
      context,
      title: isEn
          ? 'Sync to "${target.card.name}"?'
          : 'Sinkronkan ke "${target.card.name}"?',
      message: isEn
          ? '"${target.card.name}" balance will be adjusted from ${CurrencyFormatter.format(target.currentBalance)} to ${CurrencyFormatter.format(_total)} (${diff >= 0 ? '+' : ''}${CurrencyFormatter.format(diff)}).'
          : 'Saldo "${target.card.name}" akan disesuaikan dari ${CurrencyFormatter.format(target.currentBalance)} menjadi ${CurrencyFormatter.format(_total)} (${diff >= 0 ? '+' : ''}${CurrencyFormatter.format(diff)}).',
    );
    if (!ok || !mounted) return;

    setState(() => _syncing = true);
    try {
      final newInitial = target.card.initialBalance + diff;
      await ref.read(cardRepositoryProvider).updateCard(
            id: target.card.id,
            name: target.card.name,
            kind: target.card.kind,
            initialBalance: newInitial,
            colorHex: target.card.colorHex,
            iconKey: target.card.iconKey,
            isHidden: target.card.isHidden,
          );
      if (mounted) {
        showMihuuToast(
          context,
          isEn
              ? 'Wallet "${target.card.name}" synced to ${CurrencyFormatter.format(_total)}!'
              : 'Dompet "${target.card.name}" disinkronkan ke ${CurrencyFormatter.format(_total)}!',
        );
      }
    } on Exception catch (_) {
      if (mounted) {
        showMihuuToast(
          context,
          isEn
              ? 'Failed to sync wallet balance.'
              : 'Gagal menyinkronkan saldo dompet.',
        );
      }
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final summariesAsync = ref.watch(cardBalanceSummariesProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEn ? 'Physical Cash Counter' : 'Hitung Uang Fisik',
            subtitle: isEn
                ? 'Tap bills & coins inside your wallet'
                : 'Ketuk jumlah lembar & koin di dompetmu',
            showBack: true,
            trailing: _pieceCount > 0
                ? MihuuIconButton(
                    icon: LucideIcons.rotateCcw,
                    tooltip: isEn ? 'Reset' : 'Reset',
                    size: 38,
                    iconSize: 18,
                    onPressed: _resetAll,
                  )
                : null,
          ),
          MihuuSurfaceCard(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      isEn ? 'Total Physical Cash' : 'Total Uang Fisik',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      isEn
                          ? '$_pieceCount bills/coins'
                          : '$_pieceCount lembar/koin',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  CurrencyFormatter.format(_total),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: ds.incomeColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  CashDenomination.formatBreakdownSummary(_counts, isEn: isEn),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: CashDenomination.rupiahDenominations.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final denom = CashDenomination.rupiahDenominations[index];
                final qty = _counts[denom.value] ?? 0;
                final subtotal = denom.value * qty;

                return MihuuSurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: (denom.isCoin
                                  ? ds.incomeColor
                                  : theme.colorScheme.primary)
                              .withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(denom.isCoin ? 999 : 10),
                        ),
                        child: Icon(
                          denom.isCoin
                              ? LucideIcons.coins
                              : LucideIcons.banknote,
                          size: 18,
                          color: denom.isCoin
                              ? ds.incomeColor
                              : theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              denom.label,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            Text(
                              qty > 0
                                  ? CurrencyFormatter.format(subtotal)
                                  : (isEn
                                      ? (denom.isCoin ? 'Coin' : 'Banknote')
                                      : (denom.isCoin ? 'Koin' : 'Uang kertas')),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: qty > 0
                                    ? ds.incomeColor
                                    : theme.colorScheme.onSurfaceVariant,
                                fontWeight: qty > 0
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      MihuuIconButton(
                        icon: LucideIcons.minus,
                        tooltip: isEn ? 'Decrease' : 'Kurangi',
                        size: 34,
                        iconSize: 16,
                        onPressed:
                            qty > 0 ? () => _adjust(denom.value, -1) : null,
                      ),
                      SizedBox(
                        width: 36,
                        child: Text(
                          '$qty',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      MihuuIconButton(
                        icon: LucideIcons.plus,
                        tooltip: isEn ? 'Increase' : 'Tambah',
                        size: 34,
                        iconSize: 16,
                        color: theme.colorScheme.primary,
                        onPressed: () => _adjust(denom.value, 1),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          summariesAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (summaries) {
              if (summaries.isEmpty) return const SizedBox.shrink();
              final activeId = _selectedCardId ??
                  summaries
                      .firstWhere(
                        (s) => s.card.kind == CardType.cash,
                        orElse: () => summaries.first,
                      )
                      .card
                      .id;

              return SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: summaries.map((s) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: MihuuChip(
                                label: s.card.name,
                                selected: s.card.id == activeId,
                                onTap: () => setState(
                                  () => _selectedCardId = s.card.id,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      MihuuButton(
                        label: _syncing
                            ? (isEn ? 'Syncing...' : 'Menyinkronkan...')
                            : (isEn ? 'Sync to Wallet' : 'Sinkronkan ke Dompet'),
                        icon: LucideIcons.refreshCw,
                        expand: true,
                        onPressed: _syncing
                            ? null
                            : () => _syncToWallet(summaries, isEn),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
