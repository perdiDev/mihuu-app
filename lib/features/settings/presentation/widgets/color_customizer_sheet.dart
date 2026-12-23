import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/theme/contrast_helper.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/theme/mihuu_theme.dart';
import '../../../../core/theme/theme_preset.dart';
import '../../../../core/theme/widgets/mihuu_surface_card.dart';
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
    final previousHex = initial.toARGB32();
    final picked = await HslColorPickerSheet.show(
      context,
      initialColor: initial,
      title: 'Pilih ${_selectedSlot.label}',
      onChanged: (color) => _applyColor(color),
    );

    if (!mounted) return;
    if (picked == null) {
      if (previousCustomization.isEmpty) {
        await ref
            .read(appThemeProvider.notifier)
            .resetPresetColors(widget.preset);
      } else {
        await _applyColor(Color(previousHex));
      }
    }
  }

  Future<void> _resetColors() async {
    await ref.read(appThemeProvider.notifier).resetPresetColors(widget.preset);
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Warna asli ${widget.preset.displayName} sudah dikembalikan.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(appThemeProvider);
    final customization = themeState.customizationFor(widget.preset);
    final hasCustomColors = !customization.isEmpty;

    final presetTheme = MihuuTheme.buildTheme(
      widget.preset,
      customization: customization,
    );
    final isPresetDark = presetTheme.brightness == Brightness.dark;
    final swatches = ThemePaletteCatalog.swatchesFor(
      slot: _selectedSlot,
      isDark: isPresetDark,
    );
    final selectedColor = _currentSlotColor(presetTheme, _selectedSlot);
    final outerText = Theme.of(context).textTheme;
    final outerScheme = Theme.of(context).colorScheme;
    final outerDs = MihuuDesignSystem.of(context);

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
                      'Sesuaikan Warna',
                      style: outerText.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Khusus untuk tema ${widget.preset.displayName}',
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
                    'Kustom',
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
                ChoiceChip(
                  label: Text(slot.label),
                  selected: _selectedSlot == slot,
                  onSelected: (_) => setState(() => _selectedSlot = slot),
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
              OutlinedButton.icon(
                onPressed: () => _openHslPicker(presetTheme),
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text('Pilih Bebas'),
              ),
              TextButton.icon(
                onPressed: hasCustomColors ? _resetColors : null,
                style: TextButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(outerDs.buttonRadius),
                  ),
                ),
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: const Text('Reset Warna Asli'),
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
            ? Icon(Icons.check_rounded, size: 18, color: checkColor)
            : null,
      ),
    );
  }
}
