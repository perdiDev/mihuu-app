import 'package:flutter/services.dart';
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
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _addQuickDraft(bool isEn) async {
    final digits = _amountCtrl.text.replaceAll(RegExp(r'\D'), '');
    final amount = int.tryParse(digits) ?? 0;
    if (amount <= 0) {
      setState(
        () => _error = isEn
            ? 'Enter an amount first (whole Rupiah).'
            : 'Isi nominal dulu ya (angka bulat Rupiah).',
      );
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
      isEn
          ? 'Draft ${CurrencyFormatter.format(draft.amount)} added to queue!'
          : 'Draf ${CurrencyFormatter.format(draft.amount)} masuk antrean!',
      actionLabel: isEn ? 'Undo' : 'Batalkan',
      onAction: () => ref.read(quickInboxProvider.notifier).removeDraft(draft.id),
    );
  }

  Future<void> _triageDraft(QuickDraftEntity draft, bool isEn) async {
    final saved = await showTransactionFormSheet(
      context,
      initialTitle: draft.note,
      initialAmount: draft.amount,
      initialOccurredAt: draft.createdAtUtc.toLocal(),
      initialNote: isEn ? 'From Quick Draft Queue' : 'Dari Antrean Draf Cepat',
      initialImagePath: draft.imagePath,
    );
    if (saved != true || !mounted) return;
    final remove = await showMihuuConfirmDialog(
      context,
      title: isEn ? 'All tidied up?' : 'Sudah selesai dirapikan?',
      message: isEn
          ? 'Remove draft ${CurrencyFormatter.format(draft.amount)} from queue?'
          : 'Hapus draf ${CurrencyFormatter.format(draft.amount)} dari antrean?',
      confirmLabel: isEn ? 'Delete Draft' : 'Hapus Draf',
      cancelLabel: isEn ? 'Keep for Now' : 'Simpan Dulu',
    );
    if (remove) {
      await ref.read(quickInboxProvider.notifier).removeDraft(draft.id);
      if (mounted) {
        showMihuuToast(
          context,
          isEn ? 'Draft removed from queue.' : 'Draf dihapus dari antrean.',
          actionLabel: isEn ? 'Undo' : 'Batalkan',
          onAction: () =>
              ref.read(quickInboxProvider.notifier).restoreDraft(draft),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final timeFormat = DateFormat('d MMM • HH:mm', isEn ? 'en_US' : 'id_ID');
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
            title: isEn ? 'Quick Draft Queue' : 'Antrean Draf Cepat',
            subtitle: isEn
                ? 'Log fast at checkout, tidy up tonight'
                : 'Catat kilat di kasir, rapikan nanti malam',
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
                        isEn ? 'Add 2-Second Draft' : 'Tambah Draf 2 Detik',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      MihuuTextField(
                        controller: _amountCtrl,
                        label: isEn ? 'Amount (Rp)' : 'Nominal (Rp)',
                        hint: isEn ? 'e.g. 25000' : 'Mis. 25000',
                        textCapitalization: TextCapitalization.none,
                      ),
                      const SizedBox(height: 10),
                      MihuuTextField(
                        controller: _noteCtrl,
                        label: isEn
                            ? 'Short note (optional)'
                            : 'Catatan singkat (opsional)',
                        hint: isEn
                            ? 'e.g. Iced coffee, minimarket'
                            : 'Mis. Kopi susu, minimarket',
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
                        label: isEn ? 'Add to Queue' : 'Masukkan ke Antrean',
                        icon: LucideIcons.zap,
                        expand: true,
                        onPressed: () => _addQuickDraft(isEn),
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
                            ? (isEn ? 'Queue Empty' : 'Antrean Kosong')
                            : (isEn
                                ? '${drafts.length} Drafts • ${CurrencyFormatter.format(totalDraftAmount)}'
                                : '${drafts.length} Draf • ${CurrencyFormatter.format(totalDraftAmount)}'),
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
                              isEn
                                  ? 'All drafts cleared.'
                                  : 'Semua draf dibersihkan.',
                              actionLabel: isEn ? 'Undo' : 'Batalkan',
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
                          isEn ? 'Clear All' : 'Kosongkan',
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
                          isEn
                              ? 'All drafts are tidy!'
                              : 'Semua draf sudah rapi!',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isEn
                              ? 'In a rush at checkout? Just enter the amount above and pick the category & wallet later.'
                              : 'Saat buru-buru di kasir, cukup ketik nominal di atas lalu pilih kategori & dompet nanti.',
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
                                      ? '${draft.note} • ${timeFormat.format(draft.createdAtUtc.toLocal())}'
                                      : timeFormat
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
                            label: isEn ? 'Tidy Up' : 'Rapikan',
                            variant: MihuuButtonVariant.soft,
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            onPressed: () => _triageDraft(draft, isEn),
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
