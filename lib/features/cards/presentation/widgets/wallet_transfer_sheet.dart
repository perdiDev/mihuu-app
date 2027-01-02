import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/widgets/mihuu_date_picker.dart';
import '../../../../core/widgets/mihuu_time_picker.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../receipt_scanner/presentation/providers/receipt_scanner_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/entities/transfer_favorite_route.dart';
import '../../domain/usecases/execute_wallet_transfer_usecase.dart';
import '../providers/card_providers.dart';
import 'card_icon_helper.dart';

/// Opens a minimalist bottom sheet for recording an atomic wallet-to-wallet
/// transfer with optional admin fee, balance preview, date/time picker,
/// favorite routes, and offline transfer-proof scanning.
Future<void> showWalletTransferSheet(
  BuildContext context, {
  int? initialFromCardId,
  String? editTransferGroupId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _WalletTransferSheet(
      initialFromCardId: initialFromCardId,
      editTransferGroupId: editTransferGroupId,
    ),
  );
}

class _WalletTransferSheet extends ConsumerStatefulWidget {
  const _WalletTransferSheet({
    this.initialFromCardId,
    this.editTransferGroupId,
  });

  final int? initialFromCardId;
  final String? editTransferGroupId;

  @override
  ConsumerState<_WalletTransferSheet> createState() =>
      _WalletTransferSheetState();
}

class _WalletTransferSheetState extends ConsumerState<_WalletTransferSheet> {
  static const _quickAmounts = [50000, 100000, 250000, 500000];
  static const _adminFeePresets = [0, 1000, 2500, 6500];

  final _amountCtrl = TextEditingController();
  final _feeCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  int? _fromCardId;
  int? _toCardId;
  int _selectedFeePreset = 0;
  bool _customFeeActive = false;
  late DateTime _selectedDateTime;
  double _swapTurns = 0;
  bool _saving = false;
  bool _scanning = false;
  bool _loadingEdit = false;
  String? _error;

  int? _origFromCardId;
  int? _origToCardId;
  int _origAmount = 0;
  int _origAdminFee = 0;

  bool get _isEditMode => widget.editTransferGroupId != null;

  @override
  void initState() {
    super.initState();
    _selectedDateTime = DateTime.now();
    _fromCardId = widget.initialFromCardId;
    if (_isEditMode) {
      _loadingEdit = true;
      Future.microtask(_loadExistingTransfer);
    }
  }

  Future<void> _loadExistingTransfer() async {
    final groupId = widget.editTransferGroupId;
    if (groupId == null) return;
    try {
      final useCase = ref.read(executeWalletTransferUseCaseProvider);
      final record = await useCase.loadByGroupId(groupId);
      if (!mounted) return;
      if (record == null) {
        setState(() {
          _loadingEdit = false;
          _error = 'Data transfer tidak ditemukan.';
        });
        return;
      }
      setState(() {
        _fromCardId = record.fromCardId;
        _toCardId = record.toCardId;
        _origFromCardId = record.fromCardId;
        _origToCardId = record.toCardId;
        _origAmount = record.amount;
        _origAdminFee = record.adminFee;
        _setFormattedAmount(record.amount);
        if (_adminFeePresets.contains(record.adminFee)) {
          _selectedFeePreset = record.adminFee;
          _customFeeActive = false;
          _feeCtrl.clear();
        } else {
          _customFeeActive = true;
          final formattedFee =
              RupiahInputFormatter.formatDigits(record.adminFee.toString());
          _feeCtrl.value = TextEditingValue(
            text: formattedFee,
            selection: TextSelection.collapsed(offset: formattedFee.length),
          );
        }
        _selectedDateTime = record.occurredAt;
        _noteCtrl.text = record.note ?? '';
        _loadingEdit = false;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _loadingEdit = false;
        _error = 'Gagal memuat data transfer.';
      });
    }
  }

  int _effectiveFromBalance(CardBalanceSummary fromSummary) {
    var balance = fromSummary.currentBalance;
    if (_isEditMode && _origFromCardId == fromSummary.card.id) {
      balance += _origAmount + _origAdminFee;
    }
    if (_isEditMode && _origToCardId == fromSummary.card.id) {
      balance -= _origAmount;
    }
    return balance;
  }

