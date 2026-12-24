import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/safe_currency_text.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/repositories/card_repository.dart';
import '../providers/card_providers.dart';
import '../widgets/card_form_sheet.dart';
import '../widgets/card_visual_tile.dart';
import '../widgets/wallet_transfer_sheet.dart';

class CardsScreen extends ConsumerWidget {
  const CardsScreen({super.key, this.isShellTab = false});

  final bool isShellTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summariesAsync = ref.watch(cardBalanceSummariesProvider);
    final compute = ref.watch(computeCardBalancesUseCaseProvider);
    final theme = Theme.of(context);
    final bottomPadding = isShellTab
        ? MihuuBottomNav.visualHeight + MediaQuery.viewPaddingOf(context).bottom + 4
        : MediaQuery.viewPaddingOf(context).bottom + 24;

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(right: 4, bottom: isShellTab ? bottomPadding : bottomPadding - 8),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: 'Tambah Kartu',
          onPressed: () => showCardFormSheet(context),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: 'Kartu & Dompet',
            subtitle: 'Kelola tabungan, cash, dan rekeningmu',
            showBack: !isShellTab,
            trailing: MihuuButton(
              label: 'Transfer',
              icon: LucideIcons.arrowLeftRight,
              variant: MihuuButtonVariant.soft,
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              onPressed: () => showWalletTransferSheet(context),
            ),
          ),
          Expanded(
            child: summariesAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Maaf, daftar kartu belum bisa dimuat. Coba lagi nanti ya.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              data: (summaries) {
                final totalBalance = compute.totalBalanceOf(summaries);
                final hiddenCount = compute.hiddenCountOf(summaries);

                return ListView(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, bottomPadding + 76),
                  children: [
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Saldo Utama',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SafeCurrencyText(
                            CurrencyFormatter.format(totalBalance),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.9,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            hiddenCount > 0
                                ? '${summaries.length} kartu · $hiddenCount dompet tersembunyi tidak dihitung'
                                : '${summaries.length} kartu aktif tersimpan offline',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (final summary in summaries) ...[
                      CardVisualTile(
                        summary: summary,
                        onTap: () =>
                            showCardFormSheet(context, existing: summary.card),
                        onDelete: () =>
                            _confirmDelete(context, ref, summary.card),
                      ),
                      const SizedBox(height: 10),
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

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    CardEntity card,
  ) async {
    final confirmed = await showMihuuConfirmDialog(
      context,
      title: 'Hapus kartu?',
      message: 'Kartu "${card.name}" akan dihapus dari Mihuu.',
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(cardRepositoryProvider).deleteCard(card.id);
      if (!context.mounted) return;
      showMihuuToast(context, 'Kartu "${card.name}" dihapus.');
    } on CardFailure catch (e) {
      if (!context.mounted) return;
      showMihuuToast(context, e.message);
    }
  }
}
