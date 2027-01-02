import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_error_state.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../providers/transaction_providers.dart';
import '../widgets/category_icon_helper.dart';

class TrashScreen extends ConsumerStatefulWidget {
  const TrashScreen({super.key});

  @override
  ConsumerState<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends ConsumerState<TrashScreen> {
  final Set<int> _selectedIds = <int>{};
  bool _isBatchBusy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(transactionRepositoryProvider).purgeExpiredTrash();
    });
  }

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _toggleSelectAll(List<TransactionEntity> items) {
    setState(() {
      if (_selectedIds.length == items.length) {
        _selectedIds.clear();
      } else {
        _selectedIds
          ..clear()
          ..addAll(items.map((e) => e.id));
      }
    });
  }

  void _clearSelection() {
    setState(_selectedIds.clear);
  }

  @override
  Widget build(BuildContext context) {
    final trashAsync = ref.watch(trashTransactionsProvider);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final dateFormat = DateFormat('d MMM yyyy, HH:mm', language.localeCode);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    final activeItems = trashAsync.asData?.value ?? const <TransactionEntity>[];
    final validSelectedIds = activeItems
        .where((e) => _selectedIds.contains(e.id))
        .map((e) => e.id)
        .toList();
    final isSelectionActive = validSelectedIds.isNotEmpty;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isSelectionActive
                ? (language.isEnglish
                    ? '${validSelectedIds.length} selected'
                    : '${validSelectedIds.length} dipilih')
                : s.trashHeaderTitle,
            subtitle: isSelectionActive
                ? (language.isEnglish
                    ? 'Tap items to toggle selection'
                    : 'Ketuk item untuk ubah pilihan')
                : s.trashHeaderSubtitle,
            showBack: true,
          ),
          Expanded(
            child: trashAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (error, stackTrace) => MihuuErrorState(
                message: s.trashLoadError,
                error: error,
                stackTrace: stackTrace,
                contextLabel: 'while loading trash transactions',
                onRetry: () => ref.invalidate(trashTransactionsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: MihuuSurfaceCard(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 34,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              LucideIcons.trash2,
                              size: 28,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            s.trashEmptyTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.trashEmptySubtitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final allSelected = validSelectedIds.length == items.length;

                return ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    4,
                    16,
                    isSelectionActive ? 110 : 36,
                  ),
                  itemCount: items.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: MihuuSurfaceCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelectionActive
                                    ? LucideIcons.listChecks
                                    : LucideIcons.info,
                                size: 17,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  isSelectionActive
                                      ? (language.isEnglish
                                          ? '${validSelectedIds.length} of ${items.length} selected'
                                          : '${validSelectedIds.length} dari ${items.length} dipilih')
                                      : s.trashCountNotice(items.length),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (isSelectionActive) ...[
                                GestureDetector(
                                  onTap: () => _toggleSelectAll(items),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    child: Text(
                                      allSelected
                                          ? (language.isEnglish
                                              ? 'Clear'
                                              : 'Batal')
                                          : (language.isEnglish
                                              ? 'Select all'
                                              : 'Pilih semua'),
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                if (!allSelected) ...[
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: _clearSelection,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 2,
                                      ),
                                      child: Text(
                                        language.isEnglish ? 'Cancel' : 'Batal',
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ] else
                                GestureDetector(
                                  onTap: () => _toggleSelectAll(items),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    child: Text(
                                      language.isEnglish ? 'Select' : 'Pilih',
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    }

                    final tx = items[index - 1];
                    final isIncome = tx.type == TransactionKind.income;
                    final deletedAt = tx.deletedAt?.toLocal() ?? DateTime.now();
                    final daysLeft =
                        (30 - DateTime.now().difference(deletedAt).inDays)
                            .clamp(0, 30);
                    final badgeColor = tx.categoryColorHex != null
                        ? Color(tx.categoryColorHex!)
                        : (isIncome ? ds.incomeSurface : ds.expenseSurface);
                    final isSelected = _selectedIds.contains(tx.id);

                    return GestureDetector(
                      onTap: isSelectionActive
                          ? () => _toggleSelection(tx.id)
                          : null,
                      onLongPress: () => _toggleSelection(tx.id),
                      child: MihuuSurfaceCard(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (isSelectionActive) ...[
                                  Icon(
                                    isSelected
                                        ? LucideIcons.circleCheck
                                        : LucideIcons.circle,
                                    size: 20,
                                    color: isSelected
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.outline,
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: badgeColor.withValues(alpha: 0.34),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    categoryIconFromKey(tx.categoryIconKey),
                                    size: 18,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tx.title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        s.trashDeletedMeta(
                                          dateFormat.format(deletedAt),
                                          daysLeft,
                                        ),
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.formatSigned(
                                    tx.amount,
                                    isIncome: isIncome,
                                  ),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: isIncome
                                        ? ds.incomeColor
                                        : ds.expenseColor,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (!isSelectionActive) ...[
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: MihuuButton(
                                      label: s.restore,
                                      icon: LucideIcons.rotateCcw,
                                      variant: MihuuButtonVariant.soft,
                                      height: 38,
                                      onPressed: () => _restore(tx, s),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  MihuuButton(
                                    label: s.deletePermanently,
                                    icon: LucideIcons.trash2,
                                    variant: MihuuButtonVariant.secondary,
                                    height: 38,
                                    onPressed: () => _deletePermanently(tx, s),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          if (isSelectionActive)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: MihuuSurfaceCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: MihuuButton(
                          label: language.isEnglish
                              ? 'Restore (${validSelectedIds.length})'
                              : 'Pulihkan (${validSelectedIds.length})',
                          icon: LucideIcons.rotateCcw,
                          variant: MihuuButtonVariant.soft,
                          height: 42,
                          onPressed: _isBatchBusy
                              ? null
                              : () => _batchRestore(
                                    validSelectedIds,
                                    language.isEnglish,
                                  ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: MihuuButton(
                          label: language.isEnglish
                              ? 'Delete (${validSelectedIds.length})'
                              : 'Hapus (${validSelectedIds.length})',
                          icon: LucideIcons.trash2,
                          variant: MihuuButtonVariant.secondary,
                          height: 42,
                          onPressed: _isBatchBusy
                              ? null
                              : () => _batchDeletePermanently(
                                    validSelectedIds,
                                    language.isEnglish,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _batchRestore(List<int> ids, bool isEnglish) async {
    setState(() => _isBatchBusy = true);
    try {
      final repo = ref.read(transactionRepositoryProvider);
      for (final id in ids) {
        await repo.restoreTransaction(id);
      }
      if (!mounted) return;
      _clearSelection();
      showMihuuToast(
        context,
        isEnglish
            ? '${ids.length} transactions restored'
            : '${ids.length} transaksi dipulihkan',
      );
    } finally {
      if (mounted) setState(() => _isBatchBusy = false);
    }
  }

  Future<void> _batchDeletePermanently(List<int> ids, bool isEnglish) async {
    final confirmed = await showMihuuConfirmDialog(
      context,
      title: isEnglish
          ? 'Delete ${ids.length} transactions?'
          : 'Hapus ${ids.length} transaksi?',
      message: isEnglish
          ? 'Selected transactions will be permanently deleted and cannot be restored.'
          : 'Transaksi yang dipilih akan dihapus permanen dan tidak bisa dipulihkan lagi.',
    );
    if (!confirmed || !mounted) return;

    setState(() => _isBatchBusy = true);
    try {
      final repo = ref.read(transactionRepositoryProvider);
      for (final id in ids) {
        try {
          await repo.permanentlyDeleteTransaction(id);
        } on Exception catch (_) {
          // Sibling leg of a transfer/PayLater pair may already have been
          // hard-deleted when the first leg was purged in this batch.
        }
      }
      if (!mounted) return;
      _clearSelection();
      showMihuuToast(
        context,
        isEnglish
            ? '${ids.length} transactions deleted permanently'
            : '${ids.length} transaksi dihapus permanen',
      );
    } finally {
      if (mounted) setState(() => _isBatchBusy = false);
    }
  }

  Future<void> _restore(TransactionEntity tx, AppStrings s) async {
    await ref.read(transactionRepositoryProvider).restoreTransaction(tx.id);
    if (mounted) {
      showMihuuToast(context, s.restoredToast(tx.title));
    }
  }

  Future<void> _deletePermanently(TransactionEntity tx, AppStrings s) async {
    final confirmed = await showMihuuConfirmDialog(
      context,
      title: s.deletePermanentlyTitle,
      message: s.deletePermanentlyMessage(tx.title),
    );
    if (!confirmed || !mounted) return;
    await ref
        .read(transactionRepositoryProvider)
        .permanentlyDeleteTransaction(tx.id);
    if (mounted) {
      showMihuuToast(context, s.deletedPermanentlyToast(tx.title));
    }
  }
}
