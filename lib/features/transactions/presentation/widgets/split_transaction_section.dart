import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/rupiah_input_formatter.dart';
import '../../../../core/theme/currency_formatter.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/transaction_split_entity.dart';
import 'category_icon_helper.dart';

class SplitDraftRow {
  SplitDraftRow({
    required this.categoryId,
    int amount = 0,
    String? note,
  })  : amountController = TextEditingController(
          text: amount > 0 ? amount.toString() : '',
        ),
        noteController = TextEditingController(text: note ?? '');

  int categoryId;
  final TextEditingController amountController;
  final TextEditingController noteController;

  int get amount {
    final digits = amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  TransactionSplitEntity toEntity() {
    final noteText = noteController.text.trim();
    return TransactionSplitEntity(
      categoryId: categoryId,
      amount: amount,
      note: noteText.isEmpty ? null : noteText,
    );
  }

  void dispose() {
    amountController.dispose();
    noteController.dispose();
  }
}

class SplitTransactionSection extends ConsumerWidget {
  const SplitTransactionSection({
    super.key,
    required this.enabled,
    required this.totalAmount,
    required this.categories,
    required this.rows,
    required this.onToggle,
    required this.onAddRow,
    required this.onRemoveRow,
    required this.onChanged,
  });

  final bool enabled;
  final int totalAmount;
  final List<CategoryEntity> categories;
  final List<SplitDraftRow> rows;
  final VoidCallback onToggle;
  final VoidCallback onAddRow;
  final ValueChanged<int> onRemoveRow;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final allocated = rows.fold<int>(0, (sum, r) => sum + r.amount);
    final remaining = totalAmount - allocated;
    final matched = totalAmount > 0 && remaining == 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: enabled
            ? theme.colorScheme.primary.withValues(alpha: 0.06)
            : theme.colorScheme.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: enabled
              ? theme.colorScheme.primary.withValues(alpha: 0.35)
              : ds.cardBorder.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MihuuPressable(
            onTap: onToggle,
            child: Row(
              children: [
                Icon(
                  enabled ? LucideIcons.squareCheck : LucideIcons.split,
                  size: 20,
                  color: enabled
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.splitTitle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        s.splitSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (enabled) ...[
            const SizedBox(height: 12),
            for (var i = 0; i < rows.length; i++) ...[
              _SplitRowCard(
                index: i,
                row: rows[i],
                categories: categories,
                canRemove: rows.length > 2,
                s: s,
                onRemove: () => onRemoveRow(i),
                onChanged: onChanged,
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    matched
                        ? s.splitMatched
                        : remaining > 0
                            ? s.splitRemaining(
                                CurrencyFormatter.format(remaining),
                              )
                            : s.splitOver(
                                CurrencyFormatter.format(-remaining),
                              ),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: matched ? ds.incomeColor : ds.expenseColor,
                    ),
                  ),
                ),
                MihuuButton(
                  label: s.splitAdd,
                  icon: LucideIcons.plus,
                  variant: MihuuButtonVariant.secondary,
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  onPressed: onAddRow,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SplitRowCard extends StatelessWidget {
  const _SplitRowCard({
    required this.index,
    required this.row,
    required this.categories,
    required this.canRemove,
    required this.s,
    required this.onRemove,
    required this.onChanged,
  });

  final int index;
  final SplitDraftRow row;
  final List<CategoryEntity> categories;
  final bool canRemove;
  final AppStrings s;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ds.cardBorder.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                s.splitPart(index + 1),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (canRemove)
                MihuuIconButton(
                  icon: LucideIcons.x,
                  tooltip: s.splitRemovePart,
                  size: 26,
                  iconSize: 14,
                  bordered: false,
                  onPressed: onRemove,
                ),
            ],
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((cat) {
                final selected = cat.id == row.categoryId;
                final chipColor = Color(cat.colorHex);
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: MihuuChip(
                    label: cat.name,
                    icon: categoryIconFromKey(cat.iconKey),
                    selected: selected,
                    selectedBackground: chipColor.withValues(alpha: 0.55),
                    selectedForeground: theme.colorScheme.onSurface,
                    unselectedBackground: chipColor.withValues(alpha: 0.14),
                    onTap: () {
                      row.categoryId = cat.id;
                      onChanged();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              controller: row.amountController,
              keyboardType: TextInputType.number,
              inputFormatters: const [RupiahInputFormatter()],
              onChanged: (_) => onChanged(),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decoration: InputDecoration(
                prefixText: 'Rp ',
                prefixStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
                hintText: s.splitAmountHint,
                isDense: true,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
