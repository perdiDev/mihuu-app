import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../transactions/presentation/widgets/transaction_form_sheet.dart';
import '../../domain/entities/quick_draft_entity.dart';
import '../providers/quick_inbox_provider.dart';

class QuickInboxScreen extends ConsumerStatefulWidget {
  const QuickInboxScreen({super.key, this.isShellTab = false});

  final bool isShellTab;

  @override
  ConsumerState<QuickInboxScreen> createState() => _QuickInboxScreenState();
}

class _QuickInboxScreenState extends ConsumerState<QuickInboxScreen> {
  static final _timeFormat = DateFormat('d MMM • HH:mm', 'id_ID');
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _addQuickDraft() async {
    final digits = _amountCtrl.text.replaceAll(RegExp(r'\D'), '');
    final amount = int.tryParse(digits) ?? 0;
    if (amount <= 0) {
      setState(() => _error = 'Isi nominal dulu ya (angka bulat Rupiah).');
      return;
    }
    setState(() => _error = null);
    final draft = await ref.read(quickInboxProvider.notifier).addDraft(
          amount: amount,
          note: _noteCtrl.text,
        );
    HapticFeedback.lightImpact();
    _amountCtrl.clear();
    _noteCtrl.clear();
    if (!mounted) return;
    showMihuuToast(
      context,
      'Draf ${CurrencyFormatter.format(draft.amount)} masuk antrean!',
      actionLabel: 'Batalkan',
      onAction: () => ref.read(quickInboxProvider.notifier).removeDraft(draft.id),
    );
  }

  Future<void> _triageDraft(QuickDraftEntity draft) async {
    await showTransactionFormSheet(
      context,
      initialTitle: draft.note,
      initialAmount: draft.amount,
      initialOccurredAt: draft.createdAtUtc.toLocal(),
      initialNote: 'Dari Antrean Draf Cepat',
    );
    if (!mounted) return;
    final remove = await showMihuuConfirmDialog(
      context,
      title: 'Sudah selesai dirapikan?',
      message: 'Hapus draf ${CurrencyFormatter.format(draft.amount)} dari antrean?',
      confirmLabel: 'Hapus Draf',
      cancelLabel: 'Simpan Dulu',
    );
    if (remove) {
      await ref.read(quickInboxProvider.notifier).removeDraft(draft.id);
      if (mounted) {
        showMihuuToast(
          context,
          'Draf dihapus dari antrean.',
          actionLabel: 'Batalkan',
          onAction: () =>
              ref.read(quickInboxProvider.notifier).restoreDraft(draft),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final drafts = ref.watch(quickInboxProvider);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final totalDraftAmount =
        drafts.fold<int>(0, (sum, item) => sum + item.amount);

    final bottomPadding = widget.isShellTab
        ? MihuuBottomNav.visualHeight +
            MediaQuery.viewPaddingOf(context).bottom +
            24
        : 36.0;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: 'Antrean Draf Cepat',
            subtitle: 'Catat kilat di kasir, rapikan nanti malam',
            showBack: !widget.isShellTab,
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 4, 16, bottomPadding),
              children: [
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Tambah Draf 2 Detik',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      MihuuTextField(
                        controller: _amountCtrl,
                        label: 'Nominal (Rp)',
                        hint: 'Mis. 25000',
                        textCapitalization: TextCapitalization.none,
                      ),
                      const SizedBox(height: 10),
                      MihuuTextField(
                        controller: _noteCtrl,
                        label: 'Catatan singkat (opsional)',
                        hint: 'Mis. Kopi susu, minimarket',
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: ds.expenseColor,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      MihuuButton(
                        label: 'Masukkan ke Antrean',
                        icon: LucideIcons.zap,
                        expand: true,
                        onPressed: _addQuickDraft,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        drafts.isEmpty
                            ? 'Antrean Kosong'
                            : '${drafts.length} Draf • ${CurrencyFormatter.format(totalDraftAmount)}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (drafts.isNotEmpty)
                      MihuuPressable(
                        onTap: () async {
                          final backup = List<QuickDraftEntity>.from(drafts);
                          await ref.read(quickInboxProvider.notifier).clearAll();
                          if (context.mounted) {
                            showMihuuToast(
                              context,
                              'Semua draf dibersihkan.',
                              actionLabel: 'Batalkan',
                              onAction: () async {
                                for (final d in backup) {
                                  await ref
                                      .read(quickInboxProvider.notifier)
                                      .restoreDraft(d);
                                }
                              },
                            );
                          }
                        },
                        child: Text(
                          'Kosongkan',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: ds.expenseColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (drafts.isEmpty)
                  MihuuSurfaceCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(
                          LucideIcons.inbox,
                          size: 32,
                          color: theme.colorScheme.primary
                              .withValues(alpha: 0.7),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Semua draf sudah rapi!',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Saat buru-buru di kasir, cukup ketik nominal di atas lalu pilih kategori & dompet nanti.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (final draft in drafts) ...[
                    MihuuSurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              LucideIcons.clock,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  CurrencyFormatter.format(draft.amount),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  draft.note != null
                                      ? '${draft.note} • ${_timeFormat.format(draft.createdAtUtc.toLocal())}'
                                      : _timeFormat
                                          .format(draft.createdAtUtc.toLocal()),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          MihuuButton(
                            label: 'Rapikan',
                            variant: MihuuButtonVariant.soft,
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            onPressed: () => _triageDraft(draft),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