  int _effectiveToBalance(CardBalanceSummary toSummary) {
    var balance = toSummary.currentBalance;
    if (_isEditMode && _origToCardId == toSummary.card.id) {
      balance -= _origAmount;
    }
    if (_isEditMode && _origFromCardId == toSummary.card.id) {
      balance += _origAmount + _origAdminFee;
    }
    return balance;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _feeCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  int _parseDigits(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }

  int _parseAmount() => _parseDigits(_amountCtrl.text);

  int _parseAdminFee() {
    if (_customFeeActive) return _parseDigits(_feeCtrl.text);
    return _selectedFeePreset;
  }

  void _setFormattedAmount(int amount) {
    final formatted = RupiahInputFormatter.formatDigits(amount.toString());
    _amountCtrl.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  void _setAdminFeePreset(int preset) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedFeePreset = preset;
      _customFeeActive = false;
      _feeCtrl.clear();
      _error = null;
    });
  }

  void _swapWallets() {
    if (_fromCardId == null || _toCardId == null) return;
    HapticFeedback.lightImpact();
    setState(() {
      final temp = _fromCardId;
      _fromCardId = _toCardId;
      _toCardId = temp;
      _swapTurns += 0.5;
      _error = null;
    });
  }

  Future<void> _pickDate(AppStrings s) async {
    final now = DateTime.now();
    final picked = await showMihuuDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(now.year - 5, 1, 1),
      lastDate: DateTime(now.year + 1, 12, 31),
      title: s.transferDateLabel,
      isEn: s.language.isEnglish,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDateTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedDateTime.hour,
        _selectedDateTime.minute,
      );
    });
  }

  Future<void> _pickTime(AppStrings s) async {
    final picked = await showMihuuTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
      title: s.transferTimeLabel,
      isEn: s.language.isEnglish,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDateTime = DateTime(
        _selectedDateTime.year,
        _selectedDateTime.month,
        _selectedDateTime.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _scanProof(AppStrings s) async {
    if (_scanning || _saving) return;
    final result = await FilePicker.pickFiles(type: FileType.image);
    final path = result.isEmpty ? null : result.first.path;
    if (path == null || path.isEmpty || !mounted) return;

    setState(() {
      _scanning = true;
      _error = null;
    });
    showMihuuToast(context, s.transferScanProofReading);

    try {
      final parsed = await ref
          .read(receiptScannerRepositoryProvider)
          .scanImageFile(path);
      if (!mounted) return;
      final detectedAmount = parsed.totalAmount;
      setState(() {
        _scanning = false;
        if (detectedAmount != null && detectedAmount > 0) {
          _setFormattedAmount(detectedAmount);
        }
        if (parsed.occurredAt != null) {
          _selectedDateTime = parsed.occurredAt!.toLocal();
        }
        if (_noteCtrl.text.trim().isEmpty &&
            parsed.merchantName != null &&
            parsed.merchantName!.trim().isNotEmpty) {
          _noteCtrl.text = parsed.merchantName!.trim();
        }
      });
      if (detectedAmount != null && detectedAmount > 0) {
        HapticFeedback.lightImpact();
        showMihuuToast(context, s.transferScanProofSuccess);
      } else {
        showMihuuToast(context, s.transferScanProofFailed);
      }
    } on Exception {
      if (!mounted) return;
      setState(() => _scanning = false);
      showMihuuToast(context, s.transferScanProofFailed);
    }
  }

  CategoryEntity _pickTransferCategory(
    List<CategoryEntity> categories, {
    required List<String> preferredNames,
  }) {
    for (final name in preferredNames) {
      final match = categories
          .where((c) => c.name.trim().toLowerCase() == name.toLowerCase())
          .firstOrNull;
      if (match != null) return match;
    }
    return categories.last;
  }

  Future<void> _toggleFavorite(
    AppStrings s, {
    required int fromCardId,
    required int toCardId,
  }) async {
    if (fromCardId == toCardId) {
      setState(() => _error = s.transferErrorSameWallet);
      return;
    }
    HapticFeedback.selectionClick();
    final saved = await ref
        .read(transferFavoriteRoutesProvider.notifier)
        .toggleFavorite(
          fromCardId: fromCardId,
          toCardId: toCardId,
          defaultAdminFee: _parseAdminFee(),
        );
    if (!mounted) return;
    showMihuuToast(
      context,
      saved ? s.transferRouteSavedToast : s.transferRouteRemovedToast,
    );
  }

  Future<void> _submit(
    AppStrings s,
    List<CardBalanceSummary> summaries,
  ) async {
    final fromSummary =
        summaries.where((c) => c.card.id == _fromCardId).firstOrNull;
    final toSummary =
        summaries.where((c) => c.card.id == _toCardId).firstOrNull;
    final amount = _parseAmount();
    final adminFee = _parseAdminFee();

    if (fromSummary == null || toSummary == null) {
      setState(() => _error = s.transferErrorSelectBoth);
      return;
    }
    if (fromSummary.card.id == toSummary.card.id) {
      setState(() => _error = s.transferErrorSameWallet);
      return;
    }
    if (amount <= 0) {
      setState(() => _error = s.transferErrorInvalidAmount);
      return;
    }
    final preview = ExecuteWalletTransferUseCase.computePreview(
      fromBalance: _effectiveFromBalance(fromSummary),
      toBalance: _effectiveToBalance(toSummary),
      amount: amount,
      adminFee: adminFee,
    );
    if (preview.isInsufficientBalance) {
      setState(() => _error = s.transferInsufficientBalanceWarning);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final expenseCats = await ref.read(
        categoriesByTypeProvider(TransactionKind.expense).future,
      );
      final incomeCats = await ref.read(
        categoriesByTypeProvider(TransactionKind.income).future,
      );
      if (expenseCats.isEmpty || incomeCats.isEmpty) {
        if (!mounted) return;
        setState(() {
          _saving = false;
          _error = s.transferErrorCategoriesNotReady;
        });
        return;
      }

      final fromCard = fromSummary.card;
      final toCard = toSummary.card;
      final isWithdrawal = ExecuteWalletTransferUseCase.isCashWithdrawal(
        fromKind: fromCard.kind,
        toKind: toCard.kind,
      );

      final transferExpenseCat = _pickTransferCategory(
        expenseCats,
        preferredNames: const ['Lainnya', 'Other'],
      );
      final transferIncomeCat = _pickTransferCategory(
        incomeCats,
        preferredNames: const ['Lainnya', 'Other'],
      );
      final adminFeeCat = _pickTransferCategory(
        expenseCats,
        preferredNames: const ['Tagihan', 'Lainnya', 'Other'],
      );

      final customNote = _noteCtrl.text.trim();
      final useCase = ref.read(executeWalletTransferUseCaseProvider);
      if (_isEditMode) {
        await useCase.update(
          transferGroupId: widget.editTransferGroupId!,
          fromCardId: fromCard.id,
          toCardId: toCard.id,
          amount: amount,
          expenseCategoryId: transferExpenseCat.id,
          incomeCategoryId: transferIncomeCat.id,
          occurredAt: _selectedDateTime,
          outgoingTitle: isWithdrawal
              ? s.transferCashWithdrawalOutgoingTitle(toCard.name)
              : s.transferOutgoingTitle(toCard.name),
          incomingTitle: isWithdrawal
              ? s.transferCashWithdrawalIncomingTitle(fromCard.name)
              : s.transferIncomingTitle(fromCard.name),
          outgoingNote: customNote.isEmpty
              ? s.transferDefaultOutgoingNote(fromCard.name, toCard.name)
              : customNote,
          incomingNote: customNote.isEmpty
              ? s.transferDefaultIncomingNote(fromCard.name)
              : customNote,
          adminFee: adminFee,
          adminFeeCategoryId: adminFee > 0 ? adminFeeCat.id : null,
          adminFeeTitle: adminFee > 0
              ? s.transferAdminFeeTxTitle(fromCard.name, toCard.name)
              : null,
          adminFeeNote: adminFee > 0 ? s.transferAdminFeeNoteHint : null,
        );
      } else {
        await useCase(
          fromCardId: fromCard.id,
          toCardId: toCard.id,
          amount: amount,
          expenseCategoryId: transferExpenseCat.id,
          incomeCategoryId: transferIncomeCat.id,
          occurredAt: _selectedDateTime,
          outgoingTitle: isWithdrawal
              ? s.transferCashWithdrawalOutgoingTitle(toCard.name)
              : s.transferOutgoingTitle(toCard.name),
          incomingTitle: isWithdrawal
              ? s.transferCashWithdrawalIncomingTitle(fromCard.name)
              : s.transferIncomingTitle(fromCard.name),
          outgoingNote: customNote.isEmpty
              ? s.transferDefaultOutgoingNote(fromCard.name, toCard.name)
              : customNote,
          incomingNote: customNote.isEmpty
              ? s.transferDefaultIncomingNote(fromCard.name)
              : customNote,
          adminFee: adminFee,
          adminFeeCategoryId: adminFee > 0 ? adminFeeCat.id : null,
          adminFeeTitle: adminFee > 0
              ? s.transferAdminFeeTxTitle(fromCard.name, toCard.name)
              : null,
          adminFeeNote: adminFee > 0 ? s.transferAdminFeeNoteHint : null,
        );
      }

      HapticFeedback.mediumImpact();
      if (!mounted) return;
      Navigator.of(context).pop();
      final formattedAmount = CurrencyFormatter.format(amount);
      showMihuuToast(
        context,
        _isEditMode
            ? (s.language.isEnglish
                ? 'Transfer updated.'
                : 'Transfer berhasil diperbarui.')
            : (adminFee > 0
                ? s.transferSuccessWithFeeToast(
                    formattedAmount,
                    CurrencyFormatter.format(adminFee),
                  )
                : s.transferSuccessToast(formattedAmount)),
      );
    } on TransactionFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = s.transferErrorSaveFailed;
      });
    }
  }

  Future<CardBalanceSummary?> _pickWallet({
    required List<CardBalanceSummary> summaries,
    required String title,
    required int? selectedId,
  }) {
    return showModalBottomSheet<CardBalanceSummary>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final ds = MihuuDesignSystem.of(sheetCtx);
        final theme = Theme.of(sheetCtx);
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
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: summaries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final item = summaries[idx];
                    final selected = item.card.id == selectedId;
                    return MihuuPressable(
                      onTap: () => Navigator.of(sheetCtx).pop(item),
                      pressedScale: 0.985,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? theme.colorScheme.primary.withValues(alpha: 0.1)
                              : theme.colorScheme.onSurface
                                  .withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? theme.colorScheme.primary
                                : ds.cardBorder.withValues(alpha: 0.65),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: Color(item.card.colorHex)
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                cardIconFromKey(item.card.iconKey),
                                size: 17,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.card.name,
                                    style:
                                        theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    CurrencyFormatter.format(
                                      item.currentBalance,
                                    ),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (selected)
                              Icon(
                                LucideIcons.check,
                                size: 18,
                                color: theme.colorScheme.primary,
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final summariesAsync = ref.watch(cardBalanceSummariesProvider);
    final favorites =
        ref.watch(transferFavoriteRoutesProvider).value ?? const [];
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.7),
            width: 1,
          ),
        ),
        child: SafeArea(
          top: false,
          child: summariesAsync.when(
            loading: () => const SizedBox(
              height: 180,
              child: Center(child: MihuuLoader(size: 24)),
            ),
            error: (_, _) => SizedBox(
              height: 120,
              child: Center(child: Text(s.transferLoadError)),
            ),
            data: (rawSummaries) {
              final summaries = rawSummaries
                  .where((item) => !item.card.isPaylater)
                  .toList(growable: false);
              if (summaries.length < 2) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.arrowLeftRight,
                        size: 28,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        s.transferNeedsTwoWalletsTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.transferNeedsTwoWalletsDesc,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      MihuuButton(
                        label: s.transferGotIt,
                        expand: true,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                );
              }

              if (_fromCardId == null || _toCardId == null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  setState(() {
                    _fromCardId ??= summaries.first.card.id;
                    if (_toCardId == null) {
                      final different = summaries
                          .where((s) => s.card.id != _fromCardId)
                          .firstOrNull;
                      _toCardId =
                          different?.card.id ?? summaries.first.card.id;
                    }
                  });
                });
              }

              final fromSummary = summaries
                      .where((c) => c.card.id == _fromCardId)
                      .firstOrNull ??
                  summaries.first;
              final toSummary = summaries
                      .where((c) => c.card.id == _toCardId)
                      .firstOrNull ??
                  summaries[1];

              final isWithdrawal =
                  ExecuteWalletTransferUseCase.isCashWithdrawal(
                fromKind: fromSummary.card.kind,
                toKind: toSummary.card.kind,
              );

              final amount = _parseAmount();
              final adminFee = _parseAdminFee();
              final preview = ExecuteWalletTransferUseCase.computePreview(
                fromBalance: _effectiveFromBalance(fromSummary),
                toBalance: _effectiveToBalance(toSummary),
                amount: amount,
                adminFee: adminFee,
              );

              final currentRouteId =
                  '${fromSummary.card.id}_${toSummary.card.id}';
              final isFavorite = favorites.any((r) => r.id == currentRouteId);

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _isEditMode
                                ? (s.language.isEnglish
                                    ? 'Edit Transfer'
                                    : 'Edit Transfer')
                                : (isWithdrawal
                                    ? s.transferCashWithdrawalTitle
                                    : s.transferSheetTitle),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                        MihuuIconButton(
                          icon: LucideIcons.star,
                          tooltip: s.transferSaveRouteTooltip,
                          size: 36,
                          iconSize: 18,
                          color: isFavorite
                              ? const Color(0xFFD99A1E)
                              : theme.colorScheme.onSurfaceVariant,
                          onPressed: () => _toggleFavorite(
                            s,
                            fromCardId: fromSummary.card.id,
                            toCardId: toSummary.card.id,
                          ),
                        ),
                        const SizedBox(width: 6),
                        MihuuIconButton(
                          icon: LucideIcons.x,
                          tooltip: s.close,
                          size: 36,
                          iconSize: 18,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    if (favorites.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _FavoriteRoutesStrip(
                        title: s.transferFavoritesTitle,
                        routes: favorites,
                        summaries: summaries,
                        activeRouteId: currentRouteId,
                        onSelect: (route) {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _fromCardId = route.fromCardId;
                            _toCardId = route.toCardId;
                            if (_adminFeePresets
                                .contains(route.defaultAdminFee)) {
                              _selectedFeePreset = route.defaultAdminFee;
                              _customFeeActive = false;
                              _feeCtrl.clear();
                            } else {
                              _customFeeActive = true;
                              final formatted =
                                  RupiahInputFormatter.formatDigits(
                                route.defaultAdminFee.toString(),
                              );
                              _feeCtrl.text = formatted;
                            }
                            _error = null;
                          });
                        },
                      ),
                    ],
                    const SizedBox(height: 14),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Column(
                          children: [
                            _WalletSelectorCard(
                              label: s.transferFrom,
                              summary: fromSummary,
                              onTap: () async {
                                final picked = await _pickWallet(
                                  summaries: summaries,
                                  title: s.transferChooseSource,
                                  selectedId: _fromCardId,
                                );
                                if (picked != null && mounted) {
                                  setState(() {
                                    _fromCardId = picked.card.id;
                                    _error = null;
                                  });
                                }
                              },
                            ),
                            const SizedBox(height: 10),
                            _WalletSelectorCard(
                              label: s.transferTo,
                              summary: toSummary,
                              onTap: () async {
                                final picked = await _pickWallet(
                                  summaries: summaries,
                                  title: s.transferChooseDestination,
                                  selectedId: _toCardId,
                                );
                                if (picked != null && mounted) {
                                  setState(() {
                                    _toCardId = picked.card.id;
                                    _error = null;
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                        Tooltip(
                          message: s.transferSwapTooltip,
                          child: MihuuPressable(
                            onTap: _swapWallets,
                            pressedScale: 0.9,
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: ds.cardBackground,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: theme.colorScheme.primary
                                        .withValues(alpha: 0.28),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: AnimatedRotation(
                                turns: _swapTurns,
                                duration: const Duration(milliseconds: 280),
                                curve: Curves.easeOutBack,
                                child: Icon(
                                  LucideIcons.arrowUpDown,
                                  size: 18,
                                  color: ds.onPrimarySafe,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.04),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _error != null
                                    ? ds.expenseColor
                                    : ds.cardBorder.withValues(alpha: 0.7),
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  'Rp',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: _amountCtrl,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: const [
                                      RupiahInputFormatter(),
                                    ],
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: '100.000',
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      filled: false,
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(vertical: 12),
                                    ),
                                    onChanged: (_) => setState(() {
                                      _error = null;
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        MihuuIconButton(
                          icon: _scanning
                              ? LucideIcons.loader
                              : LucideIcons.scanLine,
                          tooltip: s.transferScanProofButton,
                          size: 48,
                          iconSize: 20,
                          onPressed: _scanning ? null : () => _scanProof(s),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final preset in _quickAmounts)
                          MihuuChip(
                            label: CurrencyFormatter.format(preset),
                            selected: amount == preset,
                            onTap: () => setState(() {
                              _setFormattedAmount(preset);
                              _error = null;
                            }),
                          ),
                        if (preview.maxTransferableAmount > 0)
                          MihuuChip(
                            label: s.transferAllChip,
                            icon: LucideIcons.wallet,
                            selected: amount == preview.maxTransferableAmount,
                            onTap: () => setState(() {
                              _setFormattedAmount(
                                preview.maxTransferableAmount,
                              );
                              _error = null;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _AdminFeeSection(
                      s: s,
                      presets: _adminFeePresets,
                      selectedPreset: _selectedFeePreset,
                      customActive: _customFeeActive,
                      feeController: _feeCtrl,
                      onSelectPreset: _setAdminFeePreset,
                      onTapCustom: () => setState(() {
                        _customFeeActive = true;
                        _error = null;
                      }),
                      onCustomChanged: (_) => setState(() => _error = null),
                    ),
                    if (amount > 0 || adminFee > 0) ...[
                      const SizedBox(height: 12),
                      _BalancePreviewCard(
                        s: s,
                        fromName: fromSummary.card.name,
                        toName: toSummary.card.name,
                        preview: preview,
                        adminFee: adminFee,
                      ),
                    ],
                    const SizedBox(height: 12),
                    _TransferDateTimeRow(
                      s: s,
                      dateTime: _selectedDateTime,
                      onPickDate: () => _pickDate(s),
                      onPickTime: () => _pickTime(s),
                    ),
                    const SizedBox(height: 12),
                    MihuuTextField(
                      controller: _noteCtrl,
                      label: s.transferNoteLabel,
                      hint: isWithdrawal
                          ? s.transferCashWithdrawalNoteHint
                          : s.transferNoteHint,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: ds.expenseColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    MihuuButton(
                      label: _saving
                          ? s.transferSavingButton
                          : (_isEditMode
                              ? (s.language.isEnglish
                                  ? 'Save Changes'
                                  : 'Simpan Perubahan')
                              : (isWithdrawal
                                  ? s.transferSubmitCashWithdrawalButton
                                  : s.transferSubmitButton)),
                      icon: LucideIcons.arrowLeftRight,
                      expand: true,
                      onPressed: (_saving || _loadingEdit)
                          ? null
                          : () => _submit(s, summaries),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FavoriteRoutesStrip extends StatelessWidget {
  const _FavoriteRoutesStrip({
    required this.title,
    required this.routes,
    required this.summaries,
    required this.activeRouteId,
    required this.onSelect,
  });

  final String title;
  final List<TransferFavoriteRoute> routes;
  final List<CardBalanceSummary> summaries;
  final String activeRouteId;
  final ValueChanged<TransferFavoriteRoute> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardById = {for (final s in summaries) s.card.id: s.card};
    final validRoutes = routes
        .where(
          (r) =>
              cardById.containsKey(r.fromCardId) &&
              cardById.containsKey(r.toCardId),
        )
        .toList(growable: false);
    if (validRoutes.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final route in validRoutes) ...[
                MihuuChip(
                  label:
                      '${cardById[route.fromCardId]!.name} → ${cardById[route.toCardId]!.name}',
                  icon: LucideIcons.star,
                  selected: route.id == activeRouteId,
                  onTap: () => onSelect(route),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _WalletSelectorCard extends StatelessWidget {
  const _WalletSelectorCard({
    required this.label,
    required this.summary,
    required this.onTap,
  });

  final String label;
  final CardBalanceSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final card = summary.card;

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.985,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.72),
            width: ds.borderWidth,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Color(card.colorHex).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                cardIconFromKey(card.iconKey),
                size: 18,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    card.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              CurrencyFormatter.format(summary.currentBalance),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminFeeSection extends StatelessWidget {
  const _AdminFeeSection({
    required this.s,
    required this.presets,
    required this.selectedPreset,
    required this.customActive,
    required this.feeController,
    required this.onSelectPreset,
    required this.onTapCustom,
    required this.onCustomChanged,
  });

  final AppStrings s;
  final List<int> presets;
  final int selectedPreset;
  final bool customActive;
  final TextEditingController feeController;
  final ValueChanged<int> onSelectPreset;
  final VoidCallback onTapCustom;
  final ValueChanged<String> onCustomChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.transferAdminFeeLabel,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in presets)
              MihuuChip(
                label: preset == 0
                    ? s.transferAdminFeeFree
                    : CurrencyFormatter.format(preset),
                selected: !customActive && selectedPreset == preset,
                onTap: () => onSelectPreset(preset),
              ),
            MihuuChip(
              label: s.transferAdminFeeHint,
              selected: customActive,
              onTap: onTapCustom,
            ),
          ],
        ),
        if (customActive) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: ds.cardBorder.withValues(alpha: 0.7),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'Rp',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    controller: feeController,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [RupiahInputFormatter()],
                    decoration: const InputDecoration(
                      hintText: '2.500',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                    onChanged: onCustomChanged,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _BalancePreviewCard extends StatelessWidget {
  const _BalancePreviewCard({
    required this.s,
    required this.fromName,
    required this.toName,
    required this.preview,
    required this.adminFee,
  });

  final AppStrings s;
  final String fromName;
  final String toName;
  final WalletTransferPreview preview;
  final int adminFee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final warningColor = ds.expenseColor;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: preview.isInsufficientBalance
            ? warningColor.withValues(alpha: 0.08)
            : theme.colorScheme.onSurface.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: preview.isInsufficientBalance
              ? warningColor.withValues(alpha: 0.45)
              : ds.cardBorder.withValues(alpha: 0.65),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                s.transferBalancePreviewLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (adminFee > 0) ...[
                const Spacer(),
                Text(
                  '${s.transferTotalDebitLabel}: ${CurrencyFormatter.format(preview.totalDebit)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          _PreviewLine(
            name: fromName,
            before: preview.fromBefore,
            after: preview.fromAfter,
            highlightNegative: true,
          ),
          const SizedBox(height: 4),
          _PreviewLine(
            name: toName,
            before: preview.toBefore,
            after: preview.toAfter,
            highlightNegative: false,
          ),
          if (preview.isInsufficientBalance) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  LucideIcons.triangleAlert,
                  size: 14,
                  color: warningColor,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    s.transferInsufficientBalanceWarning,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: warningColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PreviewLine extends StatelessWidget {
  const _PreviewLine({
    required this.name,
    required this.before,
    required this.after,
    required this.highlightNegative,
  });

  final String name;
  final int before;
  final int after;
  final bool highlightNegative;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final afterColor = (highlightNegative && after < 0)
        ? ds.expenseColor
        : theme.colorScheme.onSurface;

    return Row(
      children: [
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          '${CurrencyFormatter.format(before)} → ',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          CurrencyFormatter.format(after),
          style: theme.textTheme.bodySmall?.copyWith(
            color: afterColor,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _TransferDateTimeRow extends StatelessWidget {
  const _TransferDateTimeRow({
    required this.s,
    required this.dateTime,
    required this.onPickDate,
    required this.onPickTime,
  });

  final AppStrings s;
  final DateTime dateTime;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final dateText =
        DateFormat('d MMM yyyy', s.language.localeCode).format(dateTime);
    final timeText =
        DateFormat('HH:mm', s.language.localeCode).format(dateTime);

    return Row(
      children: [
        Expanded(
          child: MihuuPressable(
            onTap: onPickDate,
            pressedScale: 0.985,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: ds.cardBorder.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.calendar,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      dateText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: MihuuPressable(
            onTap: onPickTime,
            pressedScale: 0.985,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: ds.cardBorder.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.clock,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      timeText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
