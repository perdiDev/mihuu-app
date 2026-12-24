import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/contrast_helper.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';

class HslColorPickerSheet extends StatefulWidget {
  const HslColorPickerSheet({
    super.key,
    required this.initialColor,
    required this.title,
    required this.onChanged,
    this.isEn = false,
  });

  final Color initialColor;
  final String title;
  final ValueChanged<Color> onChanged;
  final bool isEn;

  static Future<Color?> show(
    BuildContext context, {
    required Color initialColor,
    required String title,
    required ValueChanged<Color> onChanged,
    bool isEn = false,
  }) {
    return showModalBottomSheet<Color>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => HslColorPickerSheet(
        initialColor: initialColor,
        title: title,
        onChanged: onChanged,
        isEn: isEn,
      ),
    );
  }

  @override
  State<HslColorPickerSheet> createState() => _HslColorPickerSheetState();
}

class _HslColorPickerSheetState extends State<HslColorPickerSheet> {
  late HSLColor _hsl;

  @override
  void initState() {
    super.initState();
    _hsl = HSLColor.fromColor(widget.initialColor);
  }

  Color get _currentColor => _hsl.toColor();

  void _updateHsl(HSLColor next) {
    setState(() => _hsl = next);
    widget.onChanged(next.toColor());
  }

  String _formatHex(Color color) {
    final value = color.toARGB32() & 0x00FFFFFF;
    return '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final ds = MihuuDesignSystem.of(context);
    final previewColor = _currentColor;
    final onPreview = ContrastHelper.onColor(previewColor);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: previewColor,
                  borderRadius: BorderRadius.circular(ds.buttonRadius),
                  border: Border.all(
                    color: colorScheme.outline,
                    width: ds.borderWidth,
                  ),
                ),
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.isEn ? 'Color Preview' : 'Pratinjau Warna',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: onPreview,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatHex(previewColor),
                      style: textTheme.labelLarge?.copyWith(
                        color: onPreview,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _HslSliderRow(
                label: widget.isEn ? 'Hue' : 'Corak (Hue)',
                valueText: '${_hsl.hue.round()}°',
                value: _hsl.hue,
                min: 0,
                max: 360,
                gradient: LinearGradient(
                  colors: [
                    for (var hue = 0.0; hue <= 360.0; hue += 60.0)
                      HSLColor.fromAHSL(
                        1,
                        hue,
                        _hsl.saturation.clamp(0.35, 1.0),
                        _hsl.lightness.clamp(0.35, 0.72),
                      ).toColor(),
                  ],
                ),
                onChanged: (value) => _updateHsl(_hsl.withHue(value)),
              ),
              const SizedBox(height: 10),
              _HslSliderRow(
                label: widget.isEn ? 'Saturation' : 'Kepekatan',
                valueText: '${(_hsl.saturation * 100).round()}%',
                value: _hsl.saturation,
                min: 0,
                max: 1,
                gradient: LinearGradient(
                  colors: [
                    _hsl.withSaturation(0).toColor(),
                    _hsl.withSaturation(1).toColor(),
                  ],
                ),
                onChanged: (value) => _updateHsl(_hsl.withSaturation(value)),
              ),
              const SizedBox(height: 10),
              _HslSliderRow(
                label: widget.isEn ? 'Lightness' : 'Kecerahan',
                valueText: '${(_hsl.lightness * 100).round()}%',
                value: _hsl.lightness,
                min: 0.08,
                max: 0.96,
                gradient: LinearGradient(
                  colors: [
                    _hsl.withLightness(0.08).toColor(),
                    _hsl.withLightness(0.52).toColor(),
                    _hsl.withLightness(0.96).toColor(),
                  ],
                ),
                onChanged: (value) => _updateHsl(_hsl.withLightness(value)),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: MihuuButton(
                      label: widget.isEn ? 'Cancel' : 'Batal',
                      variant: MihuuButtonVariant.secondary,
                      height: 46,
                      expand: true,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MihuuButton(
                      label: widget.isEn ? 'Use Color' : 'Pakai Warna',
                      height: 46,
                      expand: true,
                      onPressed: () => Navigator.of(context).pop(previewColor),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HslSliderRow extends StatelessWidget {
  const _HslSliderRow({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.gradient,
    required this.onChanged,
  });

  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final Gradient gradient;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final clampedValue = value.clamp(min, max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              valueText,
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 14,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: colorScheme.outline.withValues(alpha: 0.6),
                ),
              ),
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 14,
                activeTrackColor: Colors.transparent,
                inactiveTrackColor: Colors.transparent,
                thumbColor: colorScheme.surface,
                overlayColor: colorScheme.primary.withValues(alpha: 0.16),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
              ),
              child: Slider(
                value: clampedValue,
                min: min,
                max: max,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
