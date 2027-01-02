import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/contrast_helper.dart';
import '../../../../core/theme/mihuu_theme.dart';
import '../../../../core/theme/theme_preset.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../providers/user_profile_provider.dart';
import 'hsl_color_picker.dart';
import 'theme_palette_catalog.dart';

class ColorCustomizerPanel extends ConsumerStatefulWidget {
  const ColorCustomizerPanel({super.key, required this.preset});

  final MihuuThemePreset preset;

  @override
  ConsumerState<ColorCustomizerPanel> createState() =>
      _ColorCustomizerPanelState();
}

class _ColorCustomizerPanelState extends ConsumerState<ColorCustomizerPanel> {
  ThemeColorSlot _selectedSlot = ThemeColorSlot.primary;

  Color _currentSlotColor(ThemeData presetTheme, ThemeColorSlot slot) {
    final scheme = presetTheme.colorScheme;
    return switch (slot) {
      ThemeColorSlot.primary => scheme.primary,
      ThemeColorSlot.accent => scheme.secondary,
      ThemeColorSlot.surfaceBg => presetTheme.scaffoldBackgroundColor,
    };
  }

  Future<void> _applyColor(Color color) async {
    final notifier = ref.read(appThemeProvider.notifier);
    final hex = color.toARGB32();
    switch (_selectedSlot) {
      case ThemeColorSlot.primary:
        await notifier.updatePresetColors(widget.preset, primaryHex: hex);
      case ThemeColorSlot.accent:
        await notifier.updatePresetColors(widget.preset, accentHex: hex);
      case ThemeColorSlot.surfaceBg:
        await notifier.updatePresetColors(widget.preset, surfaceBgHex: hex);
    }
  }

  Future<void> _openHslPicker(ThemeData presetTheme) async {
    final previousCustomization = ref
        .read(appThemeProvider)
        .customizationFor(widget.preset);
    final initial = _currentSlotColor(presetTheme, _selectedSlot);
    final isEn =
        ref.read(userProfileProvider).language == AppLanguage.en;
    final picked = await HslColorPickerSheet.show(
      context,
      initialColor: initial,
      title: isEn
          ? 'Choose ${_selectedSlot.label}'
          : 'Pilih ${_selectedSlot.label}',
      isEn: isEn,
      onChanged: (color) => _applyColor(color),
    );

    if (!mounted) return;
    if (picked == null) {
      final notifier = ref.read(appThemeProvider.notifier);
      await notifier.resetPresetColors(widget.preset);
      if (!previousCustomization.isEmpty) {
        await notifier.updatePresetColors(
          widget.preset,
          primaryHex: previousCustomization.primaryHex,
          accentHex: previousCustomization.accentHex,
          surfaceBgHex: previousCustomization.surfaceBgHex,
        );
      }
    }
  }

  Future<void> _resetColors() async {
    await ref.read(appThemeProvider.notifier).resetPresetColors(widget.preset);
    if (!mounted) return;

    final isEn =
        ref.read(userProfileProvider).language == AppLanguage.en;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEn
              ? 'Original colors for ${widget.preset.displayName} restored.'
              : 'Warna asli ${widget.preset.displayName} sudah dikembalikan.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(appThemeProvider);
    final isEn =
        ref.watch(userProfileProvider.select((p) => p.language)) ==
            AppLanguage.en;
    final customization = themeState.customizationFor(widget.preset);
    final hasCustomColors = !customization.isEmpty;

    final presetTheme = MihuuTheme.buildTheme(
      widget.preset,
      customization: customization,
      brightness: Theme.of(context).brightness,
    );
    final isPresetDark = presetTheme.brightness == Brightness.dark;
    final swatches = ThemePaletteCatalog.swatchesFor(
      slot: _selectedSlot,
      isDark: isPresetDark,
    );
    final selectedColor = _currentSlotColor(presetTheme, _selectedSlot);
    final outerText = Theme.of(context).textTheme;
    final outerScheme = Theme.of(context).colorScheme;

    return MihuuSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Customize Colors' : 'Sesuaikan Warna',
                      style: outerText.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      isEn
                          ? 'For ${widget.preset.displayName} theme only'
                          : 'Khusus untuk tema ${widget.preset.displayName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: outerText.bodySmall?.copyWith(
                        color: outerScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasCustomColors)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: outerScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isEn ? 'Custom' : 'Kustom',
                    style: outerText.labelSmall?.copyWith(
                      color: outerScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final slot in ThemeColorSlot.values)
                MihuuChip(
                  label: slot.label,
                  selected: _selectedSlot == slot,
                  onTap: () => setState(() => _selectedSlot = slot),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: swatches.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final color = swatches[index];
                final isSelected =
                    color.toARGB32() == selectedColor.toARGB32();
                return _SwatchCircle(
                  color: color,
                  isSelected: isSelected,
                  borderColor: outerScheme.outline,
                  selectedRingColor: outerScheme.primary,
                  onTap: () => _applyColor(color),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              MihuuButton(
                label: isEn ? 'Custom Pick' : 'Pilih Bebas',
                icon: LucideIcons.slidersHorizontal,
                variant: MihuuButtonVariant.secondary,
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                onPressed: () => _openHslPicker(presetTheme),
              ),
              MihuuButton(
                label: isEn ? 'Reset Original Colors' : 'Reset Warna Asli',
                icon: LucideIcons.refreshCw,
                variant: MihuuButtonVariant.ghost,
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                onPressed: hasCustomColors ? _resetColors : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SwatchCircle extends StatelessWidget {
  const _SwatchCircle({
    required this.color,
    required this.isSelected,
    required this.borderColor,
    required this.selectedRingColor,
    required this.onTap,
  });

  final Color color;
  final bool isSelected;
  final Color borderColor;
  final Color selectedRingColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final checkColor = ContrastHelper.onColor(color);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? selectedRingColor : borderColor,
            width: isSelected ? 2.8 : 1.2,
          ),
        ),
        child: isSelected
            ? Icon(LucideIcons.check, size: 18, color: checkColor)
            : null,
      ),
    );
  }
}
