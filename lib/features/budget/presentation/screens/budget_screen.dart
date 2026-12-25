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
import '../widgets/budget_category_card.dart';

const _kGroupOrder = [
  BudgetPeriodKind.daily,
  BudgetPeriodKind.weekly,
  BudgetPeriodKind.monthly,
  BudgetPeriodKind.yearly,
  BudgetPeriodKind.customDays,
  BudgetPeriodKind.range,
];

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  BudgetPeriodKind? _periodFilter;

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

    final periodCounts = <BudgetPeriodKind, int>{};
    for (final item in activeItems) {
      periodCounts.update(
        item.budget.periodKind,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    final presentKinds =
        _kGroupOrder.where((k) => (periodCounts[k] ?? 0) > 0).toList();
    final effectivePeriodFilter =
        (_periodFilter != null && presentKinds.contains(_periodFilter))
            ? _periodFilter
            : null;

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
            trailing: inactiveItems.isEmpty
                ? null
                : _ArchiveHeaderButton(
                    count: inactiveItems.length,
                    tooltip: isEn ? 'Paused & Ended' : 'Dijeda & Berakhir',
                    onTap: () => _showArchiveSheet(
                      context,
                      inactiveItems,
                      isEn: isEn,
                    ),
                  ),
          ),
          if (presentKinds.length > 1)
            _SmartPeriodChipBar(
              presentKinds: presentKinds,
              periodCounts: periodCounts,
              totalActiveCount: activeItems.length,
              selectedPeriod: effectivePeriodFilter,
              isEn: isEn,
              onPeriodChanged: (next) => setState(() => _periodFilter = next),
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
                  return _BudgetEmptyState(
                    title: strings.budgetEmptyTitle,
                    subtitle: strings.budgetEmptySubtitle,
                    buttonLabel: strings.budgetAdd,
                    onAdd: () => context.push(
                      '/budget-form',
                      extra: const BudgetFormRouteArgs(),
                    ),
                  );
                }

                if (activeItems.isEmpty && inactiveItems.isNotEmpty) {
                  return _BudgetEmptyState(
                    title: isEn
                        ? 'No active budgets'
                        : 'Belum ada budget aktif',
                    subtitle: isEn
                        ? 'You have ${inactiveItems.length} paused or ended budgets.'
                        : 'Kamu punya ${inactiveItems.length} budget yang dijeda atau berakhir.',
                    buttonLabel: strings.budgetAdd,
                    onAdd: () => context.push(
                      '/budget-form',
                      extra: const BudgetFormRouteArgs(),
                    ),
                    secondaryLabel: isEn ? 'View archive' : 'Lihat arsip',
                    onSecondary: () => _showArchiveSheet(
                      context,
                      inactiveItems,
                      isEn: isEn,
                    ),
                  );
                }

                final filtered = effectivePeriodFilter == null
                    ? activeItems
                    : activeItems
                        .where(
                          (item) =>
                              item.budget.periodKind == effectivePeriodFilter,
                        )
                        .toList();

                final grouped =
                    <BudgetPeriodKind, List<BudgetProgressItem>>{};
                for (final item in filtered) {
                  grouped
                      .putIfAbsent(item.budget.periodKind, () => [])
                      .add(item);
                }

                final entries = <Widget>[];
                final now = DateTime.now();
                for (final kind in _kGroupOrder) {
                  final list = grouped[kind];
                  if (list == null || list.isEmpty) continue;
                  list.sort((a, b) {
                    if (a.isOverBudget != b.isOverBudget) {
                      return a.isOverBudget ? -1 : 1;
                    }
                    final pct = b.usagePercent.compareTo(a.usagePercent);
                    if (pct != 0) return pct;
                    return a.budget.title.compareTo(b.budget.title);
                  });

                  entries.add(
                    _GroupHeader(
                      title: _periodGroupTitle(kind, isEn: isEn),
                      subtitle: _periodGroupSubtitle(
                        kind,
                        now: now,
                        localeCode: language.localeCode,
                        isEn: isEn,
                      ),
                      count: list.length,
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

  Future<void> _showArchiveSheet(
    BuildContext context,
    List<BudgetProgressItem> inactiveItems, {
    required bool isEn,
  }) {
    final ds = MihuuDesignSystem.of(context);
    final sorted = [...inactiveItems]..sort((a, b) {
        final aPaused = a.status == BudgetLifecycleStatus.paused ? 0 : 1;
        final bPaused = b.status == BudgetLifecycleStatus.paused ? 0 : 1;
        if (aPaused != bPaused) return aPaused.compareTo(bPaused);
        return a.budget.title.compareTo(b.budget.title);
      });

    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: ds.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _BudgetArchiveSheet(
        items: sorted,
        isEn: isEn,
        onItemTap: (item) {
          Navigator.of(sheetContext).pop();
          context.push('/budget-detail?budgetId=${item.budget.id}');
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

  String _periodGroupSubtitle(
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
        return isEn ? 'Rolling cycle' : 'Siklus bergulir';
      case BudgetPeriodKind.range:
        return isEn ? 'Fixed window' : 'Jadwal khusus';
    }
  }
}

class _ArchiveHeaderButton extends StatelessWidget {
  const _ArchiveHeaderButton({
    required this.count,
    required this.tooltip,
    required this.onTap,
  });

  final int count;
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
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: ds.cardBorder.withValues(alpha: 0.72),
              width: ds.borderWidth,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.archive,
                size: 15,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Text(
                '$count',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetArchiveSheet extends StatelessWidget {
  const _BudgetArchiveSheet({
    required this.items,
    required this.isEn,
    required this.onItemTap,
  });

  final List<BudgetProgressItem> items;
  final bool isEn;
  final ValueChanged<BudgetProgressItem> onItemTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.78;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            isEn ? 'Paused & Ended' : 'Dijeda & Berakhir',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${items.length}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurfaceVariant,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  MihuuIconButton(
                    icon: LucideIcons.x,
                    iconSize: 18,
                    size: 36,
                    tooltip: isEn ? 'Close' : 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.only(top: 2, bottom: 20),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return BudgetCategoryCard(
                    item: item,
                    onTap: () => onItemTap(item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmartPeriodChipBar extends StatelessWidget {
  const _SmartPeriodChipBar({
    required this.presentKinds,
    required this.periodCounts,
    required this.totalActiveCount,
    required this.selectedPeriod,
    required this.isEn,
    required this.onPeriodChanged,
  });

  final List<BudgetPeriodKind> presentKinds;
  final Map<BudgetPeriodKind, int> periodCounts;
  final int totalActiveCount;
  final BudgetPeriodKind? selectedPeriod;
  final bool isEn;
  final ValueChanged<BudgetPeriodKind?> onPeriodChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            _PeriodChip(
              label: isEn ? 'All' : 'Semua',
              count: totalActiveCount,
              selected: selectedPeriod == null,
              onTap: () => onPeriodChanged(null),
            ),
            for (final kind in presentKinds) ...[
              const SizedBox(width: 8),
              _PeriodChip(
                label: switch (kind) {
                  BudgetPeriodKind.daily => isEn ? 'Daily' : 'Harian',
                  BudgetPeriodKind.weekly => isEn ? 'Weekly' : 'Mingguan',
                  BudgetPeriodKind.monthly => isEn ? 'Monthly' : 'Bulanan',
                  BudgetPeriodKind.yearly => isEn ? 'Yearly' : 'Tahunan',
                  BudgetPeriodKind.customDays => isEn ? 'Custom' : 'Kustom',
                  BudgetPeriodKind.range => isEn ? 'Range' : 'Rentang',
                },
                count: periodCounts[kind] ?? 0,
                selected: selectedPeriod == kind,
                onTap: () => onPeriodChanged(kind),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    return MihuuPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : ds.cardBackground,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : ds.cardBorder.withValues(alpha: 0.72),
            width: ds.borderWidth,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? theme.colorScheme.onPrimary.withValues(alpha: 0.18)
                    : theme.colorScheme.onSurface.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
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
    required this.count,
    required this.theme,
  });

  final String title;
  final String subtitle;
  final int count;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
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
