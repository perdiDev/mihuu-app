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
import '../../../../core/widgets/month_year_grid_picker.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/presentation/providers/transaction_providers.dart';
import '../providers/budget_providers.dart';
import '../screens/budget_form_screen.dart';
import '../widgets/budget_category_card.dart';
import '../widgets/budget_summary_card.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(
      userProfileProvider.select((s) => s.language),
    );
    final strings = AppStrings.of(language);
    final monthFormat = DateFormat('MMMM yyyy', language.localeCode);
    final selectedMonth = ref.watch(selectedMonthProvider);
    final summaryAsync = ref.watch(
      monthlyBudgetSummaryProvider(
        year: selectedMonth.year,
        month: selectedMonth.month,
      ),
    );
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
            extra: BudgetFormRouteArgs(
              year: selectedMonth.year,
              month: selectedMonth.month,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          MihuuHeader(
            title: strings.budgetTitle,
            subtitle: strings.budgetSubtitle,
          ),
          _BudgetMonthBar(
            label: monthFormat.format(selectedMonth),
            previousTooltip: language.isEnglish ? 'Previous month' : 'Bulan sebelumnya',
            nextTooltip: language.isEnglish ? 'Next month' : 'Bulan berikutnya',
            onTapLabel: () async {
              final picked = await showMonthYearGridPicker(
                context,
                initialMonth: selectedMonth,
                monthsWithData: const <String>{},
              );
              if (picked != null) {
                ref.read(selectedMonthProvider.notifier).setMonth(picked);
              }
            },
            onPrevious: () =>
                ref.read(selectedMonthProvider.notifier).previousMonth(),
            onNext: () => ref.read(selectedMonthProvider.notifier).nextMonth(),
          ),
          Expanded(
            child: summaryAsync.when(
              loading: () => const Center(child: MihuuLoader()),
              error: (_, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    language.isEnglish
                        ? 'Sorry, budget data could not be loaded. Please try again.'
                        : 'Maaf, data budget belum bisa dimuat. Coba lagi nanti ya.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              data: (summary) {
                if (summary.items.isEmpty) {
                  return _BudgetEmptyState(
                    title: strings.budgetEmptyTitle,
                    subtitle: strings.budgetEmptySubtitle,
                    buttonLabel: strings.budgetAdd,
                    onAdd: () => context.push(
                      '/budget-form',
                      extra: BudgetFormRouteArgs(
                        year: selectedMonth.year,
                        month: selectedMonth.month,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 180),
                  itemCount: summary.items.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: BudgetSummaryCard(
                          monthLabel: monthFormat.format(selectedMonth),
                          summary: summary,
                        ),
                      );
                    }
                    final item = summary.items[index - 1];
                    return BudgetCategoryCard(
                      item: item,
                      onTap: () => context.push(
                        '/budget-detail?categoryId=${item.budget.category.id}'
                        '&year=${selectedMonth.year}'
                        '&month=${selectedMonth.month}',
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetMonthBar extends StatelessWidget {
  const _BudgetMonthBar({
    required this.label,
    required this.previousTooltip,
    required this.nextTooltip,
    required this.onTapLabel,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final String previousTooltip;
  final String nextTooltip;
  final VoidCallback onTapLabel;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.72),
            width: ds.borderWidth,
          ),
        ),
        child: Row(
          children: [
            MihuuIconButton(
              tooltip: previousTooltip,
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
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Center(
                    child: Text(
                      label,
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
  });

  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onAdd;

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
          ],
        ),
      ),
    );
  }
}
