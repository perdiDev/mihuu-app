import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/currency_formatter.dart';
import '../theme/mihuu_design_system.dart';

/// Minimalist Rupiah slider that snaps to whole-Rupiah detents with haptic ticks.
class DetentBudgetSlider extends StatefulWidget {
  const DetentBudgetSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
  }) : assert(step > 0),
       assert(max > min);

  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  State<DetentBudgetSlider> createState() => _DetentBudgetSliderState();
}

class _DetentBudgetSliderState extends State<DetentBudgetSlider> {
  int? _lastHapticValue;

  int _snap(double raw) {
    final clamped = raw.clamp(widget.min.toDouble(), widget.max.toDouble());
    final stepsFromMin = ((clamped - widget.min) / widget.step).round();
    final snapped = widget.min + (stepsFromMin * widget.step);
    return snapped.clamp(widget.min, widget.max);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);
    final divisions = (widget.max - widget.min) ~/ widget.step;
    final sliderValue = widget.value
        .clamp(widget.min, widget.max)
        .toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 6,
            activeTrackColor: theme.colorScheme.primary,
            inactiveTrackColor:
                theme.colorScheme.onSurface.withValues(alpha: 0.10),
            thumbColor: theme.colorScheme.primary,
            overlayColor: theme.colorScheme.primary.withValues(alpha: 0.14),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
            tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 1.5),
            activeTickMarkColor:
                ds.onPrimarySafe.withValues(alpha: 0.45),
            inactiveTickMarkColor:
                theme.colorScheme.onSurface.withValues(alpha: 0.18),
          ),
          child: Slider(
            value: sliderValue,
            min: widget.min.toDouble(),
            max: widget.max.toDouble(),
            divisions: divisions > 0 ? divisions : null,
            onChanged: (raw) {
              final snapped = _snap(raw);
              if (snapped != _lastHapticValue) {
                _lastHapticValue = snapped;
                HapticFeedback.selectionClick();
              }
              widget.onChanged(snapped);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                CurrencyFormatter.format(widget.min),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                'Langkah ${CurrencyFormatter.format(widget.step)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                CurrencyFormatter.format(widget.max),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
