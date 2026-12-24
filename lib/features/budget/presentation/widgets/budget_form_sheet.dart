import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/detent_budget_slider.dart';
import '../../../../core/widgets/mihuu_date_picker.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../categories/presentation/widgets/category_form_sheet.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../providers/budget_color_provider.dart';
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

Future<void> showBudgetFormSheet(
  BuildContext context, {
  required int year,
  required int month,
  BudgetEntity? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _BudgetFormSheet(
      year: year,
      month: month,
      existing: existing,
    ),
  );
}

class _BudgetFormSheet extends ConsumerStatefulWidget {
  const _BudgetFormSheet({
    required this.year,
    required this.month,
    this.existing,
  });

  final int year;
  final int month;
  final BudgetEntity? existing;

  @override
  ConsumerState<_BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends ConsumerState<_BudgetFormSheet> {
  static const _quickPresets = [100000, 250000, 500000, 1000000, 2000000];
  static const _kPeriodPrefix = 'mihuu_budget_period_v1_';

  late final TextEditingController _amountController;
  late final TextEditingController _customDaysController;
  int? _selectedCategoryId;
  int? _selectedColorHex;
  _BudgetPeriodKind _periodKind = _BudgetPeriodKind.monthly;
  bool _useCustomRange = false;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  bool _saving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.existing?.categoryId;
    if (widget.existing != null) {
      _selectedColorHex =
          ref.read(budgetColorProvider)[widget.existing!.categoryId];
    }
    var initialAmount = widget.existing?.limitAmount;
    var initialCustomDays = 7;

    if (widget.existing != null) {
      final prefs = ref.read(sharedPreferencesProvider);
      final raw = prefs.getString('$_kPeriodPrefix${widget.existing!.categoryId}');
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
            final startIso = map['startDate'] as String?;
            final endIso = map['endDate'] as String?;
            _rangeStart = startIso != null ? DateTime.tryParse(startIso) : null;
            _rangeEnd = endIso != null ? DateTime.tryParse(endIso) : null;
          }
        } on FormatException catch (_) {}
      }
    }

    _amountController = TextEditingController(
      text: initialAmount != null
          ? RupiahInputFormatter.formatDigits(initialAmount.toString())
          : '',
    );
    _customDaysController = TextEditingController(
      text: initialCustomDays.toString(),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _customDaysController.dispose();
    super.dispose();
  }

  int _parseAmount() {
    return RupiahInputFormatter.parse(_amountController.text) ?? 0;
  }

  int _parseCustomDays() {
    final digits = _customDaysController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final parsed = int.tryParse(digits) ?? 7;
    return parsed <= 0 ? 1 : parsed;
  }

  int _toMonthlyEquivalent(int amount) {
    return switch (_periodKind) {
      _BudgetPeriodKind.daily => amount * 30,
      _BudgetPeriodKind.monthly => amount,
      _BudgetPeriodKind.yearly => (amount / 12).round(),
      _BudgetPeriodKind.customDays => (amount * 30 / _parseCustomDays()).round(),
    };
  }

  String _amountFieldLabel(AppStrings s) => switch (_periodKind) {
        _BudgetPeriodKind.daily => s.budgetDailyLimitLabel,
        _BudgetPeriodKind.monthly => s.budgetMonthlyLimitLabel,
        _BudgetPeriodKind.yearly => s.budgetYearlyLimitLabel,
        _BudgetPeriodKind.customDays =>
          s.budgetCustomDaysLimitLabel(_parseCustomDays()),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final dateFormat = DateFormat('d MMM yyyy', language.localeCode);
    final monthFormat = DateFormat('MMMM yyyy', language.localeCode);
    final categoriesAsync = ref.watch(
      categoriesByTypeProvider(TransactionKind.expense),
    );
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isEditing = widget.existing != null;
    final currentAmount = _parseAmount();
    final monthlyEquivalent = _toMonthlyEquivalent(currentAmount);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.7),
            width: 1,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? s.updateBudget : s.newBudget,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ),
                  MihuuIconButton(
                    icon: LucideIcons.x,
                    tooltip: s.close,
                    size: 36,
                    iconSize: 18,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                s.budgetExpenseCategoriesLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              categoriesAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(child: MihuuLoader(size: 20)),
                ),
                error: (_, _) => Text(
                  s.budgetCategoriesLoadError,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ds.expenseColor,
                  ),
                ),
                data: (categories) {
                  final activeId = _selectedCategoryId ??
                      (categories.isNotEmpty ? categories.first.id : null);
                  if (_selectedCategoryId == null && activeId != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && _selectedCategoryId == null) {
                        setState(() => _selectedCategoryId = activeId);
                      }
                    });
                  }
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final category in categories)
                        MihuuChip(
                          label: category.name,
                          selected: activeId == category.id,
                          onTap: isEditing
                              ? () {}
                              : () => setState(() {
                                    _selectedCategoryId = category.id;
                                    _errorText = null;
                                  }),
                        ),
                      if (!isEditing)
                        MihuuChip(
                          label: s.budgetAddCategory,
                          icon: LucideIcons.plus,
                          selected: false,
                          onTap: () => context.push('/kategori'),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              Text(
                s.budgetColorLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final colorHex in kCategoryColorOptions)
                    GestureDetector(
                      onTap: () => setState(() {
                        _selectedColorHex =
                            _selectedColorHex == colorHex ? null : colorHex;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Color(colorHex),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedColorHex == colorHex
                                ? theme.colorScheme.onSurface
                                : Colors.transparent,
                            width: 2.2,
                          ),
                        ),
                        child: _selectedColorHex == colorHex
                            ? Icon(
                                LucideIcons.check,
                                size: 15,
                                color: theme.colorScheme.onSurface,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                s.budgetPeriodLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final kind in _BudgetPeriodKind.values)
                    MihuuChip(
                      label: kind.labelOf(s),
                      selected: _periodKind == kind,
                      onTap: () => setState(() {
                        _periodKind = kind;
                        _errorText = null;
                      }),
                    ),
                ],
              ),
              if (_periodKind == _BudgetPeriodKind.customDays) ...[
                const SizedBox(height: 10),
                MihuuTextField(
                  controller: _customDaysController,
                  label: s.budgetRepeatDaysLabel,
                  hint: s.budgetRepeatDaysHint,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                ),
              ],
              const SizedBox(height: 18),
              Text(
                s.budgetActivePeriodLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  MihuuChip(
                    label: s.budgetMonthOf(
                      monthFormat.format(DateTime(widget.year, widget.month)),
                    ),
                    selected: !_useCustomRange,
                    onTap: () => setState(() {
                      _useCustomRange = false;
                      _errorText = null;
                    }),
                  ),
                  MihuuChip(
                    label: s.budgetSetRange,
                    selected: _useCustomRange,
                    onTap: () => setState(() {
                      _useCustomRange = true;
                      _rangeStart ??= DateTime(widget.year, widget.month, 1);
                      _rangeEnd ??= DateTime(widget.year, widget.month + 1, 0);
                      _errorText = null;
                    }),
                  ),
                ],
              ),
              if (_useCustomRange) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: MihuuButton(
                        label: _rangeStart != null
                            ? dateFormat.format(_rangeStart!)
                            : s.budgetStartLabel,
                        icon: LucideIcons.calendar,
                        variant: MihuuButtonVariant.secondary,
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        onPressed: () async {
                          final picked = await showMihuuDatePicker(
                            context: context,
                            initialDate: _rangeStart ??
                                DateTime(widget.year, widget.month, 1),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(DateTime.now().year + 5),
                            title: s.budgetStartDateTitle,
                          );
                          if (picked != null && mounted) {
                            setState(() {
                              _rangeStart = picked;
                              if (_rangeEnd != null &&
                                  _rangeEnd!.isBefore(picked)) {
                                _rangeEnd = picked;
                              }
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MihuuButton(
                        label: _rangeEnd != null
                            ? dateFormat.format(_rangeEnd!)
                            : s.budgetEndLabel,
                        icon: LucideIcons.calendar,
                        variant: MihuuButtonVariant.secondary,
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        onPressed: () async {
                          final picked = await showMihuuDatePicker(
                            context: context,
                            initialDate: _rangeEnd ??
                                DateTime(widget.year, widget.month + 1, 0),
                            firstDate: _rangeStart ?? DateTime(2020),
                            lastDate: DateTime(DateTime.now().year + 5),
                            title: s.budgetEndDateTitle,
                          );
                          if (picked != null && mounted) {
                            setState(() => _rangeEnd = picked);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 18),
              Text(
                _amountFieldLabel(s),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _errorText != null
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
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        inputFormatters: const [RupiahInputFormatter()],
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        decoration: const InputDecoration(
                          hintText: '500.000',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                        onChanged: (_) {
                          setState(() {
                            if (_errorText != null) _errorText = null;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              if (_periodKind != _BudgetPeriodKind.monthly &&
                  currentAmount > 0) ...[
                const SizedBox(height: 6),
                Text(
                  s.budgetMonthlyEquivalent(
                    CurrencyFormatter.format(monthlyEquivalent),
                  ),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              DetentBudgetSlider(
                value: currentAmount == 0 ? 500000 : currentAmount,
                min: 50000,
                max: 5000000,
                step: 50000,
                onChanged: (snapped) => setState(() {
                  _amountController.text =
                      RupiahInputFormatter.formatDigits(snapped.toString());
                  _errorText = null;
                }),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in _quickPresets)
                    MihuuChip(
                      label: CurrencyFormatter.format(preset),
                      selected: currentAmount == preset,
                      onTap: () => setState(() {
                        _amountController.text =
                            RupiahInputFormatter.formatDigits(preset.toString());
                        _errorText = null;
                      }),
                    ),
                ],
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 10),
                Text(
                  _errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ds.expenseColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              MihuuButton(
                label: _saving ? s.saving : s.saveBudget,
                icon: LucideIcons.check,
                expand: true,
                onPressed: _saving ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final s = AppStrings.of(ref.read(userProfileProvider).language);
    final categoryId = _selectedCategoryId;
    final rawAmount = _parseAmount();

    if (categoryId == null) {
      setState(() => _errorText = s.budgetErrorNoSingleCategory);
      return;
    }
    if (rawAmount <= 0) {
      setState(() => _errorText = s.budgetErrorInvalidAmountRp);
      return;
    }

    final monthlyLimit = _toMonthlyEquivalent(rawAmount);
    setState(() {
      _saving = true;
      _errorText = null;
    });

    try {
      await ref.read(saveBudgetUseCaseProvider)(
        categoryId: categoryId,
        year: widget.year,
        month: widget.month,
        limitAmount: monthlyLimit,
      );
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString(
        '$_kPeriodPrefix$categoryId',
        jsonEncode({
          'kind': _periodKind.key,
          'days': _parseCustomDays(),
          'amount': rawAmount,
          'useRange': _useCustomRange,
          'startDate': _useCustomRange ? _rangeStart?.toIso8601String() : null,
          'endDate': _useCustomRange ? _rangeEnd?.toIso8601String() : null,
        }),
      );
      await ref
          .read(budgetColorProvider.notifier)
          .setColor(categoryId, _selectedColorHex);
      if (!mounted) return;
      Navigator.of(context).pop();
      showMihuuToast(context, s.budgetPeriodSavedToast(_periodKind.labelOf(s)));
    } on BudgetFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorText = e.message;
      });
    }
  }
}
