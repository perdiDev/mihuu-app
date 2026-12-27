import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../cards/domain/entities/card_entity.dart';

/// Shared bottom-sheet wallet/card selector styled to match Mihuu's design
/// system (replaces native DropdownButtonFormField in debt forms).
class DebtWalletPickerField extends StatelessWidget {
  const DebtWalletPickerField({
    super.key,
    required this.cards,
    required this.selectedCardId,
    required this.onSelected,
    this.enabled = true,
  });

  final List<CardEntity> cards;
  final int? selectedCardId;
  final ValueChanged<int> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ds = MihuuDesignSystem.of(context);
    final selected = cards.any((c) => c.id == selectedCardId)
        ? cards.firstWhere((c) => c.id == selectedCardId)
        : cards.first;

    return Opacity(
      opacity: enabled ? 1.0 : 0.6,
      child: MihuuPressable(
        onTap: enabled
            ? () => _showWalletPickerSheet(
                  context: context,
                  cards: cards,
                  selectedId: selected.id,
                  onSelected: onSelected,
                )
            : null,
        pressedScale: 0.985,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: BorderRadius.circular(ds.buttonRadius),
            border: Border.all(
              color: ds.cardBorder.withValues(alpha: 0.8),
              width: ds.borderWidth,
            ),
          ),
          child: Row(
            children: [
              Icon(
                LucideIcons.wallet,
                size: 16,
                color: cs.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  selected.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
              if (enabled)
                Icon(
                  LucideIcons.chevronDown,
                  size: 16,
                  color: cs.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showWalletPickerSheet({
  required BuildContext context,
  required List<CardEntity> cards,
  required int selectedId,
  required ValueChanged<int> onSelected,
}) {
  final cs = Theme.of(context).colorScheme;
  final ds = MihuuDesignSystem.of(context);

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        24 + MediaQuery.of(sheetContext).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: ds.cardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: cs.outlineVariant.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Pilih Dompet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: cards.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, index) {
                final card = cards[index];
                final isSelected = card.id == selectedId;
                return MihuuPressable(
                  onTap: () {
                    onSelected(card.id);
                    Navigator.of(sheetContext).pop();
                  },
                  pressedScale: 0.985,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? cs.primary.withValues(alpha: 0.1)
                          : cs.surfaceContainerHighest.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(ds.buttonRadius),
                      border: Border.all(
                        color: isSelected
                            ? cs.primary.withValues(alpha: 0.45)
                            : ds.cardBorder.withValues(alpha: 0.6),
                        width: ds.borderWidth,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.wallet,
                          size: 18,
                          color: isSelected ? cs.primary : cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            card.name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isSelected ? cs.primary : cs.onSurface,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            LucideIcons.check,
                            size: 18,
                            color: cs.primary,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
