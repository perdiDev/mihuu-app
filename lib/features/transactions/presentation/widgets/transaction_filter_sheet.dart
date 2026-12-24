import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/transaction_filter.dart';
import '../providers/transaction_providers.dart';

Future<TransactionFilter?> showTransactionFilterSheet(
  BuildContext context, {
  required TransactionFilter initialFilter,
}) {
  return showModalBottomSheet<TransactionFilter>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _TransactionFilterSheet(initialFilter: initialFilter),
  );
}

class _TransactionFilterSheet extends ConsumerStatefulWidget {
  const _TransactionFilterSheet({required this.initialFilter});

  final TransactionFilter initialFilter;

  @override
  ConsumerState<_TransactionFilterSheet> createState() =>
      _TransactionFilterSheetState();
}

class _TransactionFilterSheetState
    extends ConsumerState<_TransactionFilterSheet> {
  static const _collapsedCategoryLimit = 6;
  static const _amountPresets = <_AmountPreset>[
    _AmountPreset(label: '< Rp50rb', max: 50000),
    _AmountPreset(label: 'Rp50rb–Rp200rb', min: 50000, max: 200000),
    _AmountPreset(label: '> Rp200rb', min: 200000),
  ];

  late TransactionKind? _type;
  late Set<int> _selectedCategoryIds;
  late int? _cardId;
  late DateTime? _startDate;
  late DateTime? _endDate;
  late TransactionSort _sort;
  late final TextEditingController _minController;
  late final TextEditingController _maxController;
  bool _categoriesExpanded = false;

  @override
  void initState() {
    super.initState();
    _type = widget.initialFilter.type;
    _selectedCategoryIds = Set<int>.from(widget.initialFilter.categoryIds);
    _cardId = widget.initialFilter.cardId;
    _startDate = widget.initialFilter.startDate;
    _endDate = widget.initialFilter.endDate;
    _sort = widget.initialFilter.sort;
    _minController = TextEditingController(
      text: widget.initialFilter.minAmount != null
          ? RupiahInputFormatter.formatDigits(
              widget.initialFilter.minAmount.toString(),
            )
          : '',
    );
    _maxController = TextEditingController(
      text: widget.initialFilter.maxAmount != null
          ? RupiahInputFormatter.formatDigits(
              widget.initialFilter.maxAmount.toString(),
            )
          : '',
    );
    _minController.addListener(_onAmountChanged);
    _maxController.addListener(_onAmountChanged);
  }

  void _onAmountChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _minController.removeListener(_onAmountChanged);
    _maxController.removeListener(_onAmountChanged);
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  int? _parseAmount(String raw) => RupiahInputFormatter.parse(raw);

  bool _isAmountPresetSelected(_AmountPreset preset) {
    final min = _parseAmount(_minController.text);
    final max = _parseAmount(_maxController.text);
    return min == preset.min && max == preset.max;
  }

  void _applyAmountPreset(_AmountPreset preset) {
    final isAlreadySelected = _isAmountPresetSelected(preset);
    setState(() {
      if (isAlreadySelected) {
        _minController.clear();
        _maxController.clear();
      } else {
        _minController.text = preset.min != null
            ? RupiahInputFormatter.formatDigits(preset.min.toString())
            : '';
        _maxController.text = preset.max != null
            ? RupiahInputFormatter.formatDigits(preset.max.toString())
            : '';
      }
    });
  }

  void _applyDaysPreset(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(Duration(days: days - 1));
    setState(() {
      _startDate = start;
      _endDate = today;
    });
  }

  bool _isPresetSelected(int days) {
    if (_startDate == null || _endDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(Duration(days: days - 1));
    return _sameDay(_startDate!, start) && _sameDay(_endDate!, today);
  }

  void _applyLastMonthPreset() {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month - 1, 1);
    final last = DateTime(now.year, now.month, 0);
    setState(() {
      _startDate = first;
      _endDate = last;
    });
  }

  bool _isLastMonthSelected() {
    if (_startDate == null || _endDate == null) return false;
    final now = DateTime.now();
    final first = DateTime(now.year, now.month - 1, 1);
    final last = DateTime(now.year, now.month, 0);
    return _sameDay(_startDate!, first) && _sameDay(_endDate!, last);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _pickDateRange() async {
    final s = AppStrings.of(
      ref.read(userProfileProvider.select((p) => p.language)),
    );
    final now = DateTime.now();
    final initialRange = (_startDate != null && _endDate != null)
        ? DateTimeRange(start: _startDate!, end: _endDate!)
        : null;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: initialRange,
      helpText: s.filterPickDateRange,
      saveText: s.filterUse,
      cancelText: s.cancel,
    );
    if (picked != null && mounted) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  void _apply() {
    final minAmount = _parseAmount(_minController.text);
    final maxAmount = _parseAmount(_maxController.text);
    Navigator.of(context).pop(
      TransactionFilter(
        query: widget.initialFilter.query,
        type: _type,
        categoryIds: Set<int>.unmodifiable(_selectedCategoryIds),
        cardId: _cardId,
        startDate: _startDate,
        endDate: _endDate,
        minAmount: minAmount,
        maxAmount: maxAmount,
        sort: _sort,
      ),
    );
  }

  void _reset() {
    Navigator.of(context).pop(
      TransactionFilter(query: widget.initialFilter.query),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final dateFormat = DateFormat('d MMM yyyy', language.localeCode);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final expenseCats =
        ref.watch(categoriesByTypeProvider(TransactionKind.expense)).value ??
            const [];
    final incomeCats =
        ref.watch(categoriesByTypeProvider(TransactionKind.income)).value ??
            const [];
    final cards = ref.watch(cardsListProvider).value ?? const [];

    final categories = switch (_type) {
      TransactionKind.expense => expenseCats,
      TransactionKind.income => incomeCats,
      null => [...expenseCats, ...incomeCats],
    };

    return Container(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ds.cardBorder,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  s.filterTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                MihuuButton(
                  label: s.filterReset,
                  variant: MihuuButtonVariant.ghost,
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  onPressed: _reset,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              s.filterSort,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                MihuuChip(
                  label: s.filterSortNewest,
                  selected: _sort == TransactionSort.newest,
                  onTap: () => setState(() => _sort = TransactionSort.newest),
                ),
                MihuuChip(
                  label: s.filterSortOldest,
                  selected: _sort == TransactionSort.oldest,
                  onTap: () => setState(() => _sort = TransactionSort.oldest),
                ),
                MihuuChip(
                  label: s.filterSortHighest,
                  selected: _sort == TransactionSort.highestAmount,
                  onTap: () =>
                      setState(() => _sort = TransactionSort.highestAmount),
                ),
                MihuuChip(
                  label: s.filterSortLowest,
                  selected: _sort == TransactionSort.lowestAmount,
                  onTap: () =>
                      setState(() => _sort = TransactionSort.lowestAmount),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              s.filterType,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                MihuuChip(
                  label: s.filterAll,
                  selected: _type == null,
                  onTap: () => setState(() {
                    _type = null;
                    _selectedCategoryIds.clear();
                  }),
                ),
                MihuuChip(
                  label: s.filterExpense,
                  selected: _type == TransactionKind.expense,
                  onTap: () => setState(() {
                    _type = TransactionKind.expense;
                    _selectedCategoryIds.clear();
                  }),
                ),
                MihuuChip(
                  label: s.filterIncome,
                  selected: _type == TransactionKind.income,
                  onTap: () => setState(() {
                    _type = TransactionKind.income;
                    _selectedCategoryIds.clear();
                  }),
                ),
              ],
            ),
            if (cards.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                s.filterWallet,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  MihuuChip(
                    label: s.filterAll,
                    selected: _cardId == null,
                    onTap: () => setState(() => _cardId = null),
                  ),
                  for (final card in cards)
                    MihuuChip(
                      label: card.name,
                      selected: _cardId == card.id,
                      onTap: () => setState(() {
                        _cardId = _cardId == card.id ? null : card.id;
                      }),
                    ),
                ],
              ),
            ],
            if (categories.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    s.filterCategory,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (_selectedCategoryIds.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Text(
                      '(${s.txSelectedCount(_selectedCategoryIds.length)})',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Builder(
                builder: (context) {
                  final selectedCats = categories
                      .where((c) => _selectedCategoryIds.contains(c.id))
                      .toList();
                  final unselectedCats = categories
                      .where((c) => !_selectedCategoryIds.contains(c.id))
                      .toList();
                  final orderedCategories = [
                    ...selectedCats,
                    ...unselectedCats,
                  ];
                  final visibleLimit =
                      selectedCats.length > _collapsedCategoryLimit
                          ? selectedCats.length
                          : _collapsedCategoryLimit;
                  final canCollapse = orderedCategories.length > visibleLimit;
                  final visibleCategories =
                      (_categoriesExpanded || !canCollapse)
                          ? orderedCategories
                          : orderedCategories.take(visibleLimit).toList();
                  final hiddenCount =
                      orderedCategories.length - visibleCategories.length;

                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      MihuuChip(
                        label: s.filterAll,
                        selected: _selectedCategoryIds.isEmpty,
                        onTap: () => setState(_selectedCategoryIds.clear),
                      ),
                      for (final cat in visibleCategories)
                        MihuuChip(
                          label: cat.name,
                          selected: _selectedCategoryIds.contains(cat.id),
                          onTap: () => setState(() {
                            if (_selectedCategoryIds.contains(cat.id)) {
                              _selectedCategoryIds.remove(cat.id);
                            } else {
                              _selectedCategoryIds.add(cat.id);
                            }
                          }),
                        ),
                      if (canCollapse)
                        MihuuChip(
                          label: _categoriesExpanded
                              ? s.filterShowLess
                              : s.filterShowAll(hiddenCount),
                          selected: false,
                          icon: _categoriesExpanded
                              ? LucideIcons.chevronUp
                              : LucideIcons.chevronDown,
                          onTap: () => setState(
                            () => _categoriesExpanded = !_categoriesExpanded,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
            const SizedBox(height: 16),
            Text(
              s.filterDateRange,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                MihuuChip(
                  label: s.filterLast7Days,
                  selected: _isPresetSelected(7),
                  onTap: () => _applyDaysPreset(7),
                ),
                MihuuChip(
                  label: s.filterLast30Days,
                  selected: _isPresetSelected(30),
                  onTap: () => _applyDaysPreset(30),
                ),
                MihuuChip(
                  label: s.filterLastMonth,
                  selected: _isLastMonthSelected(),
                  onTap: _applyLastMonthPreset,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: MihuuButton(
                    label: (_startDate != null && _endDate != null)
                        ? '${dateFormat.format(_startDate!)} – ${dateFormat.format(_endDate!)}'
                        : s.filterPickDateRange,
                    icon: LucideIcons.calendarRange,
                    variant: MihuuButtonVariant.secondary,
                    height: 44,
                    alignment: Alignment.centerLeft,
                    onPressed: _pickDateRange,
                  ),
                ),
                if (_startDate != null || _endDate != null) ...[
                  const SizedBox(width: 8),
                  MihuuIconButton(
                    icon: LucideIcons.x,
                    tooltip: s.filterClearDate,
                    size: 44,
                    onPressed: () => setState(() {
                      _startDate = null;
                      _endDate = null;
                    }),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Text(
              s.filterAmountRange,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in _amountPresets)
                  MihuuChip(
                    label: preset.label,
                    selected: _isAmountPresetSelected(preset),
                    onTap: () => _applyAmountPreset(preset),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: MihuuTextField(
                    controller: _minController,
                    label: s.filterMin,
                    hint: s.filterMinHint,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [RupiahInputFormatter()],
                    textCapitalization: TextCapitalization.none,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MihuuTextField(
                    controller: _maxController,
                    label: s.filterMax,
                    hint: s.filterMaxHint,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [RupiahInputFormatter()],
                    textCapitalization: TextCapitalization.none,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            MihuuButton(
              label: s.filterApply,
              icon: LucideIcons.check,
              expand: true,
              onPressed: _apply,
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountPreset {
  const _AmountPreset({
    required this.label,
    this.min,
    this.max,
  });

  final String label;
  final int? min;
  final int? max;
}
