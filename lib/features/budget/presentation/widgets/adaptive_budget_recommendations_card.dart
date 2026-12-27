import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../transactions/presentation/widgets/category_icon_helper.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/usecases/compute_adaptive_budget_recommendations_usecase.dart';
import '../providers/budget_providers.dart';

class AdaptiveBudgetRecommendationsCard extends ConsumerStatefulWidget {
  const AdaptiveBudgetRecommendationsCard({
    super.key,
    required this.isEn,
    this.onlyNew = false,
    this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 12),
    this.onSelect,
  });

  final bool isEn;

  /// When true, hides suggestions that only adjust an already-existing budget.
  final bool onlyNew;

  final EdgeInsetsGeometry padding;

  /// When provided, tapping a suggestion invokes this callback instead of
  /// saving immediately to the database.
  final ValueChanged<AdaptiveBudgetRecommendation>? onSelect;

  @override
  ConsumerState<AdaptiveBudgetRecommendationsCard> createState() =>
      _AdaptiveBudgetRecommendationsCardState();
}

class _AdaptiveBudgetRecommendationsCardState
    extends ConsumerState<AdaptiveBudgetRecommendationsCard> {
  bool _expanded = false;
  int? _applyingCategoryId;

  Future<void> _applyRecommendation(
    AdaptiveBudgetRecommendation rec,
    List<BudgetEntity> allBudgets,
  ) async {
    if (_applyingCategoryId != null) return;
    setState(() => _applyingCategoryId = rec.category.id);

    try {
      final saveBudget = ref.read(saveBudgetUseCaseProvider);
      if (rec.existingBudgetId != null) {
        BudgetEntity? existing;
        for (final b in allBudgets) {
          if (b.id == rec.existingBudgetId) {
            existing = b;
            break;
          }
        }
        if (existing != null) {
          await saveBudget(
            id: existing.id,
            title: existing.title,
            note: existing.note,
            iconKey: existing.iconKey,
            colorHex: existing.colorHex,
            periodKind: existing.periodKind,
            inputAmount: rec.recommendedLimit,
            customDays: existing.customDays,
            startDate: existing.startDate,
            endDate: existing.inclusiveEndDate,
            isActive: existing.isActive,
            alertEnabled: existing.alertEnabled,
            alertThresholdPercent: existing.alertThresholdPercent,
            categoryIds: existing.categories.map((c) => c.id).toList(),
          );
        }
      } else {
        await saveBudget(
          title: rec.category.name,
          iconKey: rec.category.iconKey,
          colorHex: rec.category.colorHex,
          periodKind: BudgetPeriodKind.monthly,
          inputAmount: rec.recommendedLimit,
          categoryIds: [rec.category.id],
        );
      }

      if (!mounted) return;
      final formatted = CurrencyFormatter.format(rec.recommendedLimit);
      showMihuuToast(
        context,
        widget.isEn
            ? '${rec.category.name} budget set to $formatted'
            : 'Budget ${rec.category.name} diatur ke $formatted',
      );
    } catch (_) {
      if (!mounted) return;
      showMihuuToast(
        context,
        widget.isEn
            ? 'Could not apply recommendation. Please try again.'
            : 'Belum bisa menerapkan saran. Coba lagi ya.',
      );
    } finally {
      if (mounted) {
        setState(() => _applyingCategoryId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final recsAsync = ref.watch(adaptiveBudgetRecommendationsProvider);
    final allBudgets =
        ref.watch(allBudgetsProvider).asData?.value ?? const <BudgetEntity>[];
    final rawRecs = recsAsync.asData?.value;
    final recs = widget.onlyNew
        ? rawRecs?.where((r) => !r.isUpdate).toList(growable: false)
        : rawRecs;

    if (recs == null || recs.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final isEn = widget.isEn;
    final visibleCount =
        _expanded ? recs.length : (recs.length > 3 ? 3 : recs.length);
    final visible = recs.take(visibleCount).toList(growable: false);
    final onSelect = widget.onSelect;

    return Padding(
      padding: widget.padding,
      child: MihuuSurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    LucideIcons.sparkles,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEn
                            ? 'Adaptive Budget Suggestions'
                            : 'Rekomendasi Budget Adaptif',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        isEn
                            ? 'Based on your last 3 months of spending'
                            : 'Berdasarkan pengeluaran 3 bulan terakhirmu',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < visible.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 16,
                  thickness: ds.borderWidth,
                  color: ds.cardBorder.withValues(alpha: 0.6),
                ),
              _RecommendationRow(
                rec: visible[i],
                isEn: isEn,
                isApplying: _applyingCategoryId == visible[i].category.id,
                useSelectLabel: onSelect != null,
                onApply: onSelect != null
                    ? () => onSelect(visible[i])
                    : () => _applyRecommendation(visible[i], allBudgets),
              ),
            ],
            if (recs.length > 3) ...[
              const SizedBox(height: 8),
              Center(
                child: MihuuButton(
                  label: _expanded
                      ? (isEn ? 'Show less' : 'Ringkas')
                      : (isEn
                          ? 'Show all (${recs.length})'
                          : 'Lihat semua (${recs.length})'),
                  variant: MihuuButtonVariant.ghost,
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  onPressed: () => setState(() => _expanded = !_expanded),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RecommendationRow extends StatelessWidget {
  const _RecommendationRow({
    required this.rec,
    required this.isEn,
    required this.isApplying,
    required this.onApply,
    this.useSelectLabel = false,
  });

  final AdaptiveBudgetRecommendation rec;
  final bool isEn;
  final bool isApplying;
  final bool useSelectLabel;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(rec.category.colorHex);
    final formattedLimit = CurrencyFormatter.format(rec.recommendedLimit);

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            categoryIconFromKey(rec.category.iconKey),
            size: 17,
            color: color,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rec.category.name,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                isEn ? rec.reasonEn : rec.reasonId,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (rec.isUpdate && rec.currentLimit != null) ...[
                const SizedBox(height: 2),
                Text(
                  '${CurrencyFormatter.format(rec.currentLimit!)} → $formattedLimit',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        MihuuButton(
          label: useSelectLabel
              ? (isEn ? 'Use' : 'Pakai')
              : (isEn ? 'Set $formattedLimit' : 'Atur ke $formattedLimit'),
          variant: MihuuButtonVariant.secondary,
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          onPressed: isApplying ? null : onApply,
        ),
      ],
    );
  }
}
