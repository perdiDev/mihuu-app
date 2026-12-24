import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/mihuu_design_system.dart';
import '../utils/icon_keyword_search.dart';
import 'mihuu_ui.dart';

/// Reusable icon picker with Bahasa Indonesia keyword search
/// (e.g. "kopi", "skincare", "motor", "kado").
class SearchableIconPicker extends StatefulWidget {
  const SearchableIconPicker({
    super.key,
    required this.choices,
    required this.selectedKey,
    required this.onSelected,
    required this.iconBuilder,
    this.hintText = 'Cari ikon (mis. kopi, skincare, motor, kado)',
  });

  final List<({String key, String label})> choices;
  final String selectedKey;
  final ValueChanged<String> onSelected;
  final IconData Function(String key) iconBuilder;
  final String hintText;

  @override
  State<SearchableIconPicker> createState() => _SearchableIconPickerState();
}

class _SearchableIconPickerState extends State<SearchableIconPicker> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final filtered = filterSavingsIconChoices(widget.choices, _query);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: ds.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: ds.cardBorder.withValues(alpha: 0.72),
              width: ds.borderWidth,
            ),
          ),
          child: Row(
            children: [
              Icon(
                LucideIcons.search,
                size: 15,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  style: theme.textTheme.bodySmall,
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    hintStyle: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.65),
                    ),
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (_query.isNotEmpty)
                MihuuPressable(
                  onTap: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                  child: Icon(
                    LucideIcons.x,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Ikon untuk "$_query" belum ketemu. Coba kata lain ya.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: filtered.map((choice) {
              return MihuuChip(
                label: choice.label,
                icon: widget.iconBuilder(choice.key),
                selected: widget.selectedKey == choice.key,
                onTap: () => widget.onSelected(choice.key),
              );
            }).toList(),
          ),
      ],
    );
  }
}
