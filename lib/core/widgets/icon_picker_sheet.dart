import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/mihuu_design_system.dart';
import '../utils/icon_keyword_search.dart';
import 'mihuu_ui.dart';

/// Opens a bottom-sheet icon picker with Bahasa Indonesia keyword search.
Future<String?> showMihuuIconPickerSheet({
  required BuildContext context,
  required List<({String key, String label})> choices,
  required String selectedKey,
  required IconData Function(String key) iconBuilder,
  required Color accentColor,
  String title = 'Pilih Ikon',
  String hintText = 'Cari ikon (mis. kopi, bensin, skincare, listrik)',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _MihuuIconPickerSheet(
      choices: choices,
      selectedKey: selectedKey,
      iconBuilder: iconBuilder,
      accentColor: accentColor,
      title: title,
      hintText: hintText,
    ),
  );
}

class _MihuuIconPickerSheet extends StatefulWidget {
  const _MihuuIconPickerSheet({
    required this.choices,
    required this.selectedKey,
    required this.iconBuilder,
    required this.accentColor,
    required this.title,
    required this.hintText,
  });

  final List<({String key, String label})> choices;
  final String selectedKey;
  final IconData Function(String key) iconBuilder;
  final Color accentColor;
  final String title;
  final String hintText;

  @override
  State<_MihuuIconPickerSheet> createState() => _MihuuIconPickerSheetState();
}

class _MihuuIconPickerSheetState extends State<_MihuuIconPickerSheet> {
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
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.78;
    final mutedBg = theme.colorScheme.surfaceContainerHighest;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(
            color: ds.cardBorder.withValues(alpha: 0.72),
            width: ds.borderWidth,
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    MihuuPressable(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: mutedBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          LucideIcons.x,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: mutedBg.withValues(alpha: 0.7),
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
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _query = v),
                          style: theme.textTheme.bodyMedium,
                          textInputAction: TextInputAction.search,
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
                            size: 15,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Flexible(
                child: filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                        child: Center(
                          child: Text(
                            'Ikon untuk "$_query" belum ketemu. Coba kata lain ya.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    : GridView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 8,
                          childAspectRatio: 1,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final choice = filtered[index];
                          final isSelected = widget.selectedKey == choice.key;
                          return Tooltip(
                            message: choice.label,
                            child: InkWell(
                              onTap: () =>
                                  Navigator.of(context).pop(choice.key),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? widget.accentColor
                                          .withValues(alpha: 0.22)
                                      : mutedBg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? widget.accentColor
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: Icon(
                                  widget.iconBuilder(choice.key),
                                  size: 20,
                                  color: isSelected
                                      ? widget.accentColor
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
