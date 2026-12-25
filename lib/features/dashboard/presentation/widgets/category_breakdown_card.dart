import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_animated_mascot.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../../transactions/domain/entities/category_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/widgets/category_icon_helper.dart';
import '../../domain/entities/dashboard_analytics.dart';

class CategoryBreakdownCard extends ConsumerStatefulWidget {
  const CategoryBreakdownCard({
    super.key,
    required this.breakdown,
    this.incomeBreakdown = const [],
    this.transactions = const [],
    this.hideAmount = false,
  });

  final List<CategoryExpenseBreakdown> breakdown;
  final List<CategoryExpenseBreakdown> incomeBreakdown;
  final List<TransactionEntity> transactions;
  final bool hideAmount;

  @override
  ConsumerState<CategoryBreakdownCard> createState() =>
      _CategoryBreakdownCardState();
}

class _CategoryBreakdownCardState extends ConsumerState<CategoryBreakdownCard> {
  int? _selectedCategoryId;
  TransactionKind _activeKind = TransactionKind.expense;

  List<CategoryExpenseBreakdown> get _activeBreakdown =>
      _activeKind == TransactionKind.income
          ? widget.incomeBreakdown
          : widget.breakdown;

  void _toggleCategory(int categoryId) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedCategoryId =
          _selectedCategoryId == categoryId ? null : categoryId;
    });
  }

  void _switchKind(TransactionKind kind) {
    if (_activeKind == kind) return;
    HapticFeedback.selectionClick();
    setState(() {
      _activeKind = kind;
      _selectedCategoryId = null;
    });
  }

  void _handleDonutTap(Offset localPos, double size) {
    final active = _activeBreakdown;
    if (active.isEmpty) return;
    final center = Offset(size / 2, size / 2);
    final dx = localPos.dx - center.dx;
    final dy = localPos.dy - center.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    final outerRadius = size / 2;
    final innerRadius = outerRadius * 0.56;
    if (dist < innerRadius || dist > outerRadius) {
      if (_selectedCategoryId != null) {
        HapticFeedback.selectionClick();
        setState(() => _selectedCategoryId = null);
      }
      return;
    }

    var angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += math.pi * 2;

    final total = active.fold<int>(0, (sum, e) => sum + e.totalAmount);
    if (total <= 0) return;

    var cursor = 0.0;
    for (final item in active) {
      final sweep = (item.totalAmount / total) * math.pi * 2;
      if (angle >= cursor && angle <= cursor + sweep) {
        _toggleCategory(item.categoryId);
        return;
      }
      cursor += sweep;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(
      userProfileProvider.select((p) => p.language),
    );
    final s = AppStrings.of(language);
    final dateFmt = DateFormat('d MMM', language.localeCode);
    final activeBreakdown = _activeBreakdown;
    final selectedItem = _selectedCategoryId == null
        ? null
        : activeBreakdown
            .where((e) => e.categoryId == _selectedCategoryId)
            .firstOrNull;
    final isIncome = _activeKind == TransactionKind.income;
    final activeColor = isIncome ? ds.incomeColor : ds.expenseColor;
    final activeArrowIcon =
        isIncome ? LucideIcons.arrowDownLeft : LucideIcons.arrowUpRight;
    final hiddenSigned = isIncome ? '+ ••••' : '- ••••';

    int amountForCategory(TransactionEntity tx, int categoryId) {
      if (!isIncome && tx.splits.isNotEmpty) {
        return tx.splits
            .where((sp) => sp.categoryId == categoryId)
            .fold<int>(0, (sum, sp) => sum + sp.amount);
      }
      return tx.amount;
    }

    final filteredTx = selectedItem == null
        ? const <TransactionEntity>[]
        : widget.transactions
            .where((tx) {
              if (tx.type != _activeKind) return false;
              if (!isIncome && tx.splits.isNotEmpty) {
                return tx.splits
                    .any((sp) => sp.categoryId == selectedItem.categoryId);
              }
              return tx.categoryId == selectedItem.categoryId;
            })
            .toList(growable: false);
    final totalAmount =
        activeBreakdown.fold<int>(0, (sum, e) => sum + e.totalAmount);

    final card = MihuuSurfaceCard(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.catBreakdownTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (selectedItem != null)
                MihuuChip(
                  label: s.catBreakdownAllChip,
                  selected: true,
                  onTap: () => setState(() => _selectedCategoryId = null),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              MihuuChip(
                label: 'Pengeluaran',
                selected: _activeKind == TransactionKind.expense,
                onTap: () => _switchKind(TransactionKind.expense),
              ),
              const SizedBox(width: 8),
              MihuuChip(
                label: 'Pemasukan',
                selected: _activeKind == TransactionKind.income,
                onTap: () => _switchKind(TransactionKind.income),
              ),
            ],
          ),
          if (activeBreakdown.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              s.catBreakdownHint,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: GestureDetector(
                onTapUp: (details) =>
                    _handleDonutTap(details.localPosition, 168),
                child: SizedBox(
                  width: 168,
                  height: 168,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(168, 168),
                        painter: _DonutChartPainter(
                          breakdown: activeBreakdown,
                          total: totalAmount,
                          selectedCategoryId: _selectedCategoryId,
                          fallbackColor: theme.colorScheme.primary,
                          gapColor: ds.cardBackground,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              selectedItem != null
                                  ? selectedItem.categoryName
                                  : 'Total',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.hideAmount
                                  ? '•••'
                                  : CurrencyFormatter.formatWithStyle(
                                      selectedItem?.totalAmount ?? totalAmount,
                                      AmountDisplayStyle.compact,
                                    ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            if (selectedItem != null)
                              Text(
                                '${selectedItem.sharePercent}%',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ] else
            const SizedBox(height: 14),
          if (activeBreakdown.isEmpty)
            Text(
              _activeKind == TransactionKind.income
                  ? 'Belum ada pemasukan pada periode ini.'
                  : s.catBreakdownEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            for (var i = 0; i < activeBreakdown.length; i++) ...[
              _BreakdownRow(
                item: activeBreakdown[i],
                isIncome: isIncome,
                selected: activeBreakdown[i].categoryId == _selectedCategoryId,
                dimmed: _selectedCategoryId != null &&
                    activeBreakdown[i].categoryId != _selectedCategoryId,
                hideAmount: widget.hideAmount,
                txCountLabel: s.catBreakdownTxCount(
                  activeBreakdown[i].transactionCount,
                ),
                onTap: () => _toggleCategory(activeBreakdown[i].categoryId),
              ),
              if (i < activeBreakdown.length - 1)
                Divider(
                  height: 18,
                  thickness: 1,
                  color: ds.cardBorder.withValues(alpha: 0.4),
                ),
            ],
          if (selectedItem != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.filter,
                        size: 14,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          s.catBreakdownFilterSummary(
                            selectedItem.categoryName,
                            selectedItem.sharePercent,
                            filteredTx.length,
                          ),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        widget.hideAmount
                            ? hiddenSigned
                            : CurrencyFormatter.formatSigned(
                                selectedItem.totalAmount,
                                isIncome: isIncome,
                              ),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: activeColor,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (filteredTx.isEmpty)
                    Text(
                      s.catBreakdownNoDetail,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    for (var i = 0; i < filteredTx.length; i++) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    filteredTx[i].title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    dateFmt.format(filteredTx[i].occurredAt),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              activeArrowIcon,
                              size: 12,
                              color: activeColor,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              widget.hideAmount
                                  ? hiddenSigned
                                  : CurrencyFormatter.formatSigned(
                                      amountForCategory(
                                        filteredTx[i],
                                        selectedItem.categoryId,
                                      ),
                                      isIncome: isIncome,
                                    ),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: activeColor,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (i < filteredTx.length - 1)
                        Divider(
                          height: 1,
                          thickness: 0.8,
                          color: ds.cardBorder.withValues(alpha: 0.35),
                        ),
                    ],
                ],
              ),
            ),
          ],
        ],
      ),
    );

    if (ds.mascotCharacter == MihuuMascotCharacter.none) {
      return card;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        card,
        Positioned(
          top: -24,
          right: 30,
          child: MihuuAnimatedMascot(
            character: ds.mascotCharacter,
            pose: MihuuMascotPose.peeking,
            size: 38,
          ),
        ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  _DonutChartPainter({
    required this.breakdown,
    required this.total,
    required this.selectedCategoryId,
    required this.fallbackColor,
    required this.gapColor,
  });

  final List<CategoryExpenseBreakdown> breakdown;
  final int total;
  final int? selectedCategoryId;
  final Color fallbackColor;
  final Color gapColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 2 - 12;

    if (total <= 0 || breakdown.isEmpty) {
      final paint = Paint()
        ..color = fallbackColor.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22;
      canvas.drawCircle(center, baseRadius, paint);
      return;
    }

    var startAngle = -math.pi / 2;
    for (final item in breakdown) {
      final sweep = (item.totalAmount / total) * math.pi * 2;
      final isSelected = item.categoryId == selectedCategoryId;
      final isDimmed = selectedCategoryId != null && !isSelected;
      final rawColor = item.categoryColorHex != null
          ? Color(item.categoryColorHex!)
          : fallbackColor;

      final paint = Paint()
        ..color = isDimmed ? rawColor.withValues(alpha: 0.28) : rawColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 26 : 20
        ..strokeCap = StrokeCap.butt;

      final rect = Rect.fromCircle(
        center: center,
        radius: isSelected ? baseRadius + 2 : baseRadius,
      );
      canvas.drawArc(
        rect,
        startAngle,
        math.max(0.02, sweep - 0.03),
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.selectedCategoryId != selectedCategoryId ||
        oldDelegate.total != total ||
        oldDelegate.breakdown != breakdown;
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.item,
    required this.isIncome,
    required this.selected,
    required this.dimmed,
    required this.hideAmount,
    required this.txCountLabel,
    required this.onTap,
  });

  final CategoryExpenseBreakdown item;
  final bool isIncome;
  final bool selected;
  final bool dimmed;
  final bool hideAmount;
  final String txCountLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final categoryColor = item.categoryColorHex != null
        ? Color(item.categoryColorHex!)
        : theme.colorScheme.primary;
    final factor = (item.sharePercent.clamp(0, 100)) / 100.0;

    return AnimatedOpacity(
      opacity: dimmed ? 0.48 : 1.0,
      duration: const Duration(milliseconds: 180),
      child: MihuuPressable(
        onTap: onTap,
        pressedScale: 0.985,
        child: Container(
          padding: selected
              ? const EdgeInsets.symmetric(horizontal: 8, vertical: 6)
              : EdgeInsets.zero,
          decoration: selected
              ? BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: categoryColor.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      categoryIconFromKey(item.categoryIconKey),
                      size: 18,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.categoryName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          txCountLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isIncome
                                ? LucideIcons.arrowDownLeft
                                : LucideIcons.arrowUpRight,
                            size: 12,
                            color: isIncome ? ds.incomeColor : ds.expenseColor,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            hideAmount
                                ? (isIncome ? '+ ••••' : '- ••••')
                                : CurrencyFormatter.formatSigned(
                                    item.totalAmount,
                                    isIncome: isIncome,
                                  ),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${item.sharePercent}%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 6,
                  width: double.infinity,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: factor,
                    child: ColoredBox(
                      color: categoryColor,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
