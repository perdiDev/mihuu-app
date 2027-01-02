import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/services/feedback_config.dart';
import '../../../budget/presentation/providers/budget_providers.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/utils/reality_check.dart';
import '../../../../core/widgets/mihuu_date_picker.dart';
import '../../../../core/widgets/mihuu_time_picker.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../../core/widgets/shake_error_wrapper.dart';
import '../../../cards/domain/entities/card_entity.dart';
import '../../../cards/domain/entities/paylater_entities.dart';
import '../../../cards/domain/usecases/paylater_billing_calculator.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../cards/presentation/providers/paylater_providers.dart';
import '../../../cards/presentation/widgets/card_icon_helper.dart';
import '../../../cards/presentation/widgets/paylater_scheme_section.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../warranty/domain/entities/tracked_item_entity.dart';
import '../../../warranty/presentation/providers/tracked_items_providers.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/spending_mood.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/transaction_split_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/usecases/amount_expression_evaluator.dart';
import '../../domain/usecases/smart_category_helper.dart';
import '../../domain/usecases/smart_transaction_classifier.dart';
import '../../domain/usecases/tag_parser.dart';
import '../providers/transaction_providers.dart';
import 'amount_calculator_keypad.dart';
import 'category_icon_helper.dart';
import 'spending_mood_icon_helper.dart';
import 'split_transaction_section.dart';
import 'transaction_image_picker_field.dart';

Future<bool?> showTransactionFormSheet(
  BuildContext context, {
  TransactionEntity? existing,
  TransactionKind? initialType,
  String? initialTitle,
  int? initialAmount,
  DateTime? initialOccurredAt,
  String? initialNote,
  String? initialImagePath,
}) {
  return Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute<bool>(
      builder: (_) => TransactionFormSheet(
        existing: existing,
        initialType: initialType,
        initialTitle: initialTitle,
        initialAmount: initialAmount,
        initialOccurredAt: initialOccurredAt,
        initialNote: initialNote,
        initialImagePath: initialImagePath,
      ),
    ),
  );
}

class TransactionFormSheet extends ConsumerStatefulWidget {
  const TransactionFormSheet({
    super.key,
    this.existing,
    this.initialType,
    this.initialTitle,
    this.initialAmount,
    this.initialOccurredAt,
    this.initialNote,
    this.initialImagePath,
  });

  final TransactionEntity? existing;
  final TransactionKind? initialType;
  final String? initialTitle;
  final int? initialAmount;
  final DateTime? initialOccurredAt;
  final String? initialNote;
  final String? initialImagePath;

  @override
  ConsumerState<TransactionFormSheet> createState() =>
      _TransactionFormSheetState();
}

class _TransactionFormSheetState extends ConsumerState<TransactionFormSheet> {
  final _titleController = TextEditingController();
  final _tagController = TextEditingController();
  Timer? _suggestionDebounce;
  String _debouncedTitle = '';
  final _noteController = TextEditingController();

  final _titleFocusNode = FocusNode();
  final _tagFocusNode = FocusNode();
  final _noteFocusNode = FocusNode();

  late TransactionKind _type;
  int? _selectedCategoryId;
  int? _selectedCardId;
  late DateTime _occurredAt;
  String _amountExpression = '';
  String? _imagePath;
  SpendingMood? _mood;
  bool _trackWarranty = false;
  TrackedItemKind _trackKind = TrackedItemKind.warranty;
  int _trackDurationDays = 365;
  bool _splitEnabled = false;
  final List<SplitDraftRow> _splitRows = [];
  PaylaterPaymentScheme _paylaterScheme = PaylaterPaymentScheme.single;
  PaylaterFeeMode _paylaterFeeMode = PaylaterFeeMode.flat;
  final _paylaterTenureController = TextEditingController(text: '3');
  final _paylaterFeeController = TextEditingController();
  bool _loadedExistingPaylater = false;
  bool _isExistingPaylaterInstallment = false;
  bool _isKeypadVisible = true;
  bool _isPickingImage = false;
  String? _errorMessage;
  bool _isSaving = false;
  bool _isSubmitting = false;
  final _amountFieldKey = GlobalKey();
  int _amountShakeToken = 0;
  bool _amountErrorHighlighted = false;

  static const _kFormDraftKey = 'mihuu_transaction_form_draft_v1';
  bool _draftRestored = false;
  bool _suggestedCardApplied = false;

  bool get _isFreshNewForm =>
      widget.existing == null &&
      widget.initialTitle == null &&
      widget.initialAmount == null &&
      widget.initialNote == null;

  void _saveDraftIfNeeded() {
    if (!_isFreshNewForm) return;
    final hasData = _amountExpression.isNotEmpty ||
        _titleController.text.trim().isNotEmpty ||
        _tagController.text.trim().isNotEmpty ||
        _noteController.text.trim().isNotEmpty;
    final prefs = ref.read(sharedPreferencesProvider);
    if (!hasData) {
      prefs.remove(_kFormDraftKey);
      return;
    }
    prefs.setString(
      _kFormDraftKey,
      jsonEncode({
        'type': _type.name,
        'amount': _amountExpression,
        'title': _titleController.text,
        'tag': _tagController.text,
        'note': _noteController.text,
        'categoryId': _selectedCategoryId,
        'cardId': _selectedCardId,
      }),
    );
  }

  void _restoreDraftIfPresent() {
    if (!_isFreshNewForm) return;
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(_kFormDraftKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final typeName = map['type'] as String?;
      if (typeName == TransactionKind.income.name) {
        _type = TransactionKind.income;
      }
      _amountExpression = (map['amount'] as String?) ?? '';
      _titleController.text = (map['title'] as String?) ?? '';
      _tagController.text = (map['tag'] as String?) ?? '';
      _noteController.text = (map['note'] as String?) ?? '';
      _selectedCategoryId = map['categoryId'] as int?;
      _selectedCardId = map['cardId'] as int?;
      _draftRestored = _amountExpression.isNotEmpty ||
          _titleController.text.isNotEmpty ||
          _noteController.text.isNotEmpty;
    } on FormatException catch (_) {
      prefs.remove(_kFormDraftKey);
    }
  }

  void _clearDraft() {
    if (!_isFreshNewForm) return;
    ref.read(sharedPreferencesProvider).remove(_kFormDraftKey);
  }

  late final DateTime _recentRangeStart;
  late final DateTime _recentRangeEnd;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _recentRangeStart = today.subtract(const Duration(days: 30));
    _recentRangeEnd = today.add(const Duration(days: 1));
    _titleFocusNode.addListener(_onTextFieldFocusChanged);
    _tagFocusNode.addListener(_onTextFieldFocusChanged);
    _noteFocusNode.addListener(_onTextFieldFocusChanged);
    _titleController.addListener(_saveDraftIfNeeded);
    _titleController.addListener(_onTitleChangedForSuggestion);
    _tagController.addListener(_saveDraftIfNeeded);
    _noteController.addListener(_saveDraftIfNeeded);

