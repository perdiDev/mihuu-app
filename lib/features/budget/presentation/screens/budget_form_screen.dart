import 'dart:convert';

import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme_provider.dart';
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
import '../providers/budget_color_provider.dart';
import '../providers/budget_metadata_provider.dart';
import '../providers/budget_providers.dart';

enum _BudgetPeriodKind {
  daily('daily'),
  monthly('monthly'),
  yearly('yearly'),
  customDays('custom_days');

  const _BudgetPeriodKind(this.key);
  final String key;

  String labelOf(AppStrings s) => switch (this) {
        _BudgetPeriodKind.daily => s.budgetPeriodDaily,
        _BudgetPeriodKind.monthly => s.budgetPeriodMonthly,
        _BudgetPeriodKind.yearly => s.budgetPeriodYearly,
        _BudgetPeriodKind.customDays => s.budgetPeriodCustom,
      };

  static _BudgetPeriodKind fromKey(String? key) {
    for (final value in values) {
      if (value.key == key) return value;
    }
    return _BudgetPeriodKind.monthly;
  }
}

class BudgetFormRouteArgs {
  const BudgetFormRouteArgs({
    required this.year,
    required this.month,
    this.existing,
  });

  final int year;
  final int month;
  final BudgetEntity? existing;
}

class BudgetFormScreen extends ConsumerStatefulWidget {
  const BudgetFormScreen({
    super.key,
    required this.year,
    required this.month,
    this.existing,
  });

  final int year;
  final int month;
  final BudgetEntity? existing;

