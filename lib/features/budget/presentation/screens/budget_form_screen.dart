import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/services/feedback_config.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/widgets/detent_budget_slider.dart';
import '../../../../core/widgets/icon_picker_sheet.dart';
import '../../../../core/widgets/mihuu_date_picker.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../categories/presentation/widgets/category_form_sheet.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../../../transactions/presentation/widgets/category_icon_helper.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/usecases/compute_adaptive_budget_recommendations_usecase.dart';
import '../providers/budget_providers.dart';
import '../widgets/adaptive_budget_recommendations_card.dart';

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

const int _kDefaultBudgetColorHex = 0xFFD97757;

const List<List<int>> _kBudgetColorGroups = [
  // Pastel (existing palette)
  kCategoryColorOptions,
  // Vibrant
  [
    0xFFEF4444,
    0xFFF97316,
    0xFFF59E0B,
    0xFFEAB308,
    0xFF84CC16,
    0xFF22C55E,
    0xFF10B981,
    0xFF14B8A6,
    0xFF06B6D4,
    0xFF0EA5E9,
    0xFF3B82F6,
    0xFF6366F1,
    0xFF8B5CF6,
    0xFFA855F7,
    0xFFD946EF,
    0xFFEC4899,
  ],
  // Earth & Warm
  [
    0xFFD97757,
    0xFFC2410C,
    0xFFB45309,
    0xFFA16207,
    0xFF8D6E63,
    0xFF6D4C41,
    0xFF5D7A62,
    0xFF4D7C0F,
    0xFF3F6212,
    0xFF52796F,
    0xFF2F6F6D,
    0xFF5B7B8C,
    0xFF64748B,
    0xFF78716C,
    0xFF9F7A6E,
    0xFF9D6B7B,
  ],
  // Deep & Rich
  [
    0xFF991B1B,
    0xFF9A3412,
    0xFF854D0E,
    0xFF166534,
    0xFF115E59,
    0xFF155E75,
    0xFF1E40AF,
    0xFF3730A3,
    0xFF5B21B6,
    0xFF6B21A8,
    0xFF86198F,
    0xFF9D174D,
    0xFF881337,
    0xFF334155,
    0xFF3F3F46,
    0xFF1F2937,
  ],
];

final List<List<int>> _kBudgetColorPages = [
  for (final group in _kBudgetColorGroups)
    for (var i = 0; i < group.length; i += 8)
      group.sublist(i, i + 8 > group.length ? group.length : i + 8),
];

