import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/theme_preset.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../domain/entities/home_widget_config.dart';

class WidgetAppearanceSection extends StatelessWidget {
  const WidgetAppearanceSection({
    super.key,
    required this.config,
    required this.onChanged,
    required this.onApplyPreset,
    required this.onFollowActiveTheme,
  });

  final HomeWidgetConfig config;
  final ValueChanged<HomeWidgetConfig> onChanged;
  final ValueChanged<HomeWidgetStylePreset> onApplyPreset;
  final VoidCallback onFollowActiveTheme;

  Future<void> _pickColor(
    BuildContext context, {
    required String title,
    required Color initial,
    required ValueChanged<int> onSelected,
  }) async {
    var picked = initial;
    final ds = MihuuDesignSystem.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: ds.cardBackground,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: Theme.of(sheetCtx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                ColorPicker(
                  color: picked,
                  onColorChanged: (c) => picked = c,
                  width: 34,
                  height: 34,
                  borderRadius: 10,
                  spacing: 6,
                  runSpacing: 6,
                  pickersEnabled: const <ColorPickerType, bool>{
                    ColorPickerType.primary: true,
                    ColorPickerType.accent: false,
                    ColorPickerType.wheel: true,
                  },
                ),
                const SizedBox(height: 14),
                MihuuButton(
                  label: 'Gunakan Warna',
                  onPressed: () {
                    onSelected(picked.toARGB32());
                    Navigator.pop(sheetCtx);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Preset Gaya',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            MihuuChip(
              label: 'Ikuti Tema Aktif',
              icon: LucideIcons.sparkles,
              selected: false,
              onTap: onFollowActiveTheme,
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 68,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kHomeWidgetStylePresets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final preset = kHomeWidgetStylePresets[index];
              final isSelected =
                  config.backgroundColorValue == preset.backgroundColorValue &&
                      config.accentColorValue == preset.accentColorValue;
              return GestureDetector(
                onTap: () => onApplyPreset(preset),
                child: Container(
                  width: 112,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Color(preset.backgroundColorValue),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? Color(preset.accentColorValue)
                          : ds.cardBorder,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Color(preset.accentColorValue),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Text(
                        preset.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(preset.textColorValue),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        MihuuSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Warna Widget',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ColorSwatchTile(
                      label: 'Latar',
                      color: Color(config.backgroundColorValue),
                      onTap: () => _pickColor(
                        context,
                        title: 'Warna Latar Widget',
                        initial: Color(config.backgroundColorValue),
                        onSelected: (v) => onChanged(
                          config.copyWith(backgroundColorValue: v),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ColorSwatchTile(
                      label: 'Teks',
                      color: Color(config.textColorValue),
                      onTap: () => _pickColor(
                        context,
                        title: 'Warna Teks Widget',
                        initial: Color(config.textColorValue),
                        onSelected: (v) => onChanged(
                          config.copyWith(textColorValue: v),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ColorSwatchTile(
                      label: 'Aksen',
                      color: Color(config.accentColorValue),
                      onTap: () => _pickColor(
                        context,
                        title: 'Warna Aksen & Tombol',
                        initial: Color(config.accentColorValue),
                        onSelected: (v) => onChanged(
                          config.copyWith(accentColorValue: v),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        MihuuSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Transparansi Widget',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${(config.widgetOpacity * 100).round()}%',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                value: config.widgetOpacity,
                min: 0.15,
                max: 1.0,
                divisions: 17,
                onChanged: (v) => onChanged(config.copyWith(widgetOpacity: v)),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Sudut Membulat',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${config.cornerRadius.round()} dp',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                value: config.cornerRadius,
                min: 0,
                max: 36,
                divisions: 18,
                onChanged: (v) => onChanged(config.copyWith(cornerRadius: v)),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tampilkan Garis Tepi',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: config.showBorder,
                    onChanged: (v) => onChanged(config.copyWith(showBorder: v)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        MihuuSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jenis Font',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MihuuFontFamily.values.map((font) {
                  final fam = font.familyName ?? '';
                  final selected = config.fontFamilyName == fam;
                  return MihuuChip(
                    label: font.displayName,
                    selected: selected,
                    onTap: () => onChanged(
                      config.copyWith(fontFamilyName: fam),
                    ),
                  );
                }).toList(growable: false),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ColorSwatchTile extends StatelessWidget {
  const _ColorSwatchTile({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ds = MihuuDesignSystem.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: ds.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ds.cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: ds.cardBorder, width: 1.5),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
