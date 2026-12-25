import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/theme/widgets/mihuu_themed_scaffold.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/budget_entity.dart';
import '../providers/budget_providers.dart';
import '../screens/budget_form_screen.dart';
import '../widgets/adaptive_budget_recommendations_card.dart';
import '../widgets/budget_category_card.dart';

enum _BudgetConditionFilter { overBudget, nearLimit, safe, unused }

enum _BudgetSortOption { priority, highestUsage, lowestRemaining, nameAsc }

const _kGroupOrder = [
  BudgetPeriodKind.daily,
  BudgetPeriodKind.weekly,
  BudgetPeriodKind.monthly,
  BudgetPeriodKind.yearly,
  BudgetPeriodKind.customDays,
  BudgetPeriodKind.range,
];

const _kStatusOrder = [
  BudgetLifecycleStatus.active,
  BudgetLifecycleStatus.upcoming,
  BudgetLifecycleStatus.paused,
  BudgetLifecycleStatus.ended,
];

const _kConditionOrder = [
  _BudgetConditionFilter.overBudget,
  _BudgetConditionFilter.nearLimit,
  _BudgetConditionFilter.safe,
  _BudgetConditionFilter.unused,
];

const _kSortOrder = [
  _BudgetSortOption.priority,
  _BudgetSortOption.highestUsage,
  _BudgetSortOption.lowestRemaining,
  _BudgetSortOption.nameAsc,
];

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  final Set<BudgetPeriodKind> _selectedPeriods = {};
  final Set<BudgetLifecycleStatus> _selectedStatuses = {};
  final Set<_BudgetConditionFilter> _selectedConditions = {};
  bool _showAllStatuses = false;
  _BudgetSortOption _sortOption = _BudgetSortOption.priority;

  bool get _hasActiveFilter =>
      _showAllStatuses ||
      _selectedStatuses.isNotEmpty ||
      _selectedPeriods.isNotEmpty ||
      _selectedConditions.isNotEmpty ||
      _sortOption != _BudgetSortOption.priority;

  void _resetFilters() {
    setState(() {
      _showAllStatuses = false;
      _selectedStatuses.clear();
      _selectedPeriods.clear();
      _selectedConditions.clear();
      _sortOption = _BudgetSortOption.priority;
    });
  }

  bool _matchesCondition(
    BudgetProgressItem item,
    _BudgetConditionFilter condition,
  ) {
    return switch (condition) {
      _BudgetConditionFilter.overBudget => item.isOverBudget,
      _BudgetConditionFilter.nearLimit => item.isNearLimit,
      _BudgetConditionFilter.safe =>
        !item.isOverBudget && !item.isNearLimit && item.spentAmount > 0,
      _BudgetConditionFilter.unused => item.spentAmount == 0,
    };
  }

  int _compareItems(BudgetProgressItem a, BudgetProgressItem b) {
    switch (_sortOption) {
      case _BudgetSortOption.priority:
        if (a.isOverBudget != b.isOverBudget) {
          return a.isOverBudget ? -1 : 1;
        }
        final pct = b.usagePercent.compareTo(a.usagePercent);
        if (pct != 0) return pct;
        return a.budget.title.toLowerCase().compareTo(
              b.budget.title.toLowerCase(),
            );
      case _BudgetSortOption.highestUsage:
        final pct = b.usagePercent.compareTo(a.usagePercent);
        if (pct != 0) return pct;
        return a.budget.title.toLowerCase().compareTo(
              b.budget.title.toLowerCase(),
            );
      case _BudgetSortOption.lowestRemaining:
        final rem = a.remainingAmount.compareTo(b.remainingAmount);
        if (rem != 0) return rem;
        return a.budget.title.toLowerCase().compareTo(
              b.budget.title.toLowerCase(),
            );
      case _BudgetSortOption.nameAsc:
        return a.budget.title.toLowerCase().compareTo(
              b.budget.title.toLowerCase(),
            );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final language = ref.watch(userProfileProvider.select((s) => s.language));
    final isEn = language.isEnglish;
    final strings = AppStrings.of(language);
    final itemsAsync = ref.watch(evaluatedBudgetsProvider);
    final allItems = itemsAsync.value ?? const <BudgetProgressItem>[];
    final activeItems = allItems
        .where((item) => item.status == BudgetLifecycleStatus.active)
        .toList();
    final inactiveItems = allItems
        .where((item) => item.status != BudgetLifecycleStatus.active)
        .toList();

    final hasActiveFilter = _hasActiveFilter;

    final fabBottomOffset =
        MihuuBottomNav.visualHeight + MediaQuery.viewPaddingOf(context).bottom + 4;

    return MihuuThemedScaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(right: 4, bottom: fabBottomOffset),
        child: MihuuFab(
          icon: LucideIcons.plus,
          tooltip: strings.budgetAdd,
          onPressed: () => context.push(
            '/budget-form',
            extra: const BudgetFormRouteArgs(),
          ),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: strings.budgetTitle,
            subtitle: isEn
                ? 'Track active budgets by their own period'
                : 'Pantau budget aktif sesuai periodenya masing-masing',
            trailing: allItems.isEmpty
                ? null
                : _FilterHeaderButton(
                    hasActiveFilter: hasActiveFilter,
                    tooltip: isEn ? 'Filter budgets' : 'Filter budget',
                    onTap: () => _showFilterSheet(context, isEn: isEn),
                  ),
          ),
          if (hasActiveFilter)
            _ActiveFilterPillBar(
              showAllStatuses: _showAllStatuses,
              selectedStatuses: _kStatusOrder
                  .where(_selectedStatuses.contains)
                  .toList(),
              selectedKinds: _kGroupOrder
                  .where(_selectedPeriods.contains)
                  .toList(),
              selectedConditions: _kConditionOrder
                  .where(_selectedConditions.contains)
                  .toList(),
              sortOption: _sortOption,
              isEn: isEn,
              onRemoveAllStatuses: () =>
                  setState(() => _showAllStatuses = false),
              onRemoveStatus: (status) =>
                  setState(() => _selectedStatuses.remove(status)),
              onRemovePeriod: (kind) =>
                  setState(() => _selectedPeriods.remove(kind)),
              onRemoveCondition: (condition) =>
                  setState(() => _selectedConditions.remove(condition)),
              onRemoveSort: () =>
                  setState(() => _sortOption = _BudgetSortOption.priority),
              onReset: _resetFilters,
            ),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    isEn
                        ? 'Sorry, budget data could not be loaded. Please try again.'
                        : 'Maaf, data budget belum bisa dimuat. Coba lagi nanti ya.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              data: (dataItems) {
                if (dataItems.isEmpty) {
                  return ListView(
                    padding: const EdgeInsets.only(top: 4, bottom: 180),
                    children: [
                      AdaptiveBudgetRecommendationsCard(isEn: isEn),
                      _BudgetEmptyState(
                        title: strings.budgetEmptyTitle,
                        subtitle: strings.budgetEmptySubtitle,
                        buttonLabel: strings.budgetAdd,
                        onAdd: () => context.push(
                          '/budget-form',
                          extra: const BudgetFormRouteArgs(),
                        ),
                      ),
                    ],
                  );
                }

                if (!hasActiveFilter &&
                    activeItems.isEmpty &&
                    inactiveItems.isNotEmpty) {
                  return _BudgetEmptyState(
                    title: isEn
                        ? 'No active budgets'
                        : 'Belum ada budget aktif',
                    subtitle: isEn
                        ? 'You have ${inactiveItems.length} paused, upcoming, or ended budgets.'
                        : 'Kamu punya ${inactiveItems.length} budget yang dijeda, akan datang, atau berakhir.',
                    buttonLabel: strings.budgetAdd,
                    onAdd: () => context.push(
                      '/budget-form',
                      extra: const BudgetFormRouteArgs(),
                    ),
                    secondaryLabel: isEn ? 'View archive' : 'Lihat arsip',
                    onSecondary: () => setState(() {
                      _selectedStatuses
                        ..clear()
                        ..addAll(const [
                          BudgetLifecycleStatus.paused,
                          BudgetLifecycleStatus.ended,
                        ]);
                    }),
                  );
                }

                final filtered = dataItems.where((item) {
                  if (!_showAllStatuses) {
                    if (_selectedStatuses.isEmpty) {
                      if (item.status != BudgetLifecycleStatus.active) {
                        return false;
                      }
                    } else if (!_selectedStatuses.contains(item.status)) {
                      return false;
                    }
                  }
                  if (_selectedPeriods.isNotEmpty &&
                      !_selectedPeriods.contains(item.budget.periodKind)) {
                    return false;
                  }
                  if (_selectedConditions.isNotEmpty &&
                      !_selectedConditions.any(
                        (condition) => _matchesCondition(item, condition),
                      )) {
                    return false;
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return _BudgetEmptyState(
                    title: isEn
                        ? 'No matching budgets'
                        : 'Tidak ada budget yang cocok',
                    subtitle: isEn
                        ? 'Try removing or resetting some filters.'
                        : 'Coba hapus atau reset beberapa filter.',
                    buttonLabel: isEn ? 'Reset filter' : 'Reset filter',
                    onAdd: _resetFilters,
                  );
                }

                final grouped =
                    <BudgetPeriodKind, List<BudgetProgressItem>>{};
                for (final item in filtered) {
                  grouped
                      .putIfAbsent(item.budget.periodKind, () => [])
                      .add(item);
                }

                final entries = <Widget>[
                  if (!hasActiveFilter)
                    AdaptiveBudgetRecommendationsCard(isEn: isEn),
                ];
                final now = DateTime.now();
                for (final kind in _kGroupOrder) {
                  final list = grouped[kind];
                  if (list == null || list.isEmpty) continue;
                  list.sort(_compareItems);

                  entries.add(
                    _GroupHeader(
                      title: _periodGroupTitle(kind, isEn: isEn),
                      subtitle: _periodGroupSubtitle(
                        kind,
                        now: now,
                        localeCode: language.localeCode,
                        isEn: isEn,
                      ),
                      theme: theme,
                    ),
                  );
                  for (final item in list) {
                    entries.add(
                      BudgetCategoryCard(
                        item: item,
                        onTap: () => context.push(
                          '/budget-detail?budgetId=${item.budget.id}',
                        ),
                      ),
                    );
                  }
                }

                return ListView(
                  padding: const EdgeInsets.only(top: 4, bottom: 180),
                  children: entries,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showFilterSheet(
    BuildContext context, {
    required bool isEn,
  }) {
    final ds = MihuuDesignSystem.of(context);
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: ds.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _BudgetFilterSheet(
        initialShowAllStatuses: _showAllStatuses,
        initialStatuses: _selectedStatuses,
        initialPeriods: _selectedPeriods,
        initialConditions: _selectedConditions,
        initialSortOption: _sortOption,
        isEn: isEn,
        onApply: (showAll, statuses, periods, conditions, sortOption) {
          setState(() {
            _showAllStatuses = showAll;
            _selectedStatuses
              ..clear()
              ..addAll(statuses);
            _selectedPeriods
              ..clear()
              ..addAll(periods);
            _selectedConditions
              ..clear()
              ..addAll(conditions);
            _sortOption = sortOption;
          });
          Navigator.of(sheetContext).pop();
        },
      ),
    );
  }

  String _periodGroupTitle(BudgetPeriodKind kind, {required bool isEn}) {
    return switch (kind) {
      BudgetPeriodKind.daily => isEn ? 'Daily' : 'Harian',
      BudgetPeriodKind.weekly => isEn ? 'Weekly' : 'Mingguan',
      BudgetPeriodKind.monthly => isEn ? 'Monthly' : 'Bulanan',
      BudgetPeriodKind.yearly => isEn ? 'Yearly' : 'Tahunan',
      BudgetPeriodKind.customDays => isEn ? 'Custom Cycle' : 'Siklus Kustom',
      BudgetPeriodKind.range => isEn ? 'Date Range' : 'Rentang Tanggal',
    };
  }

  String? _periodGroupSubtitle(
    BudgetPeriodKind kind, {
    required DateTime now,
    required String localeCode,
    required bool isEn,
  }) {
    final dayFmt = DateFormat('d MMM', localeCode);
    final monthFmt = DateFormat('MMMM yyyy', localeCode);
    switch (kind) {
      case BudgetPeriodKind.daily:
        return isEn
            ? 'Today, ${dayFmt.format(now)}'
            : 'Hari ini, ${dayFmt.format(now)}';
      case BudgetPeriodKind.weekly:
        final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
        final sunday = DateTime(monday.year, monday.month, monday.day + 6);
        return '${dayFmt.format(monday)}–${dayFmt.format(sunday)}';
      case BudgetPeriodKind.monthly:
        return monthFmt.format(now);
      case BudgetPeriodKind.yearly:
        return '${now.year}';
      case BudgetPeriodKind.customDays:
      case BudgetPeriodKind.range:
        return null;
    }
  }
}

String _statusChipLabel(BudgetLifecycleStatus status, {required bool isEn}) {
  return switch (status) {
    BudgetLifecycleStatus.active => isEn ? 'Active' : 'Aktif',
    BudgetLifecycleStatus.upcoming => isEn ? 'Upcoming' : 'Akan Datang',
    BudgetLifecycleStatus.paused => isEn ? 'Paused' : 'Dijeda',
    BudgetLifecycleStatus.ended => isEn ? 'Ended' : 'Berakhir',
  };
}

String _conditionChipLabel(
  _BudgetConditionFilter condition, {
  required bool isEn,
}) {
  return switch (condition) {
    _BudgetConditionFilter.overBudget =>
      isEn ? 'Over budget' : 'Melebihi batas',
    _BudgetConditionFilter.nearLimit =>
      isEn ? 'Almost full' : 'Hampir habis',
    _BudgetConditionFilter.safe => isEn ? 'Safe' : 'Aman',
    _BudgetConditionFilter.unused => isEn ? 'Unused' : 'Belum terpakai',
  };
}

String _sortOptionLabel(_BudgetSortOption option, {required bool isEn}) {
  return switch (option) {
    _BudgetSortOption.priority => isEn ? 'Priority' : 'Prioritas',
    _BudgetSortOption.highestUsage =>
      isEn ? 'Highest usage' : 'Pemakaian tertinggi',
    _BudgetSortOption.lowestRemaining =>
      isEn ? 'Lowest remaining' : 'Sisa terkecil',
    _BudgetSortOption.nameAsc => isEn ? 'Name (A–Z)' : 'Nama (A–Z)',
  };
}

String _periodChipLabel(BudgetPeriodKind kind, {required bool isEn}) {
  return switch (kind) {
    BudgetPeriodKind.daily => isEn ? 'Daily' : 'Harian',
    BudgetPeriodKind.weekly => isEn ? 'Weekly' : 'Mingguan',
    BudgetPeriodKind.monthly => isEn ? 'Monthly' : 'Bulanan',
    BudgetPeriodKind.yearly => isEn ? 'Yearly' : 'Tahunan',
    BudgetPeriodKind.customDays => isEn ? 'Custom' : 'Kustom',
    BudgetPeriodKind.range => isEn ? 'Range' : 'Rentang',
  };
}

class _FilterHeaderButton extends StatelessWidget {
  const _FilterHeaderButton({
    required this.hasActiveFilter,
    required this.tooltip,
    required this.onTap,
  });

  final bool hasActiveFilter;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return Tooltip(
      message: tooltip,
      child: MihuuPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: hasActiveFilter
                ? theme.colorScheme.primary
                : ds.cardBackground,
            shape: BoxShape.circle,
            border: Border.all(
              color: hasActiveFilter
                  ? theme.colorScheme.primary
                  : ds.cardBorder.withValues(alpha: 0.72),
              width: ds.borderWidth,
            ),
          ),
          child: Icon(
            LucideIcons.slidersHorizontal,
            size: 16,
            color: hasActiveFilter
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _BudgetFilterSheet extends StatefulWidget {
  const _BudgetFilterSheet({
    required this.initialShowAllStatuses,
    required this.initialStatuses,
    required this.initialPeriods,
    required this.initialConditions,
    required this.initialSortOption,
    required this.isEn,
    required this.onApply,
  });

  final bool initialShowAllStatuses;
  final Set<BudgetLifecycleStatus> initialStatuses;
  final Set<BudgetPeriodKind> initialPeriods;
  final Set<_BudgetConditionFilter> initialConditions;
  final _BudgetSortOption initialSortOption;
  final bool isEn;
  final void Function(
    bool showAllStatuses,
    Set<BudgetLifecycleStatus> statuses,
    Set<BudgetPeriodKind> periods,
    Set<_BudgetConditionFilter> conditions,
    _BudgetSortOption sortOption,
  ) onApply;

  @override
  State<_BudgetFilterSheet> createState() => _BudgetFilterSheetState();
}

class _BudgetFilterSheetState extends State<_BudgetFilterSheet> {
  late bool _draftShowAllStatuses = widget.initialShowAllStatuses;
  late final Set<BudgetLifecycleStatus> _draftStatuses = {
    ...widget.initialStatuses,
  };
  late final Set<BudgetPeriodKind> _draftPeriods = {...widget.initialPeriods};
  late final Set<_BudgetConditionFilter> _draftConditions = {
    ...widget.initialConditions,
  };
  late _BudgetSortOption _draftSortOption = widget.initialSortOption;

  bool get _hasDraft =>
      _draftShowAllStatuses ||
      _draftStatuses.isNotEmpty ||
      _draftPeriods.isNotEmpty ||
      _draftConditions.isNotEmpty ||
      _draftSortOption != _BudgetSortOption.priority;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEn = widget.isEn;
    final sectionStyle = theme.textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.onSurfaceVariant,
    );

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEn ? 'Filter Budgets' : 'Filter Budget',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  if (_hasDraft)
                    MihuuButton(
                      label: 'Reset',
                      variant: MihuuButtonVariant.ghost,
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      onPressed: () => setState(() {
                        _draftShowAllStatuses = false;
                        _draftStatuses.clear();
                        _draftPeriods.clear();
                        _draftConditions.clear();
                        _draftSortOption = _BudgetSortOption.priority;
                      }),
                    ),
                  const SizedBox(width: 4),
                  MihuuIconButton(
                    icon: LucideIcons.x,
                    iconSize: 18,
                    size: 36,
                    tooltip: isEn ? 'Close' : 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Status', style: sectionStyle),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          MihuuChip(
                            label: isEn ? 'All' : 'Semua',
                            selected: _draftShowAllStatuses,
                            onTap: () {
                              setState(() {
                                _draftShowAllStatuses = !_draftShowAllStatuses;
                                if (_draftShowAllStatuses) {
                                  _draftStatuses.clear();
                                }
                              });
                            },
                          ),
                          for (final status in _kStatusOrder)
                            MihuuChip(
                              label: _statusChipLabel(status, isEn: isEn),
                              selected: _draftStatuses.contains(status),
                              onTap: () {
                                setState(() {
                                  _draftShowAllStatuses = false;
                                  if (!_draftStatuses.add(status)) {
                                    _draftStatuses.remove(status);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(isEn ? 'Period' : 'Periode', style: sectionStyle),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final kind in _kGroupOrder)
                            MihuuChip(
                              label: _periodChipLabel(kind, isEn: isEn),
                              selected: _draftPeriods.contains(kind),
                              onTap: () {
                                setState(() {
                                  if (!_draftPeriods.add(kind)) {
                                    _draftPeriods.remove(kind);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(isEn ? 'Condition' : 'Kondisi', style: sectionStyle),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final condition in _kConditionOrder)
                            MihuuChip(
                              label:
                                  _conditionChipLabel(condition, isEn: isEn),
                              selected: _draftConditions.contains(condition),
                              onTap: () {
                                setState(() {
                                  if (!_draftConditions.add(condition)) {
                                    _draftConditions.remove(condition);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(isEn ? 'Sort' : 'Urutkan', style: sectionStyle),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in _kSortOrder)
                            MihuuChip(
                              label: _sortOptionLabel(option, isEn: isEn),
                              selected: _draftSortOption == option,
                              onTap: () =>
                                  setState(() => _draftSortOption = option),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              MihuuButton(
                label: isEn ? 'Apply' : 'Terapkan',
                expand: true,
                height: 46,
                onPressed: () => widget.onApply(
                  _draftShowAllStatuses,
                  _draftStatuses,
                  _draftPeriods,
                  _draftConditions,
                  _draftSortOption,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveFilterPillBar extends StatelessWidget {
  const _ActiveFilterPillBar({
    required this.showAllStatuses,
    required this.selectedStatuses,
    required this.selectedKinds,
    required this.selectedConditions,
    required this.sortOption,
    required this.isEn,
    required this.onRemoveAllStatuses,
    required this.onRemoveStatus,
    required this.onRemovePeriod,
    required this.onRemoveCondition,
    required this.onRemoveSort,
    required this.onReset,
  });

  final bool showAllStatuses;
  final List<BudgetLifecycleStatus> selectedStatuses;
  final List<BudgetPeriodKind> selectedKinds;
  final List<_BudgetConditionFilter> selectedConditions;
  final _BudgetSortOption sortOption;
  final bool isEn;
  final VoidCallback onRemoveAllStatuses;
  final ValueChanged<BudgetLifecycleStatus> onRemoveStatus;
  final ValueChanged<BudgetPeriodKind> onRemovePeriod;
  final ValueChanged<_BudgetConditionFilter> onRemoveCondition;
  final VoidCallback onRemoveSort;
  final VoidCallback onReset;

  Widget _buildPill(
    BuildContext context, {
    required String label,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return MihuuPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 9, 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onPrimary,
              ),
            ),
            const SizedBox(width: 5),
            Icon(
              LucideIcons.x,
              size: 13,
              color: theme.colorScheme.onPrimary.withValues(alpha: 0.85),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            if (showAllStatuses) ...[
              _buildPill(
                context,
                label: isEn ? 'All' : 'Semua',
                onTap: onRemoveAllStatuses,
              ),
              const SizedBox(width: 8),
            ],
            for (final status in selectedStatuses) ...[
              _buildPill(
                context,
                label: _statusChipLabel(status, isEn: isEn),
                onTap: () => onRemoveStatus(status),
              ),
              const SizedBox(width: 8),
            ],
            for (final kind in selectedKinds) ...[
              _buildPill(
                context,
                label: _periodChipLabel(kind, isEn: isEn),
                onTap: () => onRemovePeriod(kind),
              ),
              const SizedBox(width: 8),
            ],
            for (final condition in selectedConditions) ...[
              _buildPill(
                context,
                label: _conditionChipLabel(condition, isEn: isEn),
                onTap: () => onRemoveCondition(condition),
              ),
              const SizedBox(width: 8),
            ],
            if (sortOption != _BudgetSortOption.priority) ...[
              _buildPill(
                context,
                label: _sortOptionLabel(sortOption, isEn: isEn),
                onTap: onRemoveSort,
              ),
              const SizedBox(width: 8),
            ],
            MihuuPressable(
              onTap: onReset,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: ds.cardBackground,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: ds.cardBorder.withValues(alpha: 0.72),
                    width: ds.borderWidth,
                  ),
                ),
                child: Text(
                  'Reset',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.title,
    required this.subtitle,
    required this.theme,
  });

  final String title;
  final String? subtitle;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(width: 12),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BudgetEmptyState extends StatelessWidget {
  const _BudgetEmptyState({
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onAdd,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onAdd;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: MihuuSurfaceCard(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.11),
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.chartPie,
                size: 30,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            MihuuButton(
              label: buttonLabel,
              icon: LucideIcons.plus,
              variant: MihuuButtonVariant.soft,
              height: 44,
              onPressed: onAdd,
            ),
            if (secondaryLabel != null && onSecondary != null) ...[
              const SizedBox(height: 8),
              MihuuButton(
                label: secondaryLabel!,
                variant: MihuuButtonVariant.ghost,
                height: 40,
                onPressed: onSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
