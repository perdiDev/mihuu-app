import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/widgets/detent_budget_slider.dart';
import '../../../../core/widgets/mihuu_date_picker.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../categories/presentation/widgets/category_form_sheet.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/widgets/category_icon_helper.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../providers/budget_providers.dart';

extension _BudgetPeriodKindLabel on BudgetPeriodKind {
  String labelOf(AppStrings s, {required bool isEn}) => switch (this) {
        BudgetPeriodKind.daily => s.budgetPeriodDaily,
        BudgetPeriodKind.weekly => isEn ? 'Weekly' : 'Mingguan',
        BudgetPeriodKind.monthly => s.budgetPeriodMonthly,
        BudgetPeriodKind.yearly => s.budgetPeriodYearly,
        BudgetPeriodKind.customDays => s.budgetPeriodCustom,
        BudgetPeriodKind.range => s.budgetDateRangeLabel,
      };
}

const _kSelectablePeriodKinds = [
  BudgetPeriodKind.daily,
  BudgetPeriodKind.weekly,
  BudgetPeriodKind.monthly,
  BudgetPeriodKind.yearly,
  BudgetPeriodKind.customDays,
];

class BudgetFormRouteArgs {
  const BudgetFormRouteArgs({
    this.existing,
  });

  final BudgetEntity? existing;
}

class BudgetFormScreen extends ConsumerStatefulWidget {
  const BudgetFormScreen({
    super.key,
    this.existing,
  });

  final BudgetEntity? existing;

