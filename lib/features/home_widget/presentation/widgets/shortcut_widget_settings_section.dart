import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../domain/entities/home_widget_config.dart';
import '../../domain/entities/shortcut_widget_config.dart';
import 'shortcut_widget_live_preview.dart';
import 'widget_appearance_section.dart';
import 'widget_character_section.dart';

class ShortcutWidgetSettingsSection extends StatelessWidget {
  const ShortcutWidgetSettingsSection({
    super.key,
    required this.shortcutConfig,
    required this.globalConfig,
    required this.onChanged,
    required this.onFollowActiveTheme,
  });

  final ShortcutWidgetConfig shortcutConfig;
  final HomeWidgetConfig globalConfig;
  final ValueChanged<ShortcutWidgetConfig> onChanged;
  final VoidCallback onFollowActiveTheme;

  Future<void> _pickShortcutForSlot(BuildContext context, int slotIndex) async {
    final currentId = shortcutConfig.slotIds[slotIndex];
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ds.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.72,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Pilih Fitur untuk Slot #${slotIndex + 1}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      MihuuIconButton(
                        icon: LucideIcons.x,
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: kHomeShortcutCatalog.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (_, index) {
                      final item = kHomeShortcutCatalog[index];
                      final selected = item.id == currentId;
                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => Navigator.of(sheetContext).pop(item.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? theme.colorScheme.primary
                                    .withValues(alpha: 0.14)
                                : theme.colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? theme.colorScheme.primary
                                  : ds.cardBorder.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  iconForShortcutKey(item.iconKey),
                                  size: 17,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.label,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      item.categoryLabel,
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: theme
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (selected)
                                Icon(
                                  LucideIcons.check,
                                  size: 18,
                                  color: theme.colorScheme.primary,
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
      },
    );

    if (picked != null) {
      onChanged(shortcutConfig.withSlot(slotIndex, picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final items = shortcutConfig.resolvedItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ds.cardBackground.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: ds.cardBorder.withValues(alpha: 0.7)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ikuti Gaya Global',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          shortcutConfig.useGlobalStyle
                              ? 'Warna, font, radius & karakter ikut Widget Utama'
                              : 'Atur tampilan & karakter khusus untuk widget ini',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: shortcutConfig.useGlobalStyle,
                    onChanged: (value) {
                      onChanged(
                        shortcutConfig.copyWith(
                          useGlobalStyle: value,
                          customStyle: value
                              ? shortcutConfig.customStyle
                              : globalConfig,
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tampilkan Judul Widget',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Switch(
                    value: shortcutConfig.showHeader,
                    onChanged: (value) =>
                        onChanged(shortcutConfig.copyWith(showHeader: value)),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tampilkan Label di Tombol',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Switch(
                    value: shortcutConfig.showLabels,
                    onChanged: (value) =>
                        onChanged(shortcutConfig.copyWith(showLabels: value)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Gaya Tombol',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: ShortcutButtonStyle.values.map((styleOption) {
                  final selected = shortcutConfig.buttonStyle == styleOption;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: styleOption == ShortcutButtonStyle.transparent
                            ? 0
                            : 6,
                      ),
                      child: GestureDetector(
                        onTap: () => onChanged(
                          shortcutConfig.copyWith(buttonStyle: styleOption),
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: selected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected
                                  ? theme.colorScheme.primary
                                  : ds.cardBorder.withValues(alpha: 0.6),
                            ),
                          ),
                          child: Text(
                            styleOption.displayName,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? ds.onPrimarySafe
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(growable: false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ds.cardBackground.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: ds.cardBorder.withValues(alpha: 0.7)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Isi 4 Slot Pintasan',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ketuk salah satu slot untuk mengganti fitur tujuannya',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _pickShortcutForSlot(context, i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: ds.cardBorder.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            iconForShortcutKey(items[i].iconKey),
                            size: 17,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Slot #${i + 1} · ${items[i].label}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                items[i].categoryLabel,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (!shortcutConfig.useGlobalStyle) ...[
          const SizedBox(height: 14),
          WidgetAppearanceSection(
            config: shortcutConfig.customStyle,
            onChanged: (nextStyle) =>
                onChanged(shortcutConfig.copyWith(customStyle: nextStyle)),
            onApplyPreset: (preset) => onChanged(
              shortcutConfig.copyWith(
                customStyle: shortcutConfig.customStyle.copyWith(
                  backgroundColorValue: preset.backgroundColorValue,
                  textColorValue: preset.textColorValue,
                  accentColorValue: preset.accentColorValue,
                  widgetOpacity: preset.widgetOpacity,
                  cornerRadius: preset.cornerRadius,
                  character: preset.character,
                  fontFamilyName: preset.fontFamilyName,
                  showBorder: preset.showBorder,
                ),
              ),
            ),
            onFollowActiveTheme: onFollowActiveTheme,
          ),
          const SizedBox(height: 14),
          WidgetCharacterSection(
            config: shortcutConfig.customStyle,
            onChanged: (nextStyle) =>
                onChanged(shortcutConfig.copyWith(customStyle: nextStyle)),
          ),
        ],
      ],
    );
  }
}