final Set<int> _kAllBudgetPresetColors = {
  for (final group in _kBudgetColorGroups) ...group,
};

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
  late final PageController _colorPageController;

  final Set<int> _selectedCategoryIds = {};
  String _selectedIconKey = 'account_balance_wallet';
  int? _selectedColorHex;
  int _activeColorPage = 0;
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
    final rawIconKey = existing?.iconKey ?? 'account_balance_wallet';
    final initialIconKey =
        rawIconKey == 'wallet' ? 'account_balance_wallet' : rawIconKey;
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
    final initialColorPage = _selectedColorHex == null
        ? 0
        : _kBudgetColorPages
            .indexWhere((group) => group.contains(_selectedColorHex));
    _activeColorPage = initialColorPage >= 0 ? initialColorPage : 0;
    _colorPageController = PageController(initialPage: _activeColorPage);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _amountController.dispose();
    _customDaysController.dispose();
    _colorPageController.dispose();
    super.dispose();
  }

  int _parseAmount() => RupiahInputFormatter.parse(_amountController.text) ?? 0;

  String _formatCompactPreset(int amount, {required bool isEn}) {
    if (amount >= 1000000 && amount % 1000000 == 0) {
      return '${amount ~/ 1000000}${isEn ? 'M' : 'jt'}';
    }
    if (amount >= 1000 && amount % 1000 == 0) {
      return '${amount ~/ 1000}${isEn ? 'k' : 'rb'}';
    }
    return CurrencyFormatter.format(amount);
  }

  Future<void> _openCustomColorPicker() async {
    final s = AppStrings.of(ref.read(userProfileProvider).language);
    final initial = Color(_selectedColorHex ?? _kDefaultBudgetColorHex);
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
    final today = DateTime(now.year, now.month, now.day);
    final minDate = isStart
        ? today
        : (_rangeStart != null && _rangeStart!.isAfter(today)
            ? _rangeStart!
            : today);
    final rawInitial = isStart
        ? (_rangeStart ?? today)
        : (_rangeEnd ?? _rangeStart ?? today);
    final initial = rawInitial.isBefore(minDate) ? minDate : rawInitial;
    final picked = await showMihuuDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minDate,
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

  void _applyAdaptiveRecommendation(AdaptiveBudgetRecommendation rec) {
    setState(() {
      _titleController.text = rec.category.name;
      _selectedIconKey = rec.category.iconKey;
      _selectedColorHex = rec.category.colorHex;
      _selectedCategoryIds
        ..clear()
        ..add(rec.category.id);
      _useCustomRange = false;
      _periodKind = BudgetPeriodKind.monthly;
      _amountController.text = RupiahInputFormatter.formatDigits(
        rec.recommendedLimit.toString(),
      );
      _errorText = null;
    });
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
        !_kAllBudgetPresetColors.contains(_selectedColorHex);
    final previewColor = Color(_selectedColorHex ?? _kDefaultBudgetColorHex);
    final selectedIconOption = kCategoryIconOptions.firstWhere(
      (o) => o.key == _selectedIconKey,
      orElse: () => kCategoryIconOptions.first,
    );
    final mutedBg = theme.colorScheme.onSurface.withValues(alpha: 0.045);
    final chipBorder = ds.cardBorder.withValues(alpha: 0.65);

    return MihuuThemedScaffold(
      body: Column(
        children: [
          MihuuHeader(
            title: _isEditing ? s.editBudget : s.budgetAdd,
            subtitle: _useCustomRange
                ? s.budgetDateRangeLabel
                : _periodKind.labelOf(s, isEn: isEn),
            leading: MihuuIconButton(
              icon: LucideIcons.arrowLeft,
              tooltip: s.back,
              onPressed: () => context.pop(),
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
                if (!_isEditing)
                  AdaptiveBudgetRecommendationsCard(
                    isEn: isEn,
                    onlyNew: true,
                    padding: const EdgeInsets.only(bottom: 12),
                    onSelect: _applyAdaptiveRecommendation,
                  ),
                MihuuSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MihuuTextField(
                        controller: _titleController,
                        label: s.budgetTitleLabel,
                        hint: s.budgetTitleHint,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (_) {
                          if (_errorText != null) {
                            setState(() => _errorText = null);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      MihuuTextField(
                        controller: _noteController,
                        label: s.budgetNoteLabel,
                        hint: s.budgetNoteHint,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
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
                          Row(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOutCubic,
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: previewColor.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: previewColor.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Icon(
                                  categoryIconFromKey(_selectedIconKey),
                                  size: 20,
                                  color: previewColor,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.budgetIconLabel,
                                    style: theme.textTheme.labelLarge,
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    selectedIconOption.label,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          MihuuPressable(
                            onTap: () async {
                              final picked = await showMihuuIconPickerSheet(
                                context: context,
                                choices: [
                                  for (final o in kCategoryIconOptions)
                                    (key: o.key, label: o.label),
                                ],
                                selectedKey: _selectedIconKey,
                                iconBuilder: categoryIconFromKey,
                                accentColor: previewColor,
                                title: s.budgetIconLabel,
                              );
                              if (picked != null && mounted) {
                                setState(() => _selectedIconKey = picked);
                              }
                            },
                            pressedScale: 0.95,
                            feedbackComponent: FeedbackComponent.chip,
                            child: Container(
                              height: 30,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              decoration: BoxDecoration(
                                color: mutedBg,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: chipBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.search,
                                    size: 13,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    isEn ? 'All' : 'Semua',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Builder(
                        builder: (context) {
                          final quickPool = kCategoryIconOptions
                              .where((o) => o.key != 'more_horiz')
                              .toList(growable: false);
                          final quickOptions =
                              quickPool.take(6).toList(growable: true);
                          if (_selectedIconKey != 'more_horiz' &&
                              !quickOptions
                                  .any((o) => o.key == _selectedIconKey)) {
                            final selectedOption = quickPool.firstWhere(
                              (o) => o.key == _selectedIconKey,
                              orElse: () => quickPool.first,
                            );
                            quickOptions[quickOptions.length - 1] =
                                selectedOption;
                          }
                          return Row(
                            children: [
                              for (var i = 0; i < quickOptions.length; i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                Expanded(
                                  child: Tooltip(
                                    message: quickOptions[i].label,
                                    child: MihuuPressable(
                                      onTap: () => setState(
                                        () => _selectedIconKey =
                                            quickOptions[i].key,
                                      ),
                                      pressedScale: 0.94,
                                      feedbackComponent: FeedbackComponent.chip,
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 160),
                                        curve: Curves.easeOutCubic,
                                        height: 46,
                                        decoration: BoxDecoration(
                                          color: _selectedIconKey ==
                                                  quickOptions[i].key
                                              ? previewColor.withValues(
                                                  alpha: 0.14,
                                                )
                                              : mutedBg,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: _selectedIconKey ==
                                                    quickOptions[i].key
                                                ? previewColor
                                                : chipBorder,
                                            width: _selectedIconKey ==
                                                    quickOptions[i].key
                                                ? 1.4
                                                : 1,
                                          ),
                                        ),
                                        child: Icon(
                                          quickOptions[i].icon,
                                          size: 20,
                                          color: _selectedIconKey ==
                                                  quickOptions[i].key
                                              ? previewColor
                                              : theme
                                                  .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            s.budgetColorLabel,
                            style: theme.textTheme.labelLarge,
                          ),
                          MihuuPressable(
                            onTap: _openCustomColorPicker,
                            pressedScale: 0.95,
                            feedbackComponent: FeedbackComponent.chip,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              curve: Curves.easeOutCubic,
                              height: 30,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: isCustomColor
                                    ? Color(_selectedColorHex!)
                                    : mutedBg,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: isCustomColor
                                      ? theme.colorScheme.onSurface
                                      : chipBorder,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.palette,
                                    size: 13,
                                    color: isCustomColor
                                        ? (Color(_selectedColorHex!)
                                                    .computeLuminance() >
                                                0.55
                                            ? Colors.black87
                                            : Colors.white)
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    s.budgetColorCustom,
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      color: isCustomColor
                                          ? (Color(_selectedColorHex!)
                                                      .computeLuminance() >
                                                  0.55
                                              ? Colors.black87
                                              : Colors.white)
                                          : theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 36,
                        child: Row(
                          children: [
                            Tooltip(
                              message: isEn ? 'Default' : 'Default',
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedColorHex = null),
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: const Color(_kDefaultBudgetColorHex),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _selectedColorHex == null
                                          ? theme.colorScheme.onSurface
                                          : Colors.transparent,
                                      width: 2.5,
                                    ),
                                  ),
                                  child: _selectedColorHex == null
                                      ? Icon(
                                          LucideIcons.check,
                                          size: 16,
                                          color: const Color(
                                                      _kDefaultBudgetColorHex)
                                                  .computeLuminance() >
                                              0.55
                                              ? Colors.black87
                                              : Colors.white,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Container(
                                width: 1,
                                height: 22,
                                color: ds.cardBorder.withValues(alpha: 0.7),
                              ),
                            ),
                            Expanded(
                              child: PageView.builder(
                                controller: _colorPageController,
                                itemCount: _kBudgetColorPages.length,
                                onPageChanged: (index) {
                                  if (_activeColorPage != index) {
                                    setState(() => _activeColorPage = index);
                                  }
                                },
                                itemBuilder: (context, pageIndex) {
                                  final row = _kBudgetColorPages[pageIndex];
                                  return Row(
                                    children: [
                                      for (final hex in row)
                                        Expanded(
                                          child: Center(
                                            child: GestureDetector(
                                              onTap: () => setState(() {
                                                _selectedColorHex =
                                                    _selectedColorHex == hex
                                                        ? null
                                                        : hex;
                                              }),
                                              child: Container(
                                                width: 34,
                                                height: 34,
                                                decoration: BoxDecoration(
                                                  color: Color(hex),
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: _selectedColorHex ==
                                                            hex
                                                        ? theme.colorScheme
                                                            .onSurface
                                                        : Colors.transparent,
                                                    width: 2.5,
                                                  ),
                                                ),
                                                child: _selectedColorHex == hex
                                                    ? Icon(
                                                        LucideIcons.check,
                                                        size: 16,
                                                        color: Color(hex)
                                                                    .computeLuminance() >
                                                                0.55
                                                            ? Colors.black87
                                                            : Colors.white,
                                                      )
                                                    : null,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < _kBudgetColorPages.length; i++)
                            GestureDetector(
                              onTap: () {
                                _colorPageController.animateToPage(
                                  i,
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOutCubic,
                                );
                              },
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: _activeColorPage == i ? 16 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: _activeColorPage == i
                                        ? theme.colorScheme.onSurface
                                        : theme.colorScheme.onSurface
                                            .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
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
                      categoriesAsync.when(
                        loading: () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.budgetPickCategoriesLabel,
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: 12),
                            const Center(child: MihuuLoader()),
                          ],
                        ),
                        error: (_, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.budgetPickCategoriesLabel,
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.budgetCategoriesLoadError,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ],
                        ),
                        data: (categories) {
                          final expenses = categories
                              .where((c) => c.type == TransactionKind.expense)
                              .toList();
                          final selectedCount = expenses
                              .where((c) => _selectedCategoryIds.contains(c.id))
                              .length;
                          final allSelected = expenses.isNotEmpty &&
                              selectedCount == expenses.length;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            s.budgetPickCategoriesLabel,
                                            style: theme.textTheme.labelLarge,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (selectedCount > 0) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: previewColor.withValues(
                                                alpha: 0.16,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              '$selectedCount',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                color: previewColor,
                                                fontWeight: FontWeight.w700,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (expenses.length > 1)
                                    MihuuPressable(
                                      onTap: () {
                                        setState(() {
                                          if (allSelected) {
                                            _selectedCategoryIds.clear();
                                          } else {
                                            _selectedCategoryIds.addAll(
                                              expenses.map((c) => c.id),
                                            );
                                          }
                                          _errorText = null;
                                        });
                                      },
                                      pressedScale: 0.95,
                                      feedbackComponent: FeedbackComponent.chip,
                                      child: Container(
                                        height: 30,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: mutedBg,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: ds.cardBorder
                                                .withValues(alpha: 0.6),
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            allSelected
                                                ? (isEn ? 'Clear' : 'Reset')
                                                : (isEn
                                                    ? 'Select all'
                                                    : 'Pilih semua'),
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: theme.colorScheme
                                                  .onSurfaceVariant,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.budgetPickCategoriesHint,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (expenses.isEmpty)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.budgetNoExpenseCategories,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    MihuuButton(
                                      label: isEn
                                          ? 'Add category'
                                          : 'Tambah kategori',
                                      icon: LucideIcons.plus,
                                      variant: MihuuButtonVariant.soft,
                                      onPressed: () => showCategoryFormSheet(
                                        context,
                                        initialType: TransactionKind.expense,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final cat in expenses)
                                      _CategoryMultiChip(
                                        category: cat,
                                        selected: _selectedCategoryIds
                                            .contains(cat.id),
                                        onTap: () {
                                          setState(() {
                                            if (_selectedCategoryIds
                                                .contains(cat.id)) {
                                              _selectedCategoryIds
                                                  .remove(cat.id);
                                            } else {
                                              _selectedCategoryIds.add(cat.id);
                                            }
                                            _errorText = null;
                                          });
                                        },
                                      ),
                                  ],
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
                      _BudgetAmountField(
                        controller: _amountController,
                        accentColor: previewColor,
                        onChanged: (_) => setState(() => _errorText = null),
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
                        _BudgetOptionChip(
                          label: isEn
                              ? 'Adaptive suggestion ${CurrencyFormatter.format(adaptiveSum)}'
                              : 'Saran adaptif ${CurrencyFormatter.format(adaptiveSum)}',
                          icon: LucideIcons.sparkles,
                          accentColor: previewColor,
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
                            _BudgetOptionChip(
                              label: _formatCompactPreset(preset, isEn: isEn),
                              accentColor: previewColor,
                              selected: _parseAmount() == preset,
                              onTap: () {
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
                            _BudgetOptionChip(
                              label: kind.labelOf(s, isEn: isEn),
                              accentColor: previewColor,
                              selected: !_useCustomRange && _periodKind == kind,
                              onTap: () => setState(() {
                                _periodKind = kind;
                                _useCustomRange = false;
                                _errorText = null;
                              }),
                            ),
                          _BudgetOptionChip(
                            label: s.budgetDateRangeLabel,
                            accentColor: previewColor,
                            selected: _useCustomRange,
                            onTap: () => setState(() {
                              _useCustomRange = true;
                              _errorText = null;
                            }),
                          ),
                        ],
                      ),
                      if (!_useCustomRange &&
                          _periodKind == BudgetPeriodKind.customDays) ...[
                        const SizedBox(height: 12),
                        MihuuTextField(
                          controller: _customDaysController,
                          label: s.budgetCustomDaysLabel,
                          hint: '7',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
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
                            child: _BudgetDateButton(
                              label: _rangeStart != null
                                  ? dateFormat.format(_rangeStart!)
                                  : s.budgetStartLabel,
                              accentColor: previewColor,
                              onTap: () => _pickRangeDate(isStart: true),
                            ),
                          ),
                          if (_useCustomRange || !_noEndDate) ...[
                            const SizedBox(width: 8),
                            Expanded(
                              child: _BudgetDateButton(
                                label: _rangeEnd != null
                                    ? dateFormat.format(_rangeEnd!)
                                    : s.budgetEndLabel,
                                accentColor: previewColor,
                                onTap: () => _pickRangeDate(isStart: false),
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
                              ? 'Alerts trigger at $_alertThresholdPercent% and when you hit the limit.'
                              : 'Notifikasi muncul di $_alertThresholdPercent% dan saat batas tercapai.',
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
                              _BudgetOptionChip(
                                label: '$preset%',
                                accentColor: previewColor,
                                selected: _alertThresholdPercent == preset,
                                onTap: () => setState(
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
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final color = Color(category.colorHex);
    final onBadge =
        color.computeLuminance() > 0.55 ? Colors.black87 : Colors.white;
    final bg = selected
        ? color.withValues(alpha: 0.14)
        : theme.colorScheme.onSurface.withValues(alpha: 0.045);
    final border = selected
        ? color
        : ds.cardBorder.withValues(alpha: 0.65);

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.95,
      feedbackComponent: FeedbackComponent.chip,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.fromLTRB(5, 5, 12, 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border, width: selected ? 1.4 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: selected ? color : color.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(
                selected
                    ? LucideIcons.check
                    : categoryIconFromKey(category.iconKey),
                size: 14,
                color: selected ? onBadge : color,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              category.name,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetOptionChip extends StatelessWidget {
  const _BudgetOptionChip({
    required this.label,
    required this.accentColor,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final bg = selected
        ? accentColor.withValues(alpha: 0.14)
        : theme.colorScheme.onSurface.withValues(alpha: 0.045);
    final border = selected
        ? accentColor
        : ds.cardBorder.withValues(alpha: 0.65);

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.95,
      feedbackComponent: FeedbackComponent.chip,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border, width: selected ? 1.4 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected
                    ? accentColor
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetDateButton extends StatelessWidget {
  const _BudgetDateButton({
    required this.label,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return MihuuPressable(
      onTap: onTap,
      pressedScale: 0.97,
      feedbackComponent: FeedbackComponent.button,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.045),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ds.cardBorder.withValues(alpha: 0.65)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.calendar, size: 15, color: accentColor),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetAmountField extends StatefulWidget {
  const _BudgetAmountField({
    required this.controller,
    required this.accentColor,
    required this.onChanged,
  });

  final TextEditingController controller;
  final Color accentColor;
  final ValueChanged<String> onChanged;

  @override
  State<_BudgetAmountField> createState() => _BudgetAmountFieldState();
}

class _BudgetAmountFieldState extends State<_BudgetAmountField> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final radius = (ds.buttonRadius * 0.85).clamp(12.0, 16.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(
          alpha: _focused ? 0.03 : 0.045,
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: _focused
              ? widget.accentColor
              : ds.cardBorder.withValues(alpha: 0.65),
          width: _focused ? 1.4 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: widget.accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Rp',
              style: theme.textTheme.labelMedium?.copyWith(
                color: widget.accentColor,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                const RupiahInputFormatter(),
              ],
              onChanged: widget.onChanged,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decoration: InputDecoration(
                hintText: '500.000',
                hintStyle: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.45),
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