  @override
  ConsumerState<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends ConsumerState<BudgetFormScreen> {
  static const _quickPresets = [100000, 250000, 500000, 1000000, 2000000];

  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late final TextEditingController _amountController;
  late final TextEditingController _customDaysController;

  final Set<int> _selectedCategoryIds = {};
  String _selectedIconKey = 'wallet';
  int? _selectedColorHex;
  BudgetPeriodKind _periodKind = BudgetPeriodKind.monthly;
  bool _useCustomRange = false;
  bool _noEndDate = true;
  bool _alertEnabled = true;
  int _alertThresholdPercent = 80;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  bool _saving = false;
  String? _errorText;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final initialTitle = existing?.title ?? '';
    final initialNote = existing?.note ?? '';
    final initialIconKey = existing?.iconKey ?? 'wallet';
    final initialAmount = existing?.inputAmount;
    final initialCustomDays = existing?.customDays ?? 7;

    if (existing != null) {
      _selectedCategoryIds.addAll(existing.categories.map((c) => c.id));
      _selectedColorHex = existing.colorHex;
      _alertEnabled = existing.alertEnabled;
      _alertThresholdPercent = existing.alertThresholdPercent;
      _rangeStart = existing.startDate;
      _rangeEnd = existing.inclusiveEndDate;
      _noEndDate = existing.endDate == null;
      if (existing.isRange) {
        _useCustomRange = true;
        _noEndDate = false;
        _periodKind = BudgetPeriodKind.monthly;
      } else {
        _periodKind = existing.periodKind;
      }
    } else {
      final now = DateTime.now();
      _rangeStart = DateTime(now.year, now.month, now.day);
    }

    _selectedIconKey = initialIconKey;
    _titleController = TextEditingController(text: initialTitle);
    _noteController = TextEditingController(text: initialNote);
    _amountController = TextEditingController(
      text: initialAmount != null && initialAmount > 0
          ? RupiahInputFormatter.formatDigits(initialAmount.toString())
          : '',
    );
    _customDaysController = TextEditingController(
      text: initialCustomDays.toString(),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _amountController.dispose();
    _customDaysController.dispose();
    super.dispose();
  }

  int _parseAmount() => RupiahInputFormatter.parse(_amountController.text) ?? 0;

  Future<void> _openCustomColorPicker() async {
    final s = AppStrings.of(ref.read(userProfileProvider).language);
    final initial = _selectedColorHex != null
        ? Color(_selectedColorHex!)
        : Theme.of(context).colorScheme.primary;
    Color picked = initial;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(s.budgetCustomColorTitle),
          content: SingleChildScrollView(
            child: ColorPicker(
              color: picked,
              onColorChanged: (color) => picked = color,
              width: 36,
              height: 36,
              borderRadius: 10,
              spacing: 6,
              runSpacing: 6,
              heading: Text(s.budgetCustomColorHeading),
              subheading: Text(s.budgetCustomColorSubheading),
              pickersEnabled: const <ColorPickerType, bool>{
                ColorPickerType.both: false,
                ColorPickerType.primary: true,
                ColorPickerType.accent: false,
                ColorPickerType.wheel: true,
              },
              showColorCode: true,
              colorCodeHasColor: true,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(s.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(s.budgetUseColor),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() {
        _selectedColorHex = picked.toARGB32();
      });
    }
  }

  Future<void> _pickRangeDate({required bool isStart}) async {
    final now = DateTime.now();
    final initial = isStart
        ? (_rangeStart ?? DateTime(now.year, now.month, now.day))
        : (_rangeEnd ?? _rangeStart ?? now);
    final picked = await showMihuuDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _rangeStart = picked;
        if (_rangeEnd != null && _rangeEnd!.isBefore(picked)) {
          _rangeEnd = picked;
        }
      } else {
        _rangeEnd = picked;
        if (_rangeStart != null && picked.isBefore(_rangeStart!)) {
          _rangeStart = picked;
        }
      }
      _errorText = null;
    });
  }

  Future<void> _save() async {
    final s = AppStrings.of(ref.read(userProfileProvider).language);
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = s.budgetErrorTitleEmpty);
      return;
    }
    if (_selectedCategoryIds.isEmpty) {
      setState(() => _errorText = s.budgetErrorNoCategory);
      return;
    }
    final inputAmount = _parseAmount();
    if (inputAmount <= 0) {
      setState(() => _errorText = s.budgetErrorInvalidAmount);
      return;
    }
    if (_periodKind == BudgetPeriodKind.customDays && !_useCustomRange) {
      final days = int.tryParse(_customDaysController.text.trim()) ?? 0;
      if (days <= 0) {
        setState(() => _errorText = s.budgetErrorInvalidDays);
        return;
      }
    }
    if (_useCustomRange && (_rangeStart == null || _rangeEnd == null)) {
      setState(() => _errorText = s.budgetErrorInvalidRange);
      return;
    }
    if (!_useCustomRange && !_noEndDate && _rangeEnd == null) {
      setState(() => _errorText = s.budgetErrorInvalidRange);
      return;
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    try {
      final effectiveKind =
          _useCustomRange ? BudgetPeriodKind.range : _periodKind;
      final note = _noteController.text.trim();
      final saveBudget = ref.read(saveBudgetUseCaseProvider);
      await saveBudget(
        id: widget.existing?.id,
        title: title,
        note: note.isEmpty ? null : note,
        iconKey: _selectedIconKey,
        colorHex: _selectedColorHex,
        periodKind: effectiveKind,
        inputAmount: inputAmount,
        customDays: effectiveKind == BudgetPeriodKind.customDays
            ? int.tryParse(_customDaysController.text.trim())
            : null,
        startDate: _rangeStart,
        endDate: (_useCustomRange || !_noEndDate) ? _rangeEnd : null,
        isActive: widget.existing?.isActive ?? true,
        alertEnabled: _alertEnabled,
        alertThresholdPercent: _alertThresholdPercent,
        categoryIds: _selectedCategoryIds.toList(),
      );

      if (!mounted) return;
      showMihuuToast(
        context,
        _isEditing ? s.budgetUpdatedToast : s.budgetCreatedToast,
      );
      context.pop(true);
    } on BudgetFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorText = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorText = s.budgetSaveFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final isEn = language.isEnglish;
    final s = AppStrings.of(language);
    final dateFormat = DateFormat('d MMM yyyy', language.localeCode);
    final categoriesAsync = ref.watch(
      categoriesByTypeProvider(TransactionKind.expense),
    );
    final adaptiveRecs =
        ref.watch(adaptiveBudgetRecommendationsProvider).asData?.value ??
            const [];
    final adaptiveSum = (_selectedCategoryIds.isNotEmpty &&
            !_useCustomRange &&
            _periodKind == BudgetPeriodKind.monthly)
        ? adaptiveRecs
            .where((r) => _selectedCategoryIds.contains(r.category.id))
            .fold<int>(0, (sum, r) => sum + r.recommendedLimit)
        : 0;
    final isCustomColor = _selectedColorHex != null &&
        !kCategoryColorOptions.contains(_selectedColorHex);
    final previewColor = _selectedColorHex != null
        ? Color(_selectedColorHex!)
        : theme.colorScheme.primary;
    final mutedBg = theme.colorScheme.onSurface.withValues(alpha: 0.06);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: _isEditing ? s.editBudget : s.budgetAdd,
            subtitle: _useCustomRange
                ? s.budgetDateRangeLabel
                : _periodKind.labelOf(s, isEn: isEn),
            leading: IconButton(
              tooltip: s.back,
              onPressed: () => context.pop(),
              icon: const Icon(LucideIcons.arrowLeft),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                if (_errorText != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _errorText!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.budgetTitleLabel,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _titleController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: s.budgetTitleHint,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s.budgetNoteLabel,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _noteController,
                        minLines: 2,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: s.budgetNoteHint,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: previewColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              categoryIconFromKey(_selectedIconKey),
                              size: 18,
                              color: previewColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            s.budgetIconLabel,
                            style: theme.textTheme.labelLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in kCategoryIconOptions)
                            InkWell(
                              onTap: () => setState(
                                () => _selectedIconKey = option.key,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: _selectedIconKey == option.key
                                      ? previewColor.withValues(alpha: 0.22)
                                      : mutedBg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _selectedIconKey == option.key
                                        ? previewColor
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: Icon(
                                  option.icon,
                                  size: 20,
                                  color: _selectedIconKey == option.key
                                      ? previewColor
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.budgetColorLabel,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final hex in kCategoryColorOptions)
                            GestureDetector(
                              onTap: () => setState(() {
                                _selectedColorHex =
                                    _selectedColorHex == hex ? null : hex;
                              }),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Color(hex),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _selectedColorHex == hex
                                        ? theme.colorScheme.onSurface
                                        : Colors.transparent,
                                    width: 2.5,
                                  ),
                                ),
                                child: _selectedColorHex == hex
                                    ? const Icon(
                                        LucideIcons.check,
                                        size: 16,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          InkWell(
                            onTap: _openCustomColorPicker,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              height: 34,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: isCustomColor
                                    ? Color(_selectedColorHex!)
                                    : mutedBg,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: isCustomColor
                                      ? theme.colorScheme.onSurface
                                      : ds.cardBorder,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.palette,
                                    size: 15,
                                    color: isCustomColor
                                        ? Colors.white
                                        : theme.colorScheme.onSurface,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    s.budgetColorCustom,
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: isCustomColor
                                          ? Colors.white
                                          : theme.colorScheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.budgetPickCategoriesLabel,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 10),
                      categoriesAsync.when(
                        loading: () => const Center(child: MihuuLoader()),
                        error: (_, _) => Text(
                          s.budgetCategoriesLoadError,
                        ),
                        data: (categories) {
                          final expenses = categories
                              .where((c) => c.type == TransactionKind.expense)
                              .toList();
                          if (expenses.isEmpty) {
                            return Text(
                              s.budgetNoExpenseCategories,
                            );
                          }
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final cat in expenses)
                                _CategoryMultiChip(
                                  category: cat,
                                  selected:
                                      _selectedCategoryIds.contains(cat.id),
                                  onTap: () {
                                    setState(() {
                                      if (_selectedCategoryIds
                                          .contains(cat.id)) {
                                        _selectedCategoryIds.remove(cat.id);
                                      } else {
                                        _selectedCategoryIds.add(cat.id);
                                      }
                                      _errorText = null;
                                    });
                                  },
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.budgetLimitAmountLabel,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          const RupiahInputFormatter(),
                        ],
                        onChanged: (_) => setState(() => _errorText = null),
                        decoration: const InputDecoration(
                          prefixText: 'Rp ',
                          hintText: '500.000',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DetentBudgetSlider(
                        value: _parseAmount().clamp(0, 5000000),
                        min: 0,
                        max: 5000000,
                        step: 50000,
                        onChanged: (next) {
                          _amountController.text =
                              RupiahInputFormatter.formatDigits(
                            next.toString(),
                          );
                          setState(() => _errorText = null);
                        },
                      ),
                      const SizedBox(height: 10),
                      if (adaptiveSum > 0) ...[
                        MihuuChip(
                          label: isEn
                              ? 'Adaptive suggestion: ${CurrencyFormatter.format(adaptiveSum)}'
                              : 'Saran adaptif: ${CurrencyFormatter.format(adaptiveSum)}',
                          icon: LucideIcons.sparkles,
                          selected: _parseAmount() == adaptiveSum,
                          onTap: () {
                            _amountController.text =
                                RupiahInputFormatter.formatDigits(
                              adaptiveSum.toString(),
                            );
                            setState(() => _errorText = null);
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final preset in _quickPresets)
                            ActionChip(
                              label: Text(CurrencyFormatter.format(preset)),
                              onPressed: () {
                                _amountController.text =
                                    RupiahInputFormatter.formatDigits(
                                  preset.toString(),
                                );
                                setState(() => _errorText = null);
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.budgetPeriodLabel,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final kind in _kSelectablePeriodKinds)
                            ChoiceChip(
                              label: Text(kind.labelOf(s, isEn: isEn)),
                              selected: !_useCustomRange && _periodKind == kind,
                              onSelected: (_) => setState(() {
                                _periodKind = kind;
                                _useCustomRange = false;
                                _errorText = null;
                              }),
                            ),
                          ChoiceChip(
                            label: Text(s.budgetDateRangeLabel),
                            selected: _useCustomRange,
                            onSelected: (_) => setState(() {
                              _useCustomRange = true;
                              _errorText = null;
                            }),
                          ),
                        ],
                      ),
                      if (!_useCustomRange &&
                          _periodKind == BudgetPeriodKind.customDays) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _customDaysController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText: s.budgetCustomDaysLabel,
                            hintText: '7',
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Text(
                        isEn ? 'Validity period' : 'Masa berlaku',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (!_useCustomRange) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                isEn
                                    ? 'Ongoing (no end date)'
                                    : 'Berlaku terus (tanpa batas akhir)',
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                            Switch(
                              value: _noEndDate,
                              onChanged: (val) => setState(() {
                                _noEndDate = val;
                                if (val) _rangeEnd = null;
                                _errorText = null;
                              }),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickRangeDate(isStart: true),
                              icon: const Icon(LucideIcons.calendar, size: 16),
                              label: Text(
                                _rangeStart != null
                                    ? dateFormat.format(_rangeStart!)
                                    : s.budgetStartLabel,
                              ),
                            ),
                          ),
                          if (_useCustomRange || !_noEndDate) ...[
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickRangeDate(isStart: false),
                                icon:
                                    const Icon(LucideIcons.calendar, size: 16),
                                label: Text(
                                  _rangeEnd != null
                                      ? dateFormat.format(_rangeEnd!)
                                      : s.budgetEndLabel,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              isEn ? 'Budget limit alert' : 'Pengingat limit',
                              style: theme.textTheme.labelLarge,
                            ),
                          ),
                          Switch(
                            value: _alertEnabled,
                            onChanged: (val) =>
                                setState(() => _alertEnabled = val),
                          ),
                        ],
                      ),
                      if (_alertEnabled) ...[
                        const SizedBox(height: 6),
                        Text(
                          isEn
                              ? 'Notify when usage reaches $_alertThresholdPercent% (and 100% when exceeded).'
                              : 'Ingatkan saat pemakaian mencapai $_alertThresholdPercent% (dan 100% saat melewati batas).',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final preset in const [70, 80, 90, 95])
                              ChoiceChip(
                                label: Text('$preset%'),
                                selected: _alertThresholdPercent == preset,
                                onSelected: (_) => setState(
                                  () => _alertThresholdPercent = preset,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                MihuuButton(
                  label: _saving
                      ? s.saving
                      : (_isEditing ? s.budgetSaveChanges : s.saveBudget),
                  icon: LucideIcons.check,
                  expand: true,
                  onPressed: _saving ? null : _save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryMultiChip extends StatelessWidget {
  const _CategoryMultiChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final CategoryEntity category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(category.colorHex);
    return FilterChip(
      selected: selected,
      onSelected: (_) => onTap(),
      avatar: Icon(
        categoryIconFromKey(category.iconKey),
        size: 16,
        color: selected ? Colors.white : color,
      ),
      label: Text(category.name),
      selectedColor: color,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : null,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
    );
  }
}