    final existing = widget.existing;
    if (existing != null) {
      _type = existing.type;
      _selectedCategoryId = existing.categoryId;
      _selectedCardId = existing.cardId;
      _occurredAt = existing.occurredAt;
      _titleController.text = existing.title;
      _amountExpression = existing.amount.toString();
      _tagController.text = existing.tag ?? '';
      _noteController.text = existing.note ?? '';
      _imagePath = existing.imagePath;
      _mood = SpendingMood.fromKey(existing.mood);
      if (existing.splits.isNotEmpty) {
        _splitEnabled = true;
        for (final split in existing.splits) {
          _splitRows.add(
            SplitDraftRow(
              categoryId: split.categoryId,
              amount: split.amount,
              note: split.note,
            ),
          );
        }
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadExistingPaylaterSchedule(existing);
      });
    } else {
      _type = widget.initialType ?? TransactionKind.expense;
      _occurredAt = widget.initialOccurredAt ?? DateTime.now();
      if (widget.initialTitle != null) {
        _titleController.text = widget.initialTitle!;
      }
      if (widget.initialImagePath != null &&
          widget.initialImagePath!.isNotEmpty) {
        _imagePath = widget.initialImagePath;
      }
      if (widget.initialAmount != null && widget.initialAmount! > 0) {
        _amountExpression = widget.initialAmount!.toString();
      }
      if (widget.initialNote != null) {
        _noteController.text = widget.initialNote!;
      }
      _restoreDraftIfPresent();
    }
  }

  Future<void> _loadExistingPaylaterSchedule(TransactionEntity existing) async {
    if (_loadedExistingPaylater) return;
    _loadedExistingPaylater = true;
    final entries = await ref
        .read(paylaterRepositoryProvider)
        .getEntriesForTransaction(existing.id);
    if (entries.isEmpty || !mounted) return;
    final totalEntries = entries.fold<int>(0, (sum, e) => sum + e.amount);
    final diffFee = totalEntries - existing.amount;
    final isInstallment = entries.length > 1 ||
        entries.any((e) => e.entryType == PaylaterEntryType.installment);
    setState(() {
      _isExistingPaylaterInstallment = isInstallment;
      if (isInstallment) {
        _paylaterScheme = PaylaterPaymentScheme.installment;
        _paylaterTenureController.text =
            (entries.first.installmentTotal ?? entries.length).toString();
        if (diffFee > 0) {
          _paylaterFeeMode = PaylaterFeeMode.flat;
          _paylaterFeeController.text = diffFee.toString();
        }
      } else {
        _paylaterScheme = PaylaterPaymentScheme.single;
      }
    });
  }

  void _onTitleChangedForSuggestion() {
    if (widget.existing != null) return;
    _suggestionDebounce?.cancel();
    _suggestionDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      final next = _titleController.text;
      if (next != _debouncedTitle) {
        setState(() => _debouncedTitle = next);
      }
    });
  }

  Widget _buildSmartSuggestionBar({
    required AsyncValue<List<CategoryEntity>> categoriesAsync,
    required AsyncValue<List<TransactionEntity>> historyAsync,
  }) {
    final categories = categoriesAsync.asData?.value;
    final history = historyAsync.asData?.value ?? const <TransactionEntity>[];
    if (categories == null || categories.isEmpty) return const SizedBox.shrink();

    final suggestion = SmartTransactionClassifier.suggest(
      title: _debouncedTitle,
      type: _type,
      categories: categories,
      history: history,
      now: _occurredAt,
    );
    if (suggestion == null || suggestion.confidence < 60) {
      return const SizedBox.shrink();
    }

    final chips = <Widget>[];
    final suggestedCat = categories
        .where((c) => c.id == suggestion.categoryId)
        .firstOrNull;
    if (suggestedCat != null && _selectedCategoryId != suggestedCat.id) {
      chips.add(
        MihuuChip(
          label: suggestedCat.name,
          icon: LucideIcons.sparkles,
          selected: false,
          onTap: () => setState(() => _selectedCategoryId = suggestedCat.id),
        ),
      );
    }

    final currentTag = _tagController.text.trim().toLowerCase();
    for (final rawTag in suggestion.suggestedTags) {
      final normalizedTag =
          rawTag.startsWith('#') ? rawTag.substring(1).trim() : rawTag.trim();
      if (normalizedTag.isEmpty) continue;
      if (currentTag.contains(normalizedTag.toLowerCase())) continue;
      chips.add(
        MihuuChip(
          label: '#$normalizedTag',
          selected: false,
          onTap: () {
            final existing = _tagController.text.trim();
            _tagController.text =
                existing.isEmpty ? '#$normalizedTag' : '$existing #$normalizedTag';
            setState(() {});
          },
        ),
      );
    }

    final canonical = suggestion.canonicalMerchantName;
    if (canonical != null && canonical.isNotEmpty) {
      chips.add(
        MihuuChip(
          label: canonical,
          icon: LucideIcons.wandSparkles,
          selected: false,
          onTap: () {
            _titleController.text = canonical;
            _titleController.selection = TextSelection.collapsed(
              offset: canonical.length,
            );
            setState(() => _debouncedTitle = canonical);
          },
        ),
      );
    }

    if (chips.isEmpty) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);
    final fieldRadius = (ds.buttonRadius * 0.85).clamp(12.0, 16.0);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(fieldRadius),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  LucideIcons.sparkles,
                  size: 13,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Saran cerdas',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.primary,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    suggestion.reason,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < chips.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    chips[i],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleFocusNode
      ..removeListener(_onTextFieldFocusChanged)
      ..dispose();
    _tagFocusNode
      ..removeListener(_onTextFieldFocusChanged)
      ..dispose();
    _noteFocusNode
      ..removeListener(_onTextFieldFocusChanged)
      ..dispose();
    _suggestionDebounce?.cancel();
    _titleController.removeListener(_saveDraftIfNeeded);
    _titleController.removeListener(_onTitleChangedForSuggestion);
    _tagController.removeListener(_saveDraftIfNeeded);
    _noteController.removeListener(_saveDraftIfNeeded);
    _titleController.dispose();
    _tagController.dispose();
    _noteController.dispose();
    _paylaterTenureController.dispose();
    _paylaterFeeController.dispose();
    for (final row in _splitRows) {
      row.dispose();
    }
    super.dispose();
  }

  void _onTextFieldFocusChanged() {
    final anyTextFocused = _titleFocusNode.hasFocus ||
        _tagFocusNode.hasFocus ||
        _noteFocusNode.hasFocus;
    if (anyTextFocused && _isKeypadVisible && mounted) {
      setState(() => _isKeypadVisible = false);
    }
  }

  void _dismissAllKeyboards() {
    FocusScope.of(context).unfocus();
    if (_isKeypadVisible) {
      setState(() => _isKeypadVisible = false);
    }
  }

  void _toggleKeypad() {
    FocusScope.of(context).unfocus();
    setState(() => _isKeypadVisible = !_isKeypadVisible);
  }

  void _onKeypadDigit(String digits) {
    setState(() {
      _errorMessage = null;
      if (_amountExpression.isEmpty && (digits == '0' || digits == '000')) {
        return;
      }
      // Prevent excessively long single operands that could overflow int.
      final lastOpIndex = _amountExpression.lastIndexOf(RegExp(r'[+\-×÷]'));
      final currentOperand = lastOpIndex == -1
          ? _amountExpression
          : _amountExpression.substring(lastOpIndex + 1);
      if (currentOperand.isEmpty && (digits == '0' || digits == '000')) {
        return;
      }
      if (_amountExpression.length < 13 || currentOperand.length + digits.length <= 13) {
        _amountExpression += digits;
      }
    });
    _saveDraftIfNeeded();
  }

  void _onKeypadOperator(String op) {
    setState(() {
      _errorMessage = null;
      if (_amountExpression.isEmpty) return;
      final lastChar = _amountExpression[_amountExpression.length - 1];
      if (AmountExpressionEvaluator.operators.contains(lastChar)) {
        _amountExpression =
            _amountExpression.substring(0, _amountExpression.length - 1) + op;
      } else {
        _amountExpression += op;
      }
    });
  }

  void _onKeypadBackspace() {
    if (_amountExpression.isEmpty) return;
    setState(() {
      _errorMessage = null;
      _amountExpression =
          _amountExpression.substring(0, _amountExpression.length - 1);
    });
    _saveDraftIfNeeded();
  }

  void _onKeypadClear() {
    setState(() {
      _errorMessage = null;
      _amountExpression = '';
    });
    _saveDraftIfNeeded();
  }

  void _onKeypadQuickAdd(int addAmount) {
    setState(() {
      _errorMessage = null;
      final current = _amountExpression.isEmpty
          ? 0
          : (AmountExpressionEvaluator.evaluatePreview(_amountExpression) ?? 0);
      final next = current + addAmount;
      if (next > 999999999999) return;
      _amountExpression = next.toString();
    });
    _saveDraftIfNeeded();
  }

  bool _evaluateIntoExpression() {
    if (_amountExpression.isEmpty) return true;
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    final result = AmountExpressionEvaluator.evaluate(_amountExpression);
    if (result == null) {
      setState(
        () => _errorMessage = isEn
            ? 'Check the amount expression (cannot divide by 0).'
            : 'Periksa hitungan nominal ya (tidak bisa bagi 0).',
      );
      return false;
    }
    if (result < 0) {
      setState(
        () => _errorMessage = isEn
            ? 'The calculated amount cannot be negative.'
            : 'Hasil hitungan tidak boleh minus ya.',
      );
      return false;
    }
    setState(() {
      _errorMessage = null;
      _amountExpression = result == 0 ? '' : result.toString();
    });
    return true;
  }

  void _onKeypadDone() {
    if (AmountExpressionEvaluator.hasOperator(_amountExpression)) {
      final ok = _evaluateIntoExpression();
      if (!ok) return;
    }
    setState(() => _isKeypadVisible = false);
  }

  Future<void> _pickImage() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _isKeypadVisible = false;
      _isPickingImage = true;
      _errorMessage = null;
    });
    try {
      final path = await ref
          .read(transactionImageDataSourceProvider)
          .pickAndPersistImage();
      if (mounted && path != null) {
        setState(() => _imagePath = path);
      }
    } on TransactionFailure catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    setState(() => _isKeypadVisible = false);
    final now = DateTime.now();
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    final picked = await showMihuuDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 2),
      title: isEn ? 'Select transaction date' : 'Pilih tanggal transaksi',
      isEn: isEn,
    );
    if (picked != null && mounted) {
      setState(
        () => _occurredAt = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _occurredAt.hour,
          _occurredAt.minute,
        ),
      );
    }
  }

  Future<void> _pickTime() async {
    FocusScope.of(context).unfocus();
    setState(() => _isKeypadVisible = false);
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    final picked = await showMihuuTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
      title: isEn ? 'Select transaction time' : 'Pilih waktu transaksi',
      isEn: isEn,
    );
    if (picked != null && mounted) {
      setState(
        () => _occurredAt = DateTime(
          _occurredAt.year,
          _occurredAt.month,
          _occurredAt.day,
          picked.hour,
          picked.minute,
        ),
      );
    }
  }

  Future<void> _openCategoryDrawer({
    required List<CategoryEntity> categories,
    required List<CategoryEntity> suggested,
  }) async {
    _dismissAllKeyboards();
    final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
    final ds = MihuuDesignSystem.of(context);
    final theme = Theme.of(context);
    final picked = await showModalBottomSheet<int>(
      context: context,
      useRootNavigator: true,
      backgroundColor: ds.cardBackground,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.72,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SheetDragHandle(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          isEn ? 'Select category' : 'Pilih kategori',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      MihuuIconButton(
                        icon: LucideIcons.x,
                        tooltip: isEn ? 'Close' : 'Tutup',
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                ),
                if (suggested.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.sparkles,
                          size: 13,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Rekomendasi jam ini',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: suggested.map((category) {
                        final selected = category.id == _selectedCategoryId;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: MihuuChip(
                            label: category.name,
                            icon: categoryIconFromKey(category.iconKey),
                            selected: selected,
                            onTap: () =>
                                Navigator.of(sheetContext).pop(category.id),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: categories.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (_, index) {
                      final category = categories[index];
                      final selected = category.id == _selectedCategoryId;
                      final chipColor = Color(category.colorHex);
                      return MihuuPressable(
                        onTap: () =>
                            Navigator.of(sheetContext).pop(category.id),
                        pressedScale: 0.985,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? chipColor.withValues(alpha: 0.28)
                                : theme.colorScheme.onSurface
                                    .withValues(alpha: 0.03),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? theme.colorScheme.onSurface
                                      .withValues(alpha: 0.3)
                                  : ds.cardBorder.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: chipColor.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  categoryIconFromKey(category.iconKey),
                                  size: 18,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  category.name,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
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
          ),
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _selectedCategoryId = picked);
      _saveDraftIfNeeded();
    }
  }

  Future<void> _openTagDrawer() async {
    _dismissAllKeyboards();
    final ds = MihuuDesignSystem.of(context);
    final theme = Theme.of(context);
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: ds.cardBackground,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final inset = MediaQuery.viewInsetsOf(sheetContext).bottom;
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + inset),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _SheetDragHandle(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Hashtag',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        MihuuIconButton(
                          icon: LucideIcons.check,
                          tooltip: ref.read(userProfileProvider).language ==
                                  AppLanguage.en
                              ? 'Done'
                              : 'Selesai',
                          onPressed: () => Navigator.of(sheetContext).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    MihuuTextField(
                      controller: _tagController,
                      label: ref.read(userProfileProvider).language ==
                              AppLanguage.en
                          ? 'Hashtag (optional)'
                          : 'Hashtag (opsional)',
                      hint: ref.read(userProfileProvider).language ==
                              AppLanguage.en
                          ? 'E.g. #discount #groceries #trip'
                          : 'Mis. #jastip #diskon #barengteman',
                      prefixIcon: LucideIcons.hash,
                      textCapitalization: TextCapitalization.none,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) {
                        setSheetState(() {});
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: TagParser.defaultSuggestions.map((tag) {
                        final active = TagParser.extractTags(
                          _tagController.text,
                        ).contains(tag);
                        return MihuuChip(
                          label: tag,
                          selected: active,
                          onTap: () {
                            final next = TagParser.toggleTagInText(
                              _tagController.text,
                              tag,
                            );
                            _tagController.text = next;
                            setSheetState(() {});
                            setState(() {});
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _focusAmountError() {
    final ctx = _amountFieldKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: 0.2,
    );
  }

  Future<void> _save({bool continueEntry = false}) async {
    if (_isSaving || _isSubmitting) return;
    _isSubmitting = true;
    try {
      await _performSave(continueEntry: continueEntry);
    } finally {
      _isSubmitting = false;
    }
  }

  Future<void> _performSave({bool continueEntry = false}) async {
    final amount = AmountExpressionEvaluator.evaluate(_amountExpression);
    if (amount == null && _amountExpression.isNotEmpty) {
      HapticFeedback.heavyImpact();
      setState(() {
        _errorMessage = 'Periksa hitungan nominal ya (tidak bisa bagi 0).';
        _amountShakeToken++;
        _amountErrorHighlighted = true;
      });
      _focusAmountError();
      return;
    }
    if (amount == null || amount <= 0) {
      HapticFeedback.heavyImpact();
      setState(() {
        _errorMessage = 'Nominal harus lebih dari Rp0 ya.';
        _amountShakeToken++;
        _amountErrorHighlighted = true;
      });
      _focusAmountError();
      return;
    }
    if (_amountErrorHighlighted) {
      setState(() => _amountErrorHighlighted = false);
    }

    // Duplicate Guard for newly created transactions (same amount & category within 15 min).
    if (widget.existing == null && _selectedCategoryId != null) {
      final duplicates = await ref
          .read(transactionRepositoryProvider)
          .findRecentDuplicates(
            amount: amount,
            categoryId: _selectedCategoryId!,
            referenceTime: _occurredAt,
            withinMinutes: 15,
          );
      if (duplicates.isNotEmpty && mounted) {
        final dup = duplicates.first;
        final isEn = ref.read(userProfileProvider).language.isEnglish;
        final timeStr =
            DateFormat('HH:mm', isEn ? 'en_US' : 'id_ID').format(
          dup.occurredAt.toLocal(),
        );
        final keepSaving = await showMihuuConfirmDialog(
          context,
          title: isEn ? 'Looks like a duplicate?' : 'Kayaknya catatan ganda?',
          message: isEn
              ? '"${dup.title}" for ${CurrencyFormatter.format(dup.amount)} is already recorded in the same category ($timeStr). Save this transaction anyway?'
              : 'Sudah ada "${dup.title}" sebesar ${CurrencyFormatter.format(dup.amount)} di kategori yang sama (pukul $timeStr). Tetap simpan transaksi ini?',
          cancelLabel: isEn ? 'Cancel' : 'Batal',
          confirmLabel: isEn ? 'Keep Saving' : 'Tetap Simpan',
          destructive: false,
        );
        if (!keepSaving) return;
      }
    }

    if (!mounted) return;
    if (widget.existing?.isSystemLocked == true) {
      final s = AppStrings.of(ref.read(userProfileProvider).language);
      setState(() {
        _errorMessage = s.paylaterPaymentEditBlocked;
      });
      return;
    }
    setState(() {
      _errorMessage = null;
      _isSaving = true;
      _amountExpression = amount.toString();
    });

    try {
      final splits = (_type == TransactionKind.expense && _splitEnabled)
          ? _splitRows.map((r) => r.toEntity()).toList()
          : const <TransactionSplitEntity>[];
      final rawTitle = _titleController.text.trim();
      final categories =
          ref.read(categoriesByTypeProvider(_type)).value ?? const [];
      final fallbackCategoryName = categories
          .where((c) => c.id == _selectedCategoryId)
          .map((c) => c.name)
          .firstOrNull;
      final isEn = ref.read(userProfileProvider).language == AppLanguage.en;
      final effectiveTitle = rawTitle.isNotEmpty
          ? rawTitle
          : (fallbackCategoryName ??
              (_type == TransactionKind.income
                  ? (isEn ? 'Income' : 'Pemasukan')
                  : (isEn ? 'Expense' : 'Pengeluaran')));
      final cards = ref.read(cardsListProvider).value ?? const <CardEntity>[];
      final selectedCard =
          cards.where((c) => c.id == _selectedCardId).firstOrNull;
      List<PaylaterEntryDraft>? paylaterEntries;
      var clearPaylaterEntries = false;
      if (_type == TransactionKind.expense &&
          selectedCard != null &&
          selectedCard.isPaylater) {
        final billingDay = (selectedCard.billingDay ?? 1).clamp(1, 31);
        final tenure = _paylaterScheme == PaylaterPaymentScheme.installment
            ? PaylaterSchemeSection.parseTenure(_paylaterTenureController.text)
            : 1;
        final feeRaw = _paylaterScheme == PaylaterPaymentScheme.installment
            ? PaylaterSchemeSection.parseFeeRaw(
                _paylaterFeeController.text,
                _paylaterFeeMode,
              )
            : 0;
        final installmentFee = _paylaterScheme ==
                PaylaterPaymentScheme.installment
            ? PaylaterBillingCalculator.computeInstallmentFee(
                principalAmount: amount,
                feeMode: _paylaterFeeMode,
                feeValue: feeRaw,
                tenureMonths: tenure,
              )
            : 0;
        final schedule = PaylaterBillingCalculator.buildSchedule(
          occurredAt: _occurredAt,
          billingDay: billingDay,
          principalAmount: amount,
          scheme: _paylaterScheme,
          tenureMonths: tenure,
          installmentFee: installmentFee,
        );
        paylaterEntries = schedule
            .map(
              (s) => (
                billingYear: s.cycle.year,
                billingMonth: s.cycle.month,
                amount: s.amount,
                principalAmount: s.principalAmount,
                interestFeeAmount: s.interestFeeAmount,
                entryType: s.entryType.name,
                installmentIndex: s.installmentIndex,
                installmentTotal: s.installmentTotal,
              ),
            )
            .toList();
      } else if (widget.existing != null) {
        // Clear any stale PayLater entries if moved to a non-PayLater card or income.
        clearPaylaterEntries = true;
      }
      final savedId = await ref.read(saveTransactionUseCaseProvider).call(
            id: widget.existing?.id,
            title: effectiveTitle,
            amount: amount,
            type: _type,
            categoryId: _selectedCategoryId ?? 0,
            cardId: _selectedCardId ?? 0,
            occurredAt: _occurredAt,
            note: _noteController.text,
            tag: _tagController.text,
            imagePath: _imagePath,
            mood: _type == TransactionKind.expense ? _mood?.storageKey : null,
            splits: splits,
            paylaterEntries: paylaterEntries,
            clearPaylaterEntries: clearPaylaterEntries,
          );
      final soundEnabled = ref.read(feedbackConfigProvider).masterSoundEnabled;
      if (_type == TransactionKind.income) {
        await ref
            .read(soundEffectsServiceProvider)
            .playCoinCling(enabled: soundEnabled);
      }
      if (_type == TransactionKind.expense) {
        final affectedCategories = <int>{
          if (_selectedCategoryId != null && _selectedCategoryId! > 0)
            _selectedCategoryId!,
          for (final s in splits)
            if (s.categoryId > 0) s.categoryId,
        };
        if (affectedCategories.isNotEmpty) {
          try {
            await ref
                .read(budgetAlertServiceProvider)
                .evaluateAndNotifyForExpense(
                  occurredAt: _occurredAt,
                  affectedCategoryIds: affectedCategories,
                  isEn: isEn,
                );
          } on Exception catch (_) {
            // Budget alerts must never block saving a transaction.
          }
        }
      }
      if (_type == TransactionKind.expense &&
          _trackWarranty &&
          widget.existing == null) {
        final expiry = _occurredAt.add(Duration(days: _trackDurationDays));
        final itemName = _titleController.text.trim().isEmpty
            ? 'Barang'
            : _titleController.text.trim();
        final trackedId = await ref.read(trackedItemsRepositoryProvider).addItem(
              transactionId: widget.existing?.id ?? savedId,
              name: itemName,
              kind: _trackKind,
              purchaseDate: _occurredAt,
              expiryDate: expiry,
              imagePath: _imagePath,
              note: _noteController.text,
            );
        await ref.read(notificationServiceProvider).scheduleItemReminder(
              itemId: trackedId,
              itemName: itemName,
              isWarranty: _trackKind == TrackedItemKind.warranty,
              expiryDate: expiry,
            );
      }
      _clearDraft();
      if (mounted) {
        final savedLabel = _titleController.text.trim().isEmpty
            ? CurrencyFormatter.format(amount)
            : '${_titleController.text.trim()} (${CurrencyFormatter.format(amount)})';
        final language = ref.read(userProfileProvider).language;
        final isExpense = _type == TransactionKind.expense;
        final isEditingExisting = widget.existing != null;
        final toastType =
            isExpense ? MihuuToastType.expense : MihuuToastType.income;
        final toastTitle = isEditingExisting
            ? (isExpense
                ? (language.isEnglish
                    ? 'Expense updated'
                    : 'Pengeluaran diperbarui')
                : (language.isEnglish
                    ? 'Income updated'
                    : 'Pemasukan diperbarui'))
            : (isExpense
                ? (language.isEnglish
                    ? 'Expense saved'
                    : 'Pengeluaran tersimpan')
                : (language.isEnglish
                    ? 'Income saved'
                    : 'Pemasukan tersimpan'));

        if (continueEntry && !isEditingExisting) {
          setState(() {
            _amountExpression = '';
            _titleController.clear();
            _noteController.clear();
            _tagController.clear();
            _imagePath = null;
            _mood = null;
            _trackWarranty = false;
            _splitEnabled = false;
            for (final row in _splitRows) {
              row.dispose();
            }
            _splitRows.clear();
            _errorMessage = null;
            _isSaving = false;
            _isKeypadVisible = true;
          });
          showMihuuToast(
            context,
            AppStrings.of(language).txFormSavedContinue(savedLabel),
            title: toastTitle,
            type: toastType,
          );
        } else {
          showMihuuToast(
            context,
            savedLabel,
            title: toastTitle,
            type: toastType,
          );
          Navigator.of(context).pop(true);
        }
      }
    } on TransactionFailure catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message;
          _isSaving = false;
        });
      }
    } on Exception catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Gagal menyimpan transaksi. Coba lagi ya.';
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isEditing = widget.existing != null;
    final categoriesAsync = ref.watch(categoriesByTypeProvider(_type));
    final cardsAsync = ref.watch(cardsListProvider);
    final now = DateTime.now();
    final recent30DaysAsync = ref.watch(
      transactionsInRangeProvider(
        start: _recentRangeStart,
        end: _recentRangeEnd,
      ),
    );
    final recent30Days = recent30DaysAsync.value ?? const <TransactionEntity>[];
    final sameTypeRecent = recent30Days
        .where((tx) => tx.type == _type)
        .toList(growable: false);
    if (!isEditing &&
        !_suggestedCardApplied &&
        _selectedCardId == null &&
        sameTypeRecent.isNotEmpty) {
      final suggestedCard = SmartCategoryHelper.suggestCardId(
        recentTransactions: sameTypeRecent,
        hour: now.hour,
      );
      if (suggestedCard != null) {
        _suggestedCardApplied = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _selectedCardId == null) {
            setState(() => _selectedCardId = suggestedCard);
          }
        });
      }
    }
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isIncome = _type == TransactionKind.income;
    final accentColor = isIncome ? ds.incomeColor : ds.expenseColor;
    final accentSurface = isIncome ? ds.incomeSurface : ds.expenseSurface;
    final hasOperator =
        AmountExpressionEvaluator.hasOperator(_amountExpression);
    final previewAmount = hasOperator
        ? AmountExpressionEvaluator.evaluatePreview(_amountExpression)
        : null;
    final profile = ref.watch(userProfileProvider);
    final s = AppStrings.of(profile.language);
    final dateFormat = DateFormat('d MMM yyyy', profile.language.localeCode);
    final timeFormat = DateFormat('HH:mm', profile.language.localeCode);
    final effectiveAmount =
        previewAmount ?? AmountExpressionEvaluator.evaluate(_amountExpression);
    final realityCheckText = (_type == TransactionKind.expense &&
            profile.realityCheckEnabled &&
            effectiveAmount != null)
        ? RealityCheckHelper.formatEquivalent(
            amount: effectiveAmount,
            label: profile.realityCheckLabel,
            unitPrice: profile.realityCheckUnitPrice,
          )
        : null;
    final showDockedKeypad = _isKeypadVisible && bottomInset == 0;
    final showStickyActions = !showDockedKeypad && bottomInset == 0;

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: isEditing ? s.txFormEditTitle : s.txFormNewTitle,
            showBack: true,
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _dismissAllKeyboards,
              child: SafeArea(
                top: false,
                bottom: false,
                child: NotificationListener<ScrollStartNotification>(
                  onNotification: (notification) {
                    if (notification.dragDetails != null && _isKeypadVisible) {
                      setState(() => _isKeypadVisible = false);
                    }
                    return false;
                  },
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_draftRestored) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(
                                (ds.buttonRadius * 0.85).clamp(12.0, 16.0),
                              ),
                              border: Border.all(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.24),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  LucideIcons.history,
                                  size: 16,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    s.txFormDraftRestored,
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                MihuuPressable(
                                  onTap: () {
                                    _clearDraft();
                                    setState(() {
                                      _draftRestored = false;
                                      _amountExpression = '';
                                      _titleController.clear();
                                      _tagController.clear();
                                      _noteController.clear();
                                    });
                                  },
                                  child: Text(
                                    s.txFormDiscard,
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      color: ds.expenseColor,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        _TypeToggleBar(
                          selected: _type,
                          s: s,
                          onChanged: (next) {
                            if (next == _type) return;
                            HapticFeedback.selectionClick();
                            setState(() {
                              _type = next;
                              _selectedCategoryId = null;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        ShakeErrorWrapper(
                          key: _amountFieldKey,
                          shakeToken: _amountShakeToken,
                          highlighted: _amountErrorHighlighted,
                          borderRadius: (ds.cardRadius * 0.85).clamp(14.0, 22.0),
                          child: _AmountDisplayCard(
                            expression: _amountExpression,
                            previewAmount: previewAmount,
                            hasOperator: hasOperator,
                            isActive: _isKeypadVisible,
                            accentColor: accentColor,
                            accentSurface: accentSurface,
                            realityCheckText: realityCheckText,
                            s: s,
                            onTap: () {
                              if (_amountErrorHighlighted) {
                                setState(() => _amountErrorHighlighted = false);
                              }
                              _toggleKeypad();
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                        _FormSectionCard(
                          children: [
                            _FormSectionLabel(label: s.filterCategory),
                            const SizedBox(height: 8),
                        categoriesAsync.when(
                          loading: () => const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: MihuuLoader(size: 18, strokeWidth: 2),
                            ),
                          ),
                          error: (_, _) =>
                              Text(s.txFormCategoryLoadError),
                          data: (rawCategories) {
                            final categories =
                                SmartCategoryHelper.sortCategories(
                              categories: rawCategories,
                              last30DaysTransactions: sameTypeRecent,
                              adaptive: profile.adaptiveCategorySort,
                              manualOrder: profile.manualCategoryOrder,
                            );
                            final suggested = isEditing
                                ? const <CategoryEntity>[]
                                : SmartCategoryHelper.suggestForHour(
                                    categories: rawCategories,
                                    recentTransactions: sameTypeRecent,
                                    hour: now.hour,
                                    limit: 5,
                                  );
                            if (categories.isNotEmpty &&
                                (_selectedCategoryId == null ||
                                    !categories.any(
                                        (c) => c.id == _selectedCategoryId))) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted && _selectedCategoryId == null) {
                                  setState(() =>
                                      _selectedCategoryId =
                                          categories.first.id);
                                }
                              });
                            }
                            if (profile.categoryAsDrawer) {
                              final selectedCategory = categories
                                  .where((c) => c.id == _selectedCategoryId)
                                  .firstOrNull;
                              final chipColor = selectedCategory != null
                                  ? Color(selectedCategory.colorHex)
                                  : theme.colorScheme.primary;
                              return MihuuPressable(
                                onTap: () => _openCategoryDrawer(
                                  categories: categories,
                                  suggested: suggested,
                                ),
                                pressedScale: 0.985,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: chipColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(
                                      (ds.buttonRadius * 0.85).clamp(12.0, 16.0),
                                    ),
                                    border: Border.all(
                                      color: ds.cardBorder
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      if (selectedCategory != null) ...[
                                        Container(
                                          width: 30,
                                          height: 30,
                                          decoration: BoxDecoration(
                                            color: chipColor.withValues(
                                              alpha: 0.25,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(9),
                                          ),
                                          child: Icon(
                                            categoryIconFromKey(
                                              selectedCategory.iconKey,
                                            ),
                                            size: 16,
                                            color: theme.colorScheme.onSurface,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                      ],
                                      Expanded(
                                        child: Text(
                                          selectedCategory?.name ??
                                              s.txFormSelectCategory,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        LucideIcons.chevronRight,
                                        size: 18,
                                        color: theme
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (suggested.isNotEmpty) ...[
                                  Row(
                                    children: [
                                      Icon(
                                        LucideIcons.sparkles,
                                        size: 13,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        s.txFormSuggestedNow,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: suggested.map((category) {
                                        final selected =
                                            category.id == _selectedCategoryId;
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(right: 8),
                                          child: MihuuChip(
                                            label: category.name,
                                            icon: categoryIconFromKey(
                                              category.iconKey,
                                            ),
                                            selected: selected,
                                            onTap: () {
                                              _dismissAllKeyboards();
                                              setState(
                                                () => _selectedCategoryId =
                                                    category.id,
                                              );
                                              _saveDraftIfNeeded();
                                            },
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                ],
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: categories.map((category) {
                                      final selected =
                                          category.id == _selectedCategoryId;
                                      final chipColor =
                                          Color(category.colorHex);
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8),
                                        child: MihuuChip(
                                          label: category.name,
                                          icon: categoryIconFromKey(
                                            category.iconKey,
                                          ),
                                          selected: selected,
                                          selectedBackground:
                                              chipColor.withValues(alpha: 0.62),
                                          selectedForeground:
                                              theme.colorScheme.onSurface,
                                          unselectedBackground:
                                              chipColor.withValues(alpha: 0.16),
                                          selectedBorderColor: theme
                                              .colorScheme.onSurface
                                              .withValues(alpha: 0.35),
                                          onTap: () {
                                            _dismissAllKeyboards();
                                            setState(
                                              () => _selectedCategoryId =
                                                  category.id,
                                            );
                                          },
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _FormSectionLabel(label: s.filterWallet),
                        const SizedBox(height: 8),
                        cardsAsync.when(
                          loading: () => const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: MihuuLoader(size: 18, strokeWidth: 2),
                            ),
                          ),
                          error: (_, _) => Text(s.txFormCardLoadError),
                          data: (cards) {
                            if (cards.isNotEmpty &&
                                (_selectedCardId == null ||
                                    !cards.any(
                                        (c) => c.id == _selectedCardId))) {
                              final defaultCard = cards.first;
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted &&
                                    (_selectedCardId == null ||
                                        !cards.any(
                                            (c) => c.id == _selectedCardId))) {
                                  setState(
                                    () => _selectedCardId = defaultCard.id,
                                  );
                                }
                              });
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: cards.map((card) {
                                      final selected =
                                          card.id == _selectedCardId;
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(right: 10),
                                        child: _WalletChipCard(
                                          name: card.name,
                                          icon: cardIconFromKey(card.iconKey),
                                          color: Color(card.colorHex),
                                          selected: selected,
                                          onTap: () {
                                            _dismissAllKeyboards();
                                            setState(
                                              () => _selectedCardId = card.id,
                                            );
                                          },
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                ),
                                if (_type == TransactionKind.expense)
                                  Builder(
                                    builder: (context) {
                                      final activeCard = cards
                                          .where(
                                            (c) => c.id == _selectedCardId,
                                          )
                                          .firstOrNull;
                                      if (activeCard == null ||
                                          !activeCard.isPaylater) {
                                        return const SizedBox.shrink();
                                      }
                                      final previewAmount =
                                          AmountExpressionEvaluator.evaluate(
                                                _amountExpression,
                                              ) ??
                                              0;
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 12),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            if (_isExistingPaylaterInstallment)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 8,
                                                ),
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .primary
                                                        .withValues(
                                                          alpha: 0.08,
                                                        ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      10,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        LucideIcons.info,
                                                        size: 14,
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .primary,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Expanded(
                                                        child: Text(
                                                          s.paylaterInstallmentEditNotice,
                                                          style: Theme.of(
                                                            context,
                                                          )
                                                              .textTheme
                                                              .bodySmall
                                                              ?.copyWith(
                                                                color: Theme.of(
                                                                  context,
                                                                )
                                                                    .colorScheme
                                                                    .onSurfaceVariant,
                                                              ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            PaylaterSchemeSection(
                                              card: activeCard,
                                              occurredAt: _occurredAt,
                                              principalAmount: previewAmount,
                                              scheme: _paylaterScheme,
                                              tenureController:
                                                  _paylaterTenureController,
                                              feeController:
                                                  _paylaterFeeController,
                                              feeMode: _paylaterFeeMode,
                                              onSchemeChanged: (next) =>
                                                  setState(
                                                () => _paylaterScheme = next,
                                              ),
                                              onTenureQuickTap: (preset) =>
                                                  setState(() {
                                                _paylaterTenureController.text =
                                                    preset.toString();
                                              }),
                                              onFeeModeChanged: (next) =>
                                                  setState(() {
                                                _paylaterFeeMode = next;
                                                _paylaterFeeController.clear();
                                              }),
                                              onChanged: () => setState(() {}),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        MihuuTextField(
                          controller: _titleController,
                          focusNode: _titleFocusNode,
                          label: s.txFormTitleLabel,
                          hint: s.txFormTitleHint,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                        ),
                        if (widget.existing == null &&
                            _debouncedTitle.trim().length >= 2)
                          _buildSmartSuggestionBar(
                            categoriesAsync: categoriesAsync,
                            historyAsync: recent30DaysAsync,
                          ),
                        const SizedBox(height: 16),
                        _RelativeDateChips(
                          selectedDate: _occurredAt,
                          s: s,
                          onSelect: (date) {
                            _dismissAllKeyboards();
                            setState(() => _occurredAt = date);
                          },
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: MihuuButton(
                                label: dateFormat.format(_occurredAt),
                                icon: LucideIcons.calendar,
                                variant: MihuuButtonVariant.secondary,
                                alignment: Alignment.centerLeft,
                                expand: true,
                                height: 48,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                onPressed: _pickDate,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: MihuuButton(
                                label: timeFormat.format(_occurredAt),
                                icon: LucideIcons.clock,
                                variant: MihuuButtonVariant.secondary,
                                alignment: Alignment.centerLeft,
                                expand: true,
                                height: 48,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                onPressed: _pickTime,
                              ),
                            ),
                          ],
                        ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _FormSectionCard(
                          children: [
                            AnimatedSize(
                              duration: const Duration(milliseconds: 280),
                              curve: const Cubic(0.22, 1, 0.36, 1),
                              alignment: Alignment.topCenter,
                              child: _type == TransactionKind.expense
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _FormSectionLabel(
                                          label: s.txFormMoodLabel,
                                        ),
                                        const SizedBox(height: 8),
                                        SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: Row(
                                            children: SpendingMood.values
                                                .map((mood) {
                                              final selected = _mood == mood;
                                              final moodColor =
                                                  spendingMoodColor(mood);
                                              return Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 8,
                                                ),
                                                child: MihuuChip(
                                                  label: mood.label,
                                                  icon: spendingMoodIcon(mood),
                                                  selected: selected,
                                                  selectedBackground: moodColor
                                                      .withValues(alpha: 0.2),
                                                  selectedForeground: moodColor,
                                                  unselectedBackground:
                                                      moodColor.withValues(
                                                    alpha: 0.07,
                                                  ),
                                                  selectedBorderColor:
                                                      moodColor,
                                                  onTap: () {
                                                    _dismissAllKeyboards();
                                                    setState(
                                                      () => _mood = selected
                                                          ? null
                                                          : mood,
                                                    );
                                                  },
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                      ],
                                    )
                                  : const SizedBox(width: double.infinity),
                            ),
                            _FormSectionLabel(label: s.txFormTagLabel),
                            const SizedBox(height: 8),
                            MihuuPressable(
                              onTap: _openTagDrawer,
                              pressedScale: 0.985,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.03),
                                  borderRadius: BorderRadius.circular(
                                    (ds.buttonRadius * 0.85).clamp(12.0, 16.0),
                                  ),
                                  border: Border.all(
                                    color: ds.cardBorder.withValues(alpha: 0.6),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: _tagController.text
                                                .trim()
                                                .isNotEmpty
                                            ? theme.colorScheme.primary
                                                .withValues(alpha: 0.14)
                                            : theme.colorScheme.onSurface
                                                .withValues(alpha: 0.06),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        LucideIcons.hash,
                                        size: 16,
                                        color: _tagController.text
                                                .trim()
                                                .isNotEmpty
                                            ? theme.colorScheme.primary
                                            : theme
                                                .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _tagController.text.trim().isEmpty
                                            ? s.txFormTagHint
                                            : _tagController.text.trim(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: _tagController.text.trim().isEmpty
                                              ? theme.colorScheme.onSurfaceVariant
                                              : theme.colorScheme.onSurface,
                                          fontWeight:
                                              _tagController.text.trim().isEmpty
                                                  ? FontWeight.w500
                                                  : FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TransactionImagePickerField(
                              imagePath: _imagePath,
                              isPicking: _isPickingImage,
                              onPick: _pickImage,
                              onRemove: () {
                                _dismissAllKeyboards();
                                setState(() => _imagePath = null);
                              },
                            ),
                            const SizedBox(height: 14),
                            MihuuTextField(
                              controller: _noteController,
                              focusNode: _noteFocusNode,
                              label: s.txFormNoteLabel,
                              hint: s.txFormNoteHint,
                              maxLines: 2,
                              textCapitalization: TextCapitalization.sentences,
                            ),
                          ],
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 280),
                          curve: const Cubic(0.22, 1, 0.36, 1),
                          alignment: Alignment.topCenter,
                          child: _type == TransactionKind.expense &&
                                  ((categoriesAsync.value?.length ?? 0) >= 2 ||
                                      widget.existing == null)
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: _FormSectionCard(
                                    children: [
                                      if ((categoriesAsync.value?.length ??
                                              0) >=
                                          2)
                                        SplitTransactionSection(
                                          enabled: _splitEnabled,
                                          totalAmount: effectiveAmount ?? 0,
                                          categories: categoriesAsync.value!,
                                          rows: _splitRows,
                                          onToggle: () {
                                            final categories =
                                                categoriesAsync.value!;
                                            _dismissAllKeyboards();
                                            setState(() {
                                              _splitEnabled = !_splitEnabled;
                                              if (_splitEnabled &&
                                                  _splitRows.isEmpty) {
                                                final total =
                                                    effectiveAmount ?? 0;
                                                final half = total ~/ 2;
                                                _splitRows.add(
                                                  SplitDraftRow(
                                                    categoryId:
                                                        _selectedCategoryId ??
                                                            categories[0].id,
                                                    amount: half,
                                                  ),
                                                );
                                                _splitRows.add(
                                                  SplitDraftRow(
                                                    categoryId:
                                                        categories[1].id,
                                                    amount: total - half,
                                                  ),
                                                );
                                              }
                                            });
                                          },
                                          onAddRow: () {
                                            final categories =
                                                categoriesAsync.value!;
                                            setState(() {
                                              _splitRows.add(
                                                SplitDraftRow(
                                                  categoryId:
                                                      categories.first.id,
                                                ),
                                              );
                                            });
                                          },
                                          onRemoveRow: (idx) {
                                            setState(() {
                                              final removed =
                                                  _splitRows.removeAt(idx);
                                              removed.dispose();
                                            });
                                          },
                                          onChanged: () => setState(() {}),
                                        ),
                                      if ((categoriesAsync.value?.length ??
                                                  0) >=
                                              2 &&
                                          widget.existing == null)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 14,
                                          ),
                                          child: Divider(
                                            height: 1,
                                            thickness: 1,
                                            color: ds.cardBorder
                                                .withValues(alpha: 0.45),
                                          ),
                                        ),
                                      if (widget.existing == null)
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            MihuuPressable(
                                              onTap: () {
                                                _dismissAllKeyboards();
                                                setState(
                                                  () => _trackWarranty =
                                                      !_trackWarranty,
                                                );
                                              },
                                              pressedScale: 0.99,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 2,
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 34,
                                              height: 34,
                                              decoration: BoxDecoration(
                                                color: _trackWarranty
                                                    ? theme.colorScheme.primary
                                                        .withValues(alpha: 0.14)
                                                    : theme
                                                        .colorScheme.onSurface
                                                        .withValues(
                                                            alpha: 0.06),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Icon(
                                                LucideIcons.shieldCheck,
                                                size: 17,
                                                color: _trackWarranty
                                                    ? theme.colorScheme.primary
                                                    : theme.colorScheme
                                                        .onSurfaceVariant,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                s.txFormTrackWarranty,
                                                style: theme
                                                    .textTheme.labelLarge
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            _FormTogglePill(
                                              active: _trackWarranty,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (_trackWarranty) ...[
                                      const SizedBox(height: 12),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          MihuuChip(
                                            label: s.txFormWarranty,
                                            icon: LucideIcons.shieldCheck,
                                            selected: _trackKind ==
                                                TrackedItemKind.warranty,
                                            onTap: () => setState(() {
                                              _trackKind =
                                                  TrackedItemKind.warranty;
                                              _trackDurationDays = 365;
                                            }),
                                          ),
                                          MihuuChip(
                                            label: s.txFormRestock,
                                            icon: LucideIcons.refreshCw,
                                            selected: _trackKind ==
                                                TrackedItemKind.restock,
                                            onTap: () => setState(() {
                                              _trackKind =
                                                  TrackedItemKind.restock;
                                              _trackDurationDays = 60;
                                            }),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          (
                                            label: s.txFormDuration30d,
                                            days: 30,
                                          ),
                                          (
                                            label: s.txFormDuration60d,
                                            days: 60,
                                          ),
                                          (
                                            label: s.txFormDuration6m,
                                            days: 180,
                                          ),
                                          (
                                            label: s.txFormDuration1y,
                                            days: 365,
                                          ),
                                        ].map((opt) {
                                          return MihuuChip(
                                            label: opt.label,
                                            selected:
                                                _trackDurationDays == opt.days,
                                            onTap: () => setState(
                                              () => _trackDurationDays =
                                                  opt.days,
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ],
                                ),
                                    ],
                                  ),
                                )
                              : const SizedBox(width: double.infinity),
                        ),
                        if (_errorMessage != null) ...[
                          const SizedBox(height: 12),
                          _FormErrorBanner(message: _errorMessage!),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: showStickyActions
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      color: ds.cardBackground,
                      border: Border(
                        top: BorderSide(
                          color: ds.cardBorder.withValues(alpha: 0.7),
                          width: 1,
                        ),
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                        child: isEditing
                            ? MihuuButton(
                                label: s.txFormSaveChanges,
                                height: 50,
                                expand: true,
                                onPressed: _isSaving ? null : () => _save(),
                              )
                            : Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: MihuuButton(
                                      label: s.txFormSaveAndMore,
                                      variant: MihuuButtonVariant.secondary,
                                      height: 50,
                                      onPressed: _isSaving
                                          ? null
                                          : () => _save(continueEntry: true),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    flex: 3,
                                    child: MihuuButton(
                                      label: s.txFormSave,
                                      height: 50,
                                      onPressed:
                                          _isSaving ? null : () => _save(),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: showDockedKeypad
                ? AmountCalculatorKeypad(
                    accentColor: accentColor,
                    accentSurface: accentSurface,
                    showEquals: hasOperator,
                    onDigit: _onKeypadDigit,
                    onOperator: _onKeypadOperator,
                    onBackspace: _onKeypadBackspace,
                    onClear: _onKeypadClear,
                    onEvaluate: _evaluateIntoExpression,
                    onDone: _onKeypadDone,
                    onQuickAdd: _onKeypadQuickAdd,
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _RelativeDateChips extends StatelessWidget {
  const _RelativeDateChips({
    required this.selectedDate,
    required this.s,
    required this.onSelect,
  });

  final DateTime selectedDate;
  final AppStrings s;
  final ValueChanged<DateTime> onSelect;

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        MihuuChip(
          label: s.txFormToday,
          selected: _isSameDay(selectedDate, today),
          onTap: () => onSelect(today),
        ),
        MihuuChip(
          label: s.txFormYesterday,
          selected: _isSameDay(selectedDate, yesterday),
          onTap: () => onSelect(yesterday),
        ),
        MihuuChip(
          label: s.txFormTwoDaysAgo,
          selected: _isSameDay(selectedDate, twoDaysAgo),
          onTap: () => onSelect(twoDaysAgo),
        ),
      ],
    );
  }
}

class _AmountDisplayCard extends StatelessWidget {
  const _AmountDisplayCard({
    required this.expression,
    required this.previewAmount,
    required this.hasOperator,
    required this.isActive,
    required this.accentColor,
    required this.accentSurface,
    this.realityCheckText,
    required this.s,
    required this.onTap,
  });

  final String expression;
  final int? previewAmount;
  final bool hasOperator;
  final bool isActive;
  final Color accentColor;
  final Color accentSurface;
  final String? realityCheckText;
  final AppStrings s;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final radius = (ds.cardRadius * 0.85).clamp(14.0, 22.0);
    final formatted = AmountExpressionEvaluator.formatExpression(expression);

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.985,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: const Cubic(0.22, 1, 0.36, 1),
        decoration: BoxDecoration(
          color: accentSurface.withValues(alpha: 0.58),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: accentColor.withValues(alpha: isActive ? 0.65 : 0.22),
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.txDetailAmount,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isActive
                            ? LucideIcons.x
                            : LucideIcons.calculator,
                        size: 15,
                        color: accentColor.withValues(alpha: 0.8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isActive ? s.txFormHideKeypad : s.txFormShowKeypad,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accentColor.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'Rp ',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: accentColor.withValues(alpha: 0.72),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      formatted.isEmpty ? '0' : formatted,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        color: formatted.isEmpty
                            ? accentColor.withValues(alpha: 0.35)
                            : accentColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              if (hasOperator && previewAmount != null) ...[
                const SizedBox(height: 2),
                Text(
                  '= ${CurrencyFormatter.format(previewAmount!)}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
              if (realityCheckText != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      LucideIcons.coffee,
                      size: 13,
                      color: accentColor.withValues(alpha: 0.8),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        realityCheckText!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accentColor.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeToggleBar extends StatelessWidget {
  const _TypeToggleBar({
    required this.selected,
    required this.s,
    required this.onChanged,
  });

  final TransactionKind selected;
  final AppStrings s;
  final ValueChanged<TransactionKind> onChanged;

  static const _duration = Duration(milliseconds: 280);
  static const _curve = Cubic(0.22, 1, 0.36, 1);

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final outerRadius = (ds.buttonRadius * 0.95).clamp(12.0, 18.0);
    final innerRadius = (outerRadius - 4).clamp(8.0, 14.0);
    final isExpense = selected == TransactionKind.expense;
    final activeColor = isExpense ? ds.expenseColor : ds.incomeColor;
    final activeBackground = isExpense ? ds.expenseSurface : ds.incomeSurface;

    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: ds.cardBackground.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(outerRadius),
        border: Border.all(color: ds.cardBorder.withValues(alpha: 0.55)),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: _duration,
            curve: _curve,
            alignment:
                isExpense ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1.0,
              child: AnimatedContainer(
                duration: _duration,
                curve: _curve,
                decoration: BoxDecoration(
                  color: activeBackground,
                  borderRadius: BorderRadius.circular(innerRadius),
                  border: Border.all(
                    color: activeColor.withValues(alpha: 0.25),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.14),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _ToggleSegment(
                  label: s.filterExpense,
                  icon: LucideIcons.arrowUpRight,
                  isSelected: isExpense,
                  activeColor: ds.expenseColor,
                  onTap: () => onChanged(TransactionKind.expense),
                ),
              ),
              Expanded(
                child: _ToggleSegment(
                  label: s.filterIncome,
                  icon: LucideIcons.arrowDownLeft,
                  isSelected: !isExpense,
                  activeColor: ds.incomeColor,
                  onTap: () => onChanged(TransactionKind.income),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToggleSegment extends StatelessWidget {
  const _ToggleSegment({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final targetColor =
        isSelected ? activeColor : theme.colorScheme.onSurfaceVariant;

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.96,
      child: Center(
        child: TweenAnimationBuilder<Color?>(
          duration: _TypeToggleBar._duration,
          curve: _TypeToggleBar._curve,
          tween: ColorTween(end: targetColor),
          builder: (context, color, _) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: isSelected ? 1.08 : 0.95,
                  duration: _TypeToggleBar._duration,
                  curve: _TypeToggleBar._curve,
                  child: Icon(
                    icon,
                    size: 16,
                    color: color,
                  ),
                ),
                const SizedBox(width: 6),
                AnimatedDefaultTextStyle(
                  duration: _TypeToggleBar._duration,
                  curve: _TypeToggleBar._curve,
                  style: (theme.textTheme.labelLarge ?? const TextStyle())
                      .copyWith(
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: color,
                  ),
                  child: Text(label),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    final radius = (ds.cardRadius * 0.92).clamp(14.0, 22.0);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ds.cardBackground.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: ds.cardBorder.withValues(alpha: 0.6),
          width: ds.borderWidth > 1.5 ? ds.borderWidth : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _FormSectionLabel extends StatelessWidget {
  const _FormSectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _FormTogglePill extends StatelessWidget {
  const _FormTogglePill({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: 42,
      height: 24,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: active
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurface.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        alignment: active ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: active ? ds.onPrimarySafe : ds.cardBackground,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _FormErrorBanner extends StatelessWidget {
  const _FormErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final radius = (ds.buttonRadius * 0.85).clamp(12.0, 16.0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: theme.colorScheme.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: theme.colorScheme.error.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(
            LucideIcons.circleAlert,
            size: 17,
            color: theme.colorScheme.error,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetDragHandle extends StatelessWidget {
  const _SheetDragHandle();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Container(
        width: 36,
        height: 4,
        margin: const EdgeInsets.only(top: 10, bottom: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _WalletChipCard extends StatelessWidget {
  const _WalletChipCard({
    required this.name,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deeper = Color.lerp(color, Colors.black, 0.22) ?? color;
    final lighter = Color.lerp(color, Colors.white, 0.12) ?? color;
    final fgColor = selected
        ? (ThemeData.estimateBrightnessForColor(color) == Brightness.dark
            ? Colors.white
            : const Color(0xFF18181B))
        : theme.colorScheme.onSurface.withValues(alpha: 0.85);
    final iconColor = selected ? fgColor : color;

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.96,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: selected
                ? [lighter, color, deeper]
                : [
                    color.withValues(alpha: 0.15),
                    color.withValues(alpha: 0.05),
                  ],
          ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? lighter.withValues(alpha: 0.65)
                : color.withValues(alpha: 0.24),
            width: 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: iconColor,
            ),
            const SizedBox(width: 7),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: fgColor,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