  @override
  ConsumerState<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends ConsumerState<BudgetFormScreen> {
  static const _quickPresets = [100000, 250000, 500000, 1000000, 2000000];
  static const _kPeriodPrefix = 'mihuu_budget_period_v1_';

  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late final TextEditingController _amountController;
  late final TextEditingController _customDaysController;

  final Set<int> _selectedCategoryIds = {};
  String _selectedIconKey = 'wallet';
  int? _selectedColorHex;
  _BudgetPeriodKind _periodKind = _BudgetPeriodKind.monthly;
  bool _useCustomRange = false;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  bool _saving = false;
  String? _errorText;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    String initialTitle = existing?.category.name ?? '';
    String initialNote = '';
    String initialIconKey = existing?.category.iconKey ?? 'restaurant';
    var initialAmount = existing?.limitAmount;
    var initialCustomDays = 7;

    if (existing != null) {
      _selectedCategoryIds.add(existing.categoryId);
      _selectedColorHex = ref.read(budgetColorProvider)[existing.categoryId];

      final meta = ref.read(budgetMetadataProvider)[existing.categoryId];
      if (meta != null) {
        initialTitle = meta.title;
        initialNote = meta.note ?? '';
        if (meta.iconKey != null && meta.iconKey!.isNotEmpty) {
          initialIconKey = meta.iconKey!;
        }
        if (meta.categoryIds.isNotEmpty) {
          _selectedCategoryIds
            ..clear()
            ..addAll(meta.categoryIds);
        }
      }

      final prefs = ref.read(sharedPreferencesProvider);
      final raw = prefs.getString('$_kPeriodPrefix${existing.categoryId}');
      if (raw != null && raw.isNotEmpty) {
        try {
          final map = jsonDecode(raw) as Map<String, dynamic>;
          _periodKind = _BudgetPeriodKind.fromKey(map['kind'] as String?);
          final storedDays = map['days'] as int?;
          if (storedDays != null && storedDays > 0) {
            initialCustomDays = storedDays;
          }
          final storedAmount = map['amount'] as int?;
          if (storedAmount != null && storedAmount > 0) {
            initialAmount = storedAmount;
          }
          final useRange = map['useRange'] as bool?;
          if (useRange == true) {
            _useCustomRange = true;
            _rangeStart =
                DateTime.tryParse(map['start'] as String? ?? '');
            _rangeEnd = DateTime.tryParse(map['end'] as String? ?? '');
          }
        } catch (_) {
          // Ignore malformed entry.
        }
      }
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
        ? (_rangeStart ?? DateTime(widget.year, widget.month, 1))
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

  int _computeMonthlyLimit(int inputAmount) {
    final daysInMonth = DateUtils.getDaysInMonth(widget.year, widget.month);
    if (_useCustomRange && _rangeStart != null && _rangeEnd != null) {
      final rangeDays = _rangeEnd!.difference(_rangeStart!).inDays + 1;
      if (rangeDays > 0) {
        return ((inputAmount * daysInMonth) / rangeDays).round();
      }
    }
    return switch (_periodKind) {
      _BudgetPeriodKind.daily => inputAmount * daysInMonth,
      _BudgetPeriodKind.monthly => inputAmount,
      _BudgetPeriodKind.yearly => (inputAmount / 12).round(),
      _BudgetPeriodKind.customDays => () {
          final days = int.tryParse(_customDaysController.text.trim()) ?? 0;
          if (days <= 0) return inputAmount;
          return ((inputAmount * daysInMonth) / days).round();
        }(),
    };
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
    if (_periodKind == _BudgetPeriodKind.customDays && !_useCustomRange) {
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

    setState(() {
      _saving = true;
      _errorText = null;
    });

    try {
      final primaryCategoryId = widget.existing?.categoryId ??
          _selectedCategoryIds.first;
      final orderedIds = [
        primaryCategoryId,
        ..._selectedCategoryIds.where((id) => id != primaryCategoryId),
      ];
      final monthlyLimit = _computeMonthlyLimit(inputAmount);

      final repo = ref.read(budgetRepositoryProvider);
      await repo.saveBudget(
        categoryId: primaryCategoryId,
        year: widget.year,
        month: widget.month,
        limitAmount: monthlyLimit,
      );

      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString(
        '$_kPeriodPrefix$primaryCategoryId',
        jsonEncode({
          'kind': _periodKind.key,
          'amount': inputAmount,
          'days': int.tryParse(_customDaysController.text.trim()) ?? 7,
          'useRange': _useCustomRange,
          'start': _rangeStart?.toIso8601String(),
          'end': _rangeEnd?.toIso8601String(),
        }),
      );

      final note = _noteController.text.trim();
      await ref.read(budgetMetadataProvider.notifier).setMetadata(
            primaryCategoryId,
            BudgetMetadata(
              title: title,
              note: note.isEmpty ? null : note,
              categoryIds: orderedIds,
              iconKey: _selectedIconKey,
            ),
          );

      await ref
          .read(budgetColorProvider.notifier)
          .setColor(primaryCategoryId, _selectedColorHex);

      if (!mounted) return;
      showMihuuToast(
        context,
        _isEditing ? s.budgetUpdatedToast : s.budgetCreatedToast,
      );
      context.pop(true);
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
    final s = AppStrings.of(language);
    final monthFormat = DateFormat('MMMM yyyy', language.localeCode);
    final dateFormat = DateFormat('d MMM yyyy', language.localeCode);
    final categoriesAsync = ref.watch(
      categoriesByTypeProvider(TransactionKind.expense),
    );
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
            subtitle: monthFormat.format(DateTime(widget.year, widget.month)),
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
                          for (final kind in _BudgetPeriodKind.values)
                            ChoiceChip(
                              label: Text(kind.labelOf(s)),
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
                          _periodKind == _BudgetPeriodKind.customDays) ...[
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
                      if (_useCustomRange) ...[
                        const SizedBox(height: 12),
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
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickRangeDate(isStart: false),
                                icon: const Icon(LucideIcons.calendar, size: 16),
                                label: Text(
                                  _rangeEnd != null
                                      ? dateFormat.format(_rangeEnd!)
                                      : s.budgetEndLabel,
                                ),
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
