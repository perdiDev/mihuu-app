import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/router/bottom_nav_config.dart';
import '../../../../core/router/bottom_nav_visibility_provider.dart';
import '../../../../core/router/shell_retap_provider.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/fast_date_scrubber.dart';
import '../../../../core/widgets/gentle_coach_mark.dart';
import '../../../../core/widgets/jump_to_today_pill.dart';
import '../../../../core/widgets/mihuu_empty_state.dart';
import '../../../../core/widgets/mihuu_error_state.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/month_year_grid_picker.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/transaction_filter.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/usecases/outlier_detector.dart';
import '../providers/transaction_providers.dart';
import '../widgets/transaction_filter_sheet.dart';
import '../widgets/transaction_detail_sheet.dart';
import '../widgets/transaction_form_sheet.dart';
import '../widgets/transaction_list_tile.dart';

class TransactionsHistoryScreen extends ConsumerStatefulWidget {
  const TransactionsHistoryScreen({super.key, this.isShellTab = false});

  final bool isShellTab;

  @override
  ConsumerState<TransactionsHistoryScreen> createState() =>
      _TransactionsHistoryScreenState();
}

class _TransactionsHistoryScreenState
    extends ConsumerState<TransactionsHistoryScreen> {
  AppStrings get _s => AppStrings.of(
        ref.read(userProfileProvider.select((p) => p.language)),
      );

  late final TextEditingController _searchController;
  late final ScrollController _scrollController;
  final Set<int> _selectedIds = <int>{};
  bool _isSearchExpanded = false;
  bool get _isSelectionMode => _selectedIds.isNotEmpty;

  @override
  void initState() {
    super.initState();
    final savedFilter = ref.read(historyFilterProvider);
    final savedOffset =
        widget.isShellTab ? ref.read(historyScrollOffsetProvider) : 0.0;
    _isSearchExpanded = savedFilter.query.isNotEmpty;
    _searchController = TextEditingController(text: savedFilter.query);
    _scrollController = ScrollController(initialScrollOffset: savedOffset);
    if (widget.isShellTab) {
      _scrollController.addListener(_handleScrollOffset);
    }
  }

  void _handleScrollOffset() {
    if (!_scrollController.hasClients) return;
    ref.read(historyScrollOffsetProvider.notifier).update(
      _scrollController.offset,
    );
  }

  TransactionFilter get _filter => ref.read(historyFilterProvider);

  void _updateFilter(TransactionFilter next) {
    ref.read(historyFilterProvider.notifier).setFilter(next);
  }

  @override
  void dispose() {
    if (widget.isShellTab) {
      _scrollController.removeListener(_handleScrollOffset);
    }
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  void _toggleSelection(int txId) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedIds.contains(txId)) {
        _selectedIds.remove(txId);
      } else {
        _selectedIds.add(txId);
      }
    });
  }

  void _clearSelection() {
    setState(_selectedIds.clear);
  }

  /// Computes the integer-safe sum of selected transactions' amounts and net.
  String _selectionSumSubtitle(
    List<TransactionEntity> allTransactions, {
    required bool hideAmount,
  }) {
    final selected =
        allTransactions.where((tx) => _selectedIds.contains(tx.id));
    var totalIncome = 0;
    var totalExpense = 0;
    for (final tx in selected) {
      if (tx.type == TransactionKind.income) {
        if (!tx.nature.countsAsIncome) continue;
        totalIncome += tx.amount;
      } else {
        if (!tx.nature.countsAsSpending) continue;
        totalExpense += tx.amount;
      }
    }
    if (hideAmount) return 'Total Rp ••••';
    if (totalIncome > 0 && totalExpense > 0) {
      return _s.txSelectionSummaryInOut(
        CurrencyFormatter.format(totalIncome),
        CurrencyFormatter.format(totalExpense),
      );
    }
    final total = totalExpense > 0 ? totalExpense : totalIncome;
    return 'Total ${CurrencyFormatter.format(total)}';
  }

  Future<void> _togglePin(TransactionEntity tx) async {
    final repo = ref.read(transactionRepositoryProvider);
    final nextPinned = !tx.isPinned;
    try {
      await repo.setPinned(tx.id, isPinned: nextPinned);
      if (!mounted) return;
      HapticFeedback.lightImpact();
      showMihuuToast(
        context,
        nextPinned
            ? _s.txPinnedToast(tx.title)
            : _s.txUnpinnedToast(tx.title),
      );
    } on TransactionFailure catch (e) {
      if (!mounted) return;
      showMihuuToast(context, e.message);
    }
  }

  Future<void> _batchDelete(List<TransactionEntity> allTransactions) async {
    final ids = List<int>.from(_selectedIds);
    final confirmed = await showMihuuConfirmDialog(
      context,
      title: _s.txBatchDeleteTitle(ids.length),
      message: _s.txBatchDeleteMessage,
      confirmLabel: _s.txMove,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final repo = ref.read(transactionRepositoryProvider);
    final deletedIds = <int>[];
    final seenTransferGroups = <String>{};
    final txById = {for (final tx in allTransactions) tx.id: tx};
    try {
      for (final id in ids) {
        final tx = txById[id];
        final groupId = tx?.transferGroupId;
        if (groupId != null && groupId.isNotEmpty) {
          if (!seenTransferGroups.add(groupId)) continue;
        }
        await repo.deleteTransaction(id);
        deletedIds.add(id);
      }
    } on Exception catch (_) {
      if (!mounted) return;
      showMihuuToast(context, 'Gagal menghapus beberapa transaksi. Coba lagi.');
      return;
    }
    _clearSelection();
    if (!mounted) return;
    showMihuuToast(
      context,
      _s.txBatchMovedToast(ids.length),
      actionLabel: _s.txUndo,
      onAction: () async {
        try {
          for (final id in deletedIds) {
            await repo.restoreTransaction(id);
          }
        } on Exception catch (_) {
          if (mounted) {
            showMihuuToast(context, 'Gagal memulihkan transaksi.');
          }
        }
      },
    );
  }

  Future<void> _batchChangeCategory(
    List<TransactionEntity> allTransactions,
  ) async {
    final selected = allTransactions
        .where((tx) => _selectedIds.contains(tx.id))
        .toList(growable: false);
    if (selected.isEmpty) return;
    final editable = selected
        .where((tx) => !tx.isSystemLocked)
        .toList(growable: false);
    if (editable.isEmpty) {
      showMihuuToast(
        context,
        'Transaksi sistem (PayLater/Tabungan/Utang) tidak bisa diubah kategorinya di sini.',
      );
      return;
    }
    final firstType = editable.first.type;
    if (editable.any((tx) => tx.type != firstType)) {
      showMihuuToast(
        context,
        'Pilih transaksi dengan tipe yang sama (pemasukan saja atau pengeluaran saja).',
      );
      return;
    }
    final categories =
        await ref.read(categoriesByTypeProvider(firstType).future);
    if (!mounted) return;
    final picked = await showModalBottomSheet<CategoryEntity>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final ds = MihuuDesignSystem.of(sheetCtx);
        return Container(
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            20 + MediaQuery.viewPaddingOf(sheetCtx).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _s.txBatchCategoryTitle(editable.length),
                style: Theme.of(sheetCtx)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final cat in categories)
                    MihuuChip(
                      label: cat.name,
                      selected: false,
                      onTap: () => Navigator.of(sheetCtx).pop(cat),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (picked == null || !mounted) return;
    final repo = ref.read(transactionRepositoryProvider);
    final updated = <TransactionEntity>[];
    try {
      for (final tx in editable) {
        await repo.updateTransaction(
          id: tx.id,
          title: tx.title,
          amount: tx.amount,
          type: tx.type,
          categoryId: picked.id,
          cardId: tx.cardId,
          occurredAt: tx.occurredAt,
          note: tx.note,
          imagePath: tx.imagePath,
          tag: tx.tag,
          mood: tx.mood,
          splits: tx.splits,
        );
        updated.add(tx);
      }
    } on Exception catch (_) {
      if (!mounted) return;
      showMihuuToast(context, 'Gagal mengubah beberapa transaksi. Coba lagi.');
      return;
    }
    _clearSelection();
    if (!mounted) return;
    showMihuuToast(
      context,
      _s.txBatchCategoryToast(updated.length, picked.name),
      actionLabel: _s.txUndo,
      onAction: () async {
        try {
          for (final tx in updated) {
            await repo.updateTransaction(
              id: tx.id,
              title: tx.title,
              amount: tx.amount,
              type: tx.type,
              categoryId: tx.categoryId,
              cardId: tx.cardId,
              occurredAt: tx.occurredAt,
              note: tx.note,
              imagePath: tx.imagePath,
              tag: tx.tag,
              mood: tx.mood,
              splits: tx.splits,
            );
          }
        } on Exception catch (_) {
          if (mounted) {
            showMihuuToast(context, 'Gagal memulihkan kategori transaksi.');
          }
        }
      },
    );
  }

  Future<void> _batchChangeWallet(
    List<TransactionEntity> allTransactions,
  ) async {
    final selected = allTransactions
        .where((tx) => _selectedIds.contains(tx.id))
        .toList(growable: false);
    if (selected.isEmpty) return;
    final cards = await ref.read(cardsListProvider.future);
    if (!mounted || cards.isEmpty) return;
    final paylaterCardIds = {
      for (final card in cards)
        if (card.isPaylater) card.id,
    };
    final regularCards =
        cards.where((c) => !c.isPaylater).toList(growable: false);
    if (regularCards.isEmpty) return;
    final editable = selected
        .where(
          (tx) =>
              !tx.isSystemLocked &&
              !tx.isTransfer &&
              !paylaterCardIds.contains(tx.cardId),
        )
        .toList(growable: false);
    if (editable.isEmpty) {
      showMihuuToast(
        context,
        'Transaksi transfer, PayLater, atau sistem tidak bisa dipindah dompet secara massal.',
      );
      return;
    }
    final picked = await showModalBottomSheet<int>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final ds = MihuuDesignSystem.of(sheetCtx);
        return Container(
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            20 + MediaQuery.viewPaddingOf(sheetCtx).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _s.txBatchWalletTitle(editable.length),
                style: Theme.of(sheetCtx)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final card in regularCards)
                    MihuuChip(
                      label: card.name,
                      selected: false,
                      onTap: () => Navigator.of(sheetCtx).pop(card.id),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (picked == null || !mounted) return;
    final repo = ref.read(transactionRepositoryProvider);
    var updatedCount = 0;
    try {
      for (final tx in editable) {
        await repo.updateTransaction(
          id: tx.id,
          title: tx.title,
          amount: tx.amount,
          type: tx.type,
          categoryId: tx.categoryId,
          cardId: picked,
          occurredAt: tx.occurredAt,
          note: tx.note,
          imagePath: tx.imagePath,
          tag: tx.tag,
          mood: tx.mood,
          splits: tx.splits,
        );
        updatedCount++;
      }
    } on Exception catch (_) {
      if (!mounted) return;
      showMihuuToast(context, 'Gagal memindahkan dompet beberapa transaksi.');
      return;
    }
    _clearSelection();
    if (!mounted) return;
    showMihuuToast(
      context,
      _s.txBatchWalletToast(updatedCount),
    );
  }

  Future<void> _batchSetTag(List<TransactionEntity> allTransactions) async {
    final selected = allTransactions
        .where((tx) => _selectedIds.contains(tx.id))
        .toList(growable: false);
    if (selected.isEmpty) return;
    final editable = selected
        .where((tx) => !tx.isSystemLocked)
        .toList(growable: false);
    if (editable.isEmpty) {
      showMihuuToast(
        context,
        'Transaksi sistem tidak bisa diberi tag secara massal.',
      );
      return;
    }
    final tag = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BatchTagInputSheet(
        title: _s.txBatchTagTitle(editable.length),
        hint: _s.txTagHint,
        applyLabel: _s.txApplyTag,
      ),
    );
    if (tag == null || tag.isEmpty || !mounted) return;
    final repo = ref.read(transactionRepositoryProvider);
    var updatedCount = 0;
    try {
      for (final tx in editable) {
        await repo.updateTransaction(
          id: tx.id,
          title: tx.title,
          amount: tx.amount,
          type: tx.type,
          categoryId: tx.categoryId,
          cardId: tx.cardId,
          occurredAt: tx.occurredAt,
          note: tx.note,
          imagePath: tx.imagePath,
          tag: tag,
          mood: tx.mood,
          splits: tx.splits,
        );
        updatedCount++;
      }
    } on Exception catch (_) {
      if (!mounted) return;
      showMihuuToast(context, 'Gagal menerapkan tag ke beberapa transaksi.');
      return;
    }
    _clearSelection();
    if (!mounted) return;
    showMihuuToast(
      context,
      _s.txBatchTagToast(tag, updatedCount),
    );
  }

  Future<void> _openFilterSheet() async {
    final result = await showTransactionFilterSheet(
      context,
      initialFilter: _filter,
    );
    if (result != null && mounted) {
      _updateFilter(result);
    }
  }

  void _clearAllFilters() {
    _searchController.clear();
    if (_isSearchExpanded) {
      setState(() => _isSearchExpanded = false);
    }
    ref.read(historyFilterProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final activeFilter = ref.watch(historyFilterProvider);
    if (_searchController.text != activeFilter.query) {
      _searchController.value = TextEditingValue(
        text: activeFilter.query,
        selection: TextSelection.collapsed(offset: activeFilter.query.length),
      );
    }
    final selectedMonth = ref.watch(selectedMonthProvider);
    final hasCustomDateFilter =
        activeFilter.startDate != null || activeFilter.endDate != null;
    final transactionsAsync = hasCustomDateFilter
        ? ref.watch(
            transactionsInRangeProvider(
              start: activeFilter.startDate != null
                  ? DateTime(
                      activeFilter.startDate!.year,
                      activeFilter.startDate!.month,
                      activeFilter.startDate!.day,
                    )
                  : DateTime(2000, 1, 1),
              end: activeFilter.endDate != null
                  ? DateTime(
                      activeFilter.endDate!.year,
                      activeFilter.endDate!.month,
                      activeFilter.endDate!.day + 1,
                    )
                  : DateTime(2100, 1, 1),
            ),
          )
        : ref.watch(
            monthlyTransactionsProvider(
              year: selectedMonth.year,
              month: selectedMonth.month,
            ),
          );
    final yearTxAsync = ref.watch(
      transactionsInRangeProvider(
        start: DateTime(selectedMonth.year - 1, 1, 1),
        end: DateTime(selectedMonth.year + 2, 1, 1),
      ),
    );
    final monthsWithData = <String>{
      for (final tx in yearTxAsync.value ?? const [])
        '${tx.occurredAt.year}-${tx.occurredAt.month.toString().padLeft(2, '0')}',
    };
    final compactDensity = ref.watch(
      userProfileProvider.select((s) => s.compactDensity),
    );
    final balanceHidden = ref.watch(
      userProfileProvider.select((s) => s.balanceHidden),
    );
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final monthFormat = DateFormat('MMMM yyyy', language.localeCode);
    final dayHeaderFormat =
        DateFormat('EEEE, d MMM yyyy', language.localeCode);
    final shortDateFormat = DateFormat('d MMM', language.localeCode);
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    final bottomSafeArea = MediaQuery.viewPaddingOf(context).bottom;
    final fabBottomOffset = widget.isShellTab
        ? MihuuBottomNav.visualHeight + bottomSafeArea + 4
        : 0.0;
    final fabHiddenOffset = 0.0;
    final now = DateTime.now();
    final isCurrentMonth =
        selectedMonth.year == now.year && selectedMonth.month == now.month;

    if (widget.isShellTab) {
      ref.listen(shellTabRetapProvider, (_, next) {
        if (next.tabId == BottomNavTabId.riwayat) {
          _scrollToTop();
        }
      });
    }

    return MihuuThemedScaffold(
      floatingActionButton: _isSelectionMode
          ? null
          : MihuuDynamicFabPosition(
              isShellTab: widget.isShellTab,
              visibleBottom: fabBottomOffset,
              hiddenBottom: fabHiddenOffset,
              child: MihuuFab(
                icon: LucideIcons.plus,
                tooltip: s.txRecordTooltip,
                onPressed: () => showTransactionFormSheet(context),
              ),
            ),
      body: Stack(
        children: [
          Column(
        children: [
          if (_isSelectionMode)
            MihuuHeader(
              title: s.txSelectedCount(_selectedIds.length),
              subtitle: _selectionSumSubtitle(
                transactionsAsync.value ?? const [],
                hideAmount: balanceHidden,
              ),
              showBack: false,
              trailing: MihuuButton(
                label: s.cancel,
                variant: MihuuButtonVariant.soft,
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                onPressed: _clearSelection,
              ),
            )
          else
            GestureDetector(
              onTap: _scrollToTop,
              child: MihuuHeader(
                title: s.txHistoryTitle,
                subtitle: s.txHistorySubtitle,
                showBack: !widget.isShellTab,
              ),
            ),
          if (_isSelectionMode && transactionsAsync.hasValue)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  MihuuButton(
                    label: s.txBatchCategory,
                    icon: LucideIcons.tag,
                    variant: MihuuButtonVariant.secondary,
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    onPressed: () =>
                        _batchChangeCategory(transactionsAsync.value ?? const []),
                  ),
                  MihuuButton(
                    label: s.txBatchWallet,
                    icon: LucideIcons.wallet,
                    variant: MihuuButtonVariant.secondary,
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    onPressed: () =>
                        _batchChangeWallet(transactionsAsync.value ?? const []),
                  ),
                  MihuuButton(
                    label: s.txBatchTag,
                    icon: LucideIcons.hash,
                    variant: MihuuButtonVariant.secondary,
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    onPressed: () =>
                        _batchSetTag(transactionsAsync.value ?? const []),
                  ),
                  if (_selectedIds.length == 1)
                    Builder(
                      builder: (context) {
                        final target = (transactionsAsync.value ?? const [])
                            .where((tx) => _selectedIds.contains(tx.id))
                            .firstOrNull;
                        if (target == null) return const SizedBox.shrink();
                        return MihuuButton(
                          label: target.isPinned ? s.txBatchUnpin : s.txBatchPin,
                          icon: target.isPinned
                              ? LucideIcons.pinOff
                              : LucideIcons.pin,
                          variant: MihuuButtonVariant.secondary,
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          onPressed: () async {
                            await _togglePin(target);
                            _clearSelection();
                          },
                        );
                      },
                    ),
                  MihuuButton(
                    label: s.txBatchDelete,
                    icon: LucideIcons.trash2,
                    variant: MihuuButtonVariant.danger,
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    onPressed: () =>
                        _batchDelete(transactionsAsync.value ?? const []),
                  ),
                ],
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: _MonthFilterBar(
                      label: monthFormat.format(selectedMonth),
                      prevTooltip: s.txPrevMonthTooltip,
                      nextTooltip: s.txNextMonthTooltip,
                      onTapLabel: () async {
                        final picked = await showMonthYearGridPicker(
                          context,
                          initialMonth: selectedMonth,
                          monthsWithData: monthsWithData,
                        );
                        if (picked != null) {
                          ref
                              .read(selectedMonthProvider.notifier)
                              .setMonth(picked);
                        }
                      },
                      onPrevious: () {
                        HapticFeedback.selectionClick();
                        ref
                            .read(selectedMonthProvider.notifier)
                            .previousMonth();
                      },
                      onNext: () {
                        HapticFeedback.selectionClick();
                        ref.read(selectedMonthProvider.notifier).nextMonth();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  MihuuIconButton(
                    icon: _isSearchExpanded || activeFilter.query.isNotEmpty
                        ? LucideIcons.x
                        : LucideIcons.search,
                    tooltip: s.txSearchTooltip,
                    size: 44,
                    iconSize: 18,
                    color: activeFilter.query.isNotEmpty
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                    onPressed: () {
                      setState(() {
                        if (_isSearchExpanded) {
                          _isSearchExpanded = false;
                          if (_searchController.text.isNotEmpty) {
                            _searchController.clear();
                            ref
                                .read(historyFilterProvider.notifier)
                                .setQuery('');
                          }
                        } else {
                          _isSearchExpanded = true;
                        }
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      MihuuIconButton(
                        icon: LucideIcons.slidersHorizontal,
                        tooltip: s.txFilterTooltip,
                        size: 44,
                        iconSize: 18,
                        color: activeFilter.activeFilterCount > 0
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                        onPressed: _openFilterSheet,
                      ),
                      if (activeFilter.activeFilterCount > 0)
                        Positioned(
                          top: -3,
                          right: -3,
                          child: Container(
                            width: 18,
                            height: 18,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${activeFilter.activeFilterCount}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                                color: ds.onPrimarySafe,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (_isSearchExpanded || activeFilter.query.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: ds.cardBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: ds.cardBorder.withValues(alpha: 0.72),
                      width: ds.borderWidth,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.search,
                        size: 17,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          autofocus: _isSearchExpanded &&
                              activeFilter.query.isEmpty,
                          onChanged: (value) => ref
                              .read(historyFilterProvider.notifier)
                              .setQuery(value),
                          style: theme.textTheme.bodyMedium,
                          decoration: InputDecoration(
                            hintText: s.txSearchHint,
                            hintStyle: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.65),
                            ),
                            isDense: true,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      if (activeFilter.query.isNotEmpty)
                        MihuuPressable(
                          onTap: () {
                            _searchController.clear();
                            ref
                                .read(historyFilterProvider.notifier)
                                .setQuery('');
                          },
                          child: Icon(
                            LucideIcons.x,
                            size: 16,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            GentleCoachMark(
              markKey: 'history_batch_and_swipe',
              icon: LucideIcons.listChecks,
              message: s.txCoachMark,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            ),
          ],
          if (activeFilter.activeFilterCount > 0)
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                children: [
                  if (activeFilter.type != null) ...[
                    MihuuChip(
                      label: activeFilter.type == TransactionKind.income
                          ? '${s.filterIncome} ×'
                          : '${s.filterExpense} ×',
                      selected: true,
                      onTap: () => _updateFilter(
                        activeFilter.copyWith(clearType: true),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (activeFilter.categoryIds.isNotEmpty) ...[
                    MihuuChip(
                      label: s.txCategoriesChip(activeFilter.categoryIds.length),
                      selected: true,
                      onTap: () => _updateFilter(
                        activeFilter.copyWith(clearCategoryIds: true),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (activeFilter.cardId != null) ...[
                    MihuuChip(
                      label:
                          '${ref.watch(cardsListProvider).value?.where((c) => c.id == activeFilter.cardId).firstOrNull?.name ?? s.txWalletFallback} ×',
                      selected: true,
                      onTap: () => _updateFilter(
                        activeFilter.copyWith(clearCardId: true),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (activeFilter.hasDateRange) ...[
                    MihuuChip(
                      label:
                          '${activeFilter.startDate != null ? shortDateFormat.format(activeFilter.startDate!) : '...'} – ${activeFilter.endDate != null ? shortDateFormat.format(activeFilter.endDate!) : '...'} ×',
                      selected: true,
                      onTap: () => _updateFilter(
                        activeFilter.copyWith(
                          clearStartDate: true,
                          clearEndDate: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (activeFilter.minAmount != null ||
                      activeFilter.maxAmount != null) ...[
                    MihuuChip(
                      label: s.txAmountChip,
                      selected: true,
                      onTap: () => _updateFilter(
                        activeFilter.copyWith(
                          clearMinAmount: true,
                          clearMaxAmount: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (activeFilter.sort != TransactionSort.newest) ...[
                    MihuuChip(
                      label: switch (activeFilter.sort) {
                        TransactionSort.oldest => '${s.filterSortOldest} ×',
                        TransactionSort.highestAmount =>
                          '${s.filterSortHighest} ×',
                        TransactionSort.lowestAmount =>
                          '${s.filterSortLowest} ×',
                        TransactionSort.newest => '${s.filterSortNewest} ×',
                      },
                      selected: true,
                      onTap: () => _updateFilter(
                        activeFilter.copyWith(clearSort: true),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  MihuuChip(
                    label: s.txResetAll,
                    selected: false,
                    onTap: _clearAllFilters,
                  ),
                ],
              ),
            ),
          Expanded(
            child: transactionsAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (error, stackTrace) => MihuuErrorState(
                message: s.txLoadError,
                error: error,
                stackTrace: stackTrace,
                contextLabel: 'while loading transaction history',
                onRetry: () {
                  ref.invalidate(
                    monthlyTransactionsProvider(
                      year: selectedMonth.year,
                      month: selectedMonth.month,
                    ),
                  );
                },
              ),
              data: (allTransactions) {
                if (allTransactions.isEmpty) {
                  return MihuuEmptyState(
                    icon: LucideIcons.scrollText,
                    title: s.txEmptyMonthTitle,
                    subtitle: s.txEmptyMonthSubtitle,
                    actionLabel: s.txRecordAction,
                    actionIcon: LucideIcons.plus,
                    onAction: () => showTransactionFormSheet(context),
                  );
                }
                final transactions = activeFilter.apply(allTransactions);
                if (transactions.isEmpty) {
                  return MihuuEmptyState(
                    icon: LucideIcons.searchX,
                    title: s.txEmptyFilterTitle,
                    subtitle: s.txEmptyFilterSubtitle,
                    actionLabel: s.txResetFilter,
                    actionIcon: LucideIcons.rotateCcw,
                    onAction: _clearAllFilters,
                  );
                }
                final pinnedTransactions = transactions
                    .where((tx) => tx.isPinned)
                    .take(3)
                    .toList(growable: false);
                final unpinnedTransactions = transactions
                    .where((tx) => !tx.isPinned)
                    .toList(growable: false);
                final sortByAmount =
                    activeFilter.sort == TransactionSort.highestAmount ||
                        activeFilter.sort == TransactionSort.lowestAmount;
                final rawGrouped = _groupByDate(unpinnedTransactions);
                final grouped = activeFilter.sort == TransactionSort.oldest
                    ? rawGrouped.reversed.toList(growable: false)
                    : rawGrouped;
                final outlierIds =
                    OutlierDetector.findOutlierIds(allTransactions);
                var monthIncome = 0;
                var monthExpense = 0;
                for (final tx in transactions) {
                  if (tx.type == TransactionKind.income) {
                    if (!tx.nature.countsAsIncome) continue;
                    monthIncome += tx.amount;
                  } else {
                    if (!tx.nature.countsAsSpending) continue;
                    monthExpense += tx.amount;
                  }
                }
                final scrubberLabels = [
                  for (final entry in grouped)
                    shortDateFormat.format(entry.date),
                ];
                return MihuuHideOnScrollListener(
                  child: FastDateScrubber(
                    controller: _scrollController,
                    dateLabels: scrubberLabels,
                    itemCount: transactions.length,
                    child: CustomScrollView(
                  key: const PageStorageKey<String>('transactions_history_scroll'),
                  controller: _scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: GestureDetector(
                          onHorizontalDragEnd: (details) {
                            final vx = details.primaryVelocity ?? 0;
                            if (vx < -220) {
                              HapticFeedback.selectionClick();
                              ref
                                  .read(selectedMonthProvider.notifier)
                                  .nextMonth();
                            } else if (vx > 220) {
                              HapticFeedback.selectionClick();
                              ref
                                  .read(selectedMonthProvider.notifier)
                                  .previousMonth();
                            }
                          },
                          child: _MonthlySummaryStrip(
                            totalIncome: monthIncome,
                            totalExpense: monthExpense,
                            count: transactions.length,
                            hideAmount: balanceHidden,
                            filterType: activeFilter.type,
                            strings: s,
                          ),
                        ),
                      ),
                    ),
                    if (pinnedTransactions.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 2, 4, 6),
                                child: Row(
                                  children: [
                                    Icon(
                                      LucideIcons.pin,
                                      size: 13,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      s.txPinnedHeader(
                                        pinnedTransactions.length,
                                      ),
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              MihuuSurfaceCard(
                                padding: EdgeInsets.zero,
                                child: Column(
                                  children: [
                                    for (var i = 0;
                                        i < pinnedTransactions.length;
                                        i++) ...[
                                      Row(
                                        children: [
                                          if (_isSelectionMode)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                left: 12,
                                              ),
                                              child: Icon(
                                                _selectedIds.contains(
                                                  pinnedTransactions[i].id,
                                                )
                                                    ? LucideIcons.circleCheck
                                                    : LucideIcons.circle,
                                                size: 20,
                                                color: _selectedIds.contains(
                                                  pinnedTransactions[i].id,
                                                )
                                                    ? theme.colorScheme.primary
                                                    : theme.colorScheme
                                                        .onSurfaceVariant
                                                        .withValues(alpha: 0.5),
                                              ),
                                            ),
                                          Expanded(
                                            child: TransactionListTile(
                                              transaction:
                                                  pinnedTransactions[i],
                                              highlightQuery: _filter.query,
                                              isOutlier: outlierIds.contains(
                                                pinnedTransactions[i].id,
                                              ),
                                              onTap: () => _isSelectionMode
                                                  ? _toggleSelection(
                                                      pinnedTransactions[i].id,
                                                    )
                                                  : showTransactionDetailSheet(
                                                      context,
                                                      transaction:
                                                          pinnedTransactions[i],
                                                    ),
                                              onLongPress: () =>
                                                  _toggleSelection(
                                                pinnedTransactions[i].id,
                                              ),
                                              onDelete: () => _confirmAndDelete(
                                                context,
                                                ref,
                                                pinnedTransactions[i],
                                              ),
                                              onDuplicate: _isSelectionMode
                                                  ? null
                                                  : () => _duplicateToToday(
                                                        context,
                                                        ref,
                                                        pinnedTransactions[i],
                                                      ),
                                              embedded: true,
                                              compact: compactDensity,
                                              hideAmount: balanceHidden,
                                            ),
                                          ),
                                          if (!_isSelectionMode)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                right: 6,
                                              ),
                                              child: MihuuIconButton(
                                                icon: LucideIcons.pinOff,
                                                tooltip: s.txUnpinTooltip,
                                                size: 32,
                                                iconSize: 15,
                                                bordered: false,
                                                backgroundColor:
                                                    Colors.transparent,
                                                color: theme.colorScheme.primary,
                                                onPressed: () => _togglePin(
                                                  pinnedTransactions[i],
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      if (i < pinnedTransactions.length - 1)
                                        Divider(
                                          height: 1,
                                          thickness: 1,
                                          indent: 72,
                                          endIndent: 16,
                                          color: ds.cardBorder
                                              .withValues(alpha: 0.45),
                                        ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (sortByAmount && unpinnedTransactions.isNotEmpty)
                      SliverToBoxAdapter(
                        child: _DateGroupItemsCard(
                          transactions: unpinnedTransactions,
                          outlierIds: outlierIds,
                          compact: compactDensity,
                          hideAmount: balanceHidden,
                          highlightQuery: _filter.query,
                          selectionMode: _isSelectionMode,
                          selectedIds: _selectedIds,
                          onLongPress: (tx) => _toggleSelection(tx.id),
                          onEdit: (tx) => _isSelectionMode
                              ? _toggleSelection(tx.id)
                              : showTransactionDetailSheet(
                                  context,
                                  transaction: tx,
                                ),
                          onDelete: (tx) => _confirmAndDelete(context, ref, tx),
                          onDuplicate: (tx) =>
                              _duplicateToToday(context, ref, tx),
                        ),
                      )
                    else
                      for (final entry in grouped)
                        SliverMainAxisGroup(
                          slivers: [
                            SliverPersistentHeader(
                              pinned: true,
                              delegate: _StickyDateHeaderDelegate(
                                headerLabel:
                                    dayHeaderFormat.format(entry.date),
                                transactions: entry.items,
                                hideAmount: balanceHidden,
                                backgroundColor: theme.scaffoldBackgroundColor,
                                incomeColor: ds.incomeColor,
                                expenseColor: ds.expenseColor,
                                textColor: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            SliverToBoxAdapter(
                              child: _DateGroupItemsCard(
                                transactions: entry.items,
                                outlierIds: outlierIds,
                                compact: compactDensity,
                                hideAmount: balanceHidden,
                                highlightQuery: _filter.query,
                                selectionMode: _isSelectionMode,
                                selectedIds: _selectedIds,
                                onLongPress: (tx) => _toggleSelection(tx.id),
                                onEdit: (tx) => _isSelectionMode
                                    ? _toggleSelection(tx.id)
                                    : showTransactionDetailSheet(
                                        context,
                                        transaction: tx,
                                      ),
                                onDelete: (tx) =>
                                    _confirmAndDelete(context, ref, tx),
                                onDuplicate: (tx) =>
                                    _duplicateToToday(context, ref, tx),
                              ),
                            ),
                          ],
                        ),
                    const SliverPadding(
                      padding: EdgeInsets.only(bottom: 176),
                    ),
                  ],
                ),
                  ),
                );
              },
            ),
          ),
        ],
          ),
          Positioned(
            bottom: fabBottomOffset + 6,
            left: 0,
            right: 0,
            child: Center(
              child: JumpToTodayPill(
                visible: !isCurrentMonth && !_isSelectionMode,
                onTap: () {
                  ref
                      .read(selectedMonthProvider.notifier)
                      .setMonth(DateTime(now.year, now.month));
                  _scrollToTop();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<_DateGroup> _groupByDate(List<TransactionEntity> items) {
    final map = <DateTime, List<TransactionEntity>>{};
    for (final tx in items) {
      final dayKey = DateTime(
        tx.occurredAt.year,
        tx.occurredAt.month,
        tx.occurredAt.day,
      );
      map.putIfAbsent(dayKey, () => []).add(tx);
    }
    final sortedDays = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return [for (final day in sortedDays) _DateGroup(day, map[day]!)];
  }

  Future<void> _duplicateToToday(
    BuildContext context,
    WidgetRef ref,
    TransactionEntity tx,
  ) async {
    final repo = ref.read(transactionRepositoryProvider);
    await repo.saveTransaction(
      title: tx.title,
      amount: tx.amount,
      type: tx.type,
      categoryId: tx.categoryId,
      cardId: tx.cardId,
      occurredAt: DateTime.now().toUtc(),
      note: tx.note,
      tag: tx.tag,
      mood: tx.mood,
    );
    if (!context.mounted) return;
    showMihuuToast(
      context,
      _s.txDuplicateToast(tx.title),
    );
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    WidgetRef ref,
    TransactionEntity tx,
  ) async {
    final isPaylaterPayment = tx.isSystemLocked;
    final confirmed = await showMihuuConfirmDialog(
      context,
      title: isPaylaterPayment
          ? 'Hapus pembayaran PayLater?'
          : _s.txMoveToTrashTitle,
      message: isPaylaterPayment
          ? 'Hapus pembayaran PayLater ini? Saldo dompet dan sisa tagihan PayLater akan dikembalikan otomatis.'
          : _s.txMoveToTrashMessage(tx.title),
    );
    if (!confirmed || !context.mounted) return;

    final repo = ref.read(transactionRepositoryProvider);
    try {
      await repo.deleteTransaction(tx.id);
    } on Exception catch (_) {
      if (!context.mounted) return;
      showMihuuToast(context, 'Gagal menghapus transaksi. Coba lagi.');
      return;
    }

    if (!context.mounted) return;
    if (isPaylaterPayment) {
      showMihuuToast(
        context,
        'Pembayaran PayLater dihapus. Saldo dan tagihan telah dikembalikan.',
      );
      return;
    }
    showMihuuToast(
      context,
      _s.txMovedToTrashToast(tx.title),
      actionLabel: _s.txUndo,
      onAction: () async {
        try {
          await repo.restoreTransaction(tx.id);
        } on Exception catch (_) {
          if (context.mounted) {
            showMihuuToast(context, 'Gagal memulihkan transaksi.');
          }
        }
      },
    );
  }
}

class _DateGroup {
  const _DateGroup(this.date, this.items);

  final DateTime date;
  final List<TransactionEntity> items;
}

class _MonthFilterBar extends StatelessWidget {
  const _MonthFilterBar({
    required this.label,
    required this.prevTooltip,
    required this.nextTooltip,
    required this.onTapLabel,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final String prevTooltip;
  final String nextTooltip;
  final VoidCallback onTapLabel;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    return Container(
      height: 44,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: ds.cardBorder.withValues(alpha: 0.72),
          width: ds.borderWidth,
        ),
        boxShadow: ds.shadowStyle == MihuuShadowStyle.hardOffset
            ? ds.cardShadows
            : [
                BoxShadow(
                  color: ds.shadowColor.withValues(
                    alpha: ds.shadowColor.a * 0.45,
                  ),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        children: [
          MihuuIconButton(
            tooltip: prevTooltip,
            icon: LucideIcons.chevronLeft,
            size: 34,
            iconSize: 20,
            bordered: false,
            backgroundColor: Colors.transparent,
            onPressed: onPrevious,
          ),
          Expanded(
            child: MihuuPressable(
              onTap: onTapLabel,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Center(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
          MihuuIconButton(
            tooltip: nextTooltip,
            icon: LucideIcons.chevronRight,
            size: 34,
            iconSize: 20,
            bordered: false,
            backgroundColor: Colors.transparent,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _MonthlySummaryStrip extends StatelessWidget {
  const _MonthlySummaryStrip({
    required this.totalIncome,
    required this.totalExpense,
    required this.count,
    required this.strings,
    this.hideAmount = false,
    this.filterType,
  });

  final int totalIncome;
  final int totalExpense;
  final int count;
  final AppStrings strings;
  final bool hideAmount;
  final TransactionKind? filterType;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final showIncome = filterType != TransactionKind.expense;
    final showExpense = filterType != TransactionKind.income;
    final showNet = showIncome && showExpense;
    final net = totalIncome - totalExpense;

    String fmt(int v, {bool signed = false}) {
      if (hideAmount) return 'Rp ••••';
      if (signed) {
        return CurrencyFormatter.formatSigned(v.abs(), isIncome: v >= 0);
      }
      return CurrencyFormatter.format(v);
    }

    return MihuuSurfaceCard(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.txSummaryTitle(count),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (showIncome)
                Expanded(
                  child: _SummaryColumn(
                    label: strings.txSummaryIn,
                    value: fmt(totalIncome),
                    color: ds.incomeColor,
                  ),
                ),
              if (showExpense)
                Expanded(
                  child: _SummaryColumn(
                    label: strings.txSummaryOut,
                    value: fmt(totalExpense),
                    color: ds.expenseColor,
                  ),
                ),
              if (showNet)
                Expanded(
                  child: _SummaryColumn(
                    label: strings.txSummaryNet,
                    value: fmt(net, signed: true),
                    color: net >= 0 ? ds.incomeColor : ds.expenseColor,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryColumn extends StatelessWidget {
  const _SummaryColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _StickyDateHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _StickyDateHeaderDelegate({
    required this.headerLabel,
    required this.transactions,
    required this.hideAmount,
    required this.backgroundColor,
    required this.incomeColor,
    required this.expenseColor,
    required this.textColor,
  });

  final String headerLabel;
  final List<TransactionEntity> transactions;
  final bool hideAmount;
  final Color backgroundColor;
  final Color incomeColor;
  final Color expenseColor;
  final Color textColor;

  @override
  double get minExtent => 40;

  @override
  double get maxExtent => 40;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final theme = Theme.of(context);
    var dayNet = 0;
    for (final tx in transactions) {
      if (tx.type == TransactionKind.income) {
        if (!tx.nature.countsAsIncome) continue;
        dayNet += tx.amount;
      } else {
        if (!tx.nature.countsAsSpending) continue;
        dayNet -= tx.amount;
      }
    }

    return Container(
      height: 40,
      color: backgroundColor.withValues(alpha: overlapsContent ? 0.96 : 0.92),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              headerLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
          Text(
            hideAmount
                ? 'Rp ••••'
                : CurrencyFormatter.formatSigned(
                    dayNet.abs(),
                    isIncome: dayNet >= 0,
                  ),
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: dayNet >= 0 ? incomeColor : expenseColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyDateHeaderDelegate oldDelegate) {
    return headerLabel != oldDelegate.headerLabel ||
        hideAmount != oldDelegate.hideAmount ||
        transactions != oldDelegate.transactions;
  }
}

class _DateGroupItemsCard extends StatelessWidget {
  const _DateGroupItemsCard({
    required this.transactions,
    required this.outlierIds,
    required this.onEdit,
    required this.onDelete,
    this.onDuplicate,
    this.onLongPress,
    this.selectionMode = false,
    this.selectedIds = const {},
    this.compact = false,
    this.hideAmount = false,
    this.highlightQuery = '',
  });

  final List<TransactionEntity> transactions;
  final Set<int> outlierIds;
  final ValueChanged<TransactionEntity> onEdit;
  final ValueChanged<TransactionEntity> onDelete;
  final ValueChanged<TransactionEntity>? onDuplicate;
  final ValueChanged<TransactionEntity>? onLongPress;
  final bool selectionMode;
  final Set<int> selectedIds;
  final bool compact;
  final bool hideAmount;
  final String highlightQuery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MihuuSurfaceCard(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var i = 0; i < transactions.length; i++) ...[
              Row(
                children: [
                  if (selectionMode)
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Icon(
                        selectedIds.contains(transactions[i].id)
                            ? LucideIcons.circleCheck
                            : LucideIcons.circle,
                        size: 20,
                        color: selectedIds.contains(transactions[i].id)
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.5),
                      ),
                    ),
                  Expanded(
                    child: TransactionListTile(
                      transaction: transactions[i],
                      highlightQuery: highlightQuery,
                      isOutlier: outlierIds.contains(transactions[i].id),
                      onTap: () => onEdit(transactions[i]),
                      onLongPress: onLongPress == null
                          ? null
                          : () => onLongPress!(transactions[i]),
                      onDelete: () => onDelete(transactions[i]),
                      onDuplicate: onDuplicate == null || selectionMode
                          ? null
                          : () => onDuplicate!(transactions[i]),
                      embedded: true,
                      compact: compact,
                      hideAmount: hideAmount,
                    ),
                  ),
                ],
              ),
              if (i < transactions.length - 1)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 72,
                  endIndent: 16,
                  color: ds.cardBorder.withValues(alpha: 0.45),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BatchTagInputSheet extends StatefulWidget {
  const _BatchTagInputSheet({
    required this.title,
    required this.hint,
    required this.applyLabel,
  });

  final String title;
  final String hint;
  final String applyLabel;

  @override
  State<_BatchTagInputSheet> createState() => _BatchTagInputSheetState();
}

class _BatchTagInputSheetState extends State<_BatchTagInputSheet> {
  final _tagCtrl = TextEditingController();

  @override
  void dispose() {
    _tagCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          MihuuTextField(
            controller: _tagCtrl,
            label: 'Tag',
            hint: widget.hint,
          ),
          const SizedBox(height: 14),
          MihuuButton(
            label: widget.applyLabel,
            expand: true,
            onPressed: () => Navigator.of(context).pop(_tagCtrl.text.trim()),
          ),
        ],
      ),
    );
  }
}
