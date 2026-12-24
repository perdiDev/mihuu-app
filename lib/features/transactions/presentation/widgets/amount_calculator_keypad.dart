import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/mihuu_design_system.dart';
import '../../../../core/widgets/mihuu_ui.dart';
import '../../../settings/presentation/providers/user_profile_provider.dart';

/// Custom in-app keypad for Rupiah input with basic integer math operators.
class AmountCalculatorKeypad extends ConsumerWidget {
  const AmountCalculatorKeypad({
    super.key,
    required this.accentColor,
    required this.accentSurface,
    required this.onDigit,
    required this.onOperator,
    required this.onBackspace,
    required this.onClear,
    required this.onEvaluate,
    required this.onDone,
    required this.showEquals,
    this.onQuickAdd,
  });

  final Color accentColor;
  final Color accentSurface;
  final ValueChanged<String> onDigit;
  final ValueChanged<String> onOperator;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback onEvaluate;
  final VoidCallback onDone;
  final bool showEquals;
  final ValueChanged<int>? onQuickAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ds = MihuuDesignSystem.of(context);
    final language = ref.watch(userProfileProvider.select((p) => p.language));
    final s = AppStrings.of(language);
    final radius = (ds.cardRadius * 0.6).clamp(10.0, 16.0);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: ds.cardBackground,
        border: Border(
          top: BorderSide(
            color: ds.cardBorder.withValues(alpha: 0.7),
            width: 1,
          ),
        ),
        boxShadow: ds.shadowStyle == MihuuShadowStyle.hardOffset
            ? const []
            : [
                BoxShadow(
                  color: ds.shadowColor.withValues(
                    alpha: ds.shadowColor.a * 0.45,
                  ),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
          if (onQuickAdd != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  _KeypadButton(
                    label: s.keypadQuick1k,
                    radius: radius,
                    height: 36,
                    compact: true,
                    variant: _KeypadVariant.operator,
                    accentColor: accentColor,
                    accentSurface: accentSurface,
                    onTap: () => onQuickAdd!(1000),
                  ),
                  _KeypadButton(
                    label: s.keypadQuick2k,
                    radius: radius,
                    height: 36,
                    compact: true,
                    variant: _KeypadVariant.operator,
                    accentColor: accentColor,
                    accentSurface: accentSurface,
                    onTap: () => onQuickAdd!(2000),
                  ),
                  _KeypadButton(
                    label: s.keypadQuick5k,
                    radius: radius,
                    height: 36,
                    compact: true,
                    variant: _KeypadVariant.operator,
                    accentColor: accentColor,
                    accentSurface: accentSurface,
                    onTap: () => onQuickAdd!(5000),
                  ),
                  _KeypadButton(
                    label: s.keypadQuick10k,
                    radius: radius,
                    height: 36,
                    compact: true,
                    variant: _KeypadVariant.operator,
                    accentColor: accentColor,
                    accentSurface: accentSurface,
                    onTap: () => onQuickAdd!(10000),
                  ),
                  _KeypadButton(
                    label: s.keypadQuick50k,
                    radius: radius,
                    height: 36,
                    compact: true,
                    variant: _KeypadVariant.operator,
                    accentColor: accentColor,
                    accentSurface: accentSurface,
                    onTap: () => onQuickAdd!(50000),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              _KeypadButton(
                label: 'C',
                radius: radius,
                variant: _KeypadVariant.muted,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: onClear,
              ),
              _KeypadButton(
                label: '÷',
                radius: radius,
                variant: _KeypadVariant.operator,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onOperator('÷'),
              ),
              _KeypadButton(
                label: '×',
                radius: radius,
                variant: _KeypadVariant.operator,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onOperator('×'),
              ),
              _KeypadButton(
                icon: LucideIcons.delete,
                tooltip: s.keypadDelete,
                radius: radius,
                variant: _KeypadVariant.muted,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: onBackspace,
              ),
            ],
          ),
          Row(
            children: [
              _KeypadButton(
                label: '7',
                radius: radius,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onDigit('7'),
              ),
              _KeypadButton(
                label: '8',
                radius: radius,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onDigit('8'),
              ),
              _KeypadButton(
                label: '9',
                radius: radius,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onDigit('9'),
              ),
              _KeypadButton(
                label: '-',
                radius: radius,
                variant: _KeypadVariant.operator,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onOperator('-'),
              ),
            ],
          ),
          Row(
            children: [
              _KeypadButton(
                label: '4',
                radius: radius,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onDigit('4'),
              ),
              _KeypadButton(
                label: '5',
                radius: radius,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onDigit('5'),
              ),
              _KeypadButton(
                label: '6',
                radius: radius,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onDigit('6'),
              ),
              _KeypadButton(
                label: '+',
                radius: radius,
                variant: _KeypadVariant.operator,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onOperator('+'),
              ),
            ],
          ),
          Row(
            children: [
              _KeypadButton(
                label: '1',
                radius: radius,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onDigit('1'),
              ),
              _KeypadButton(
                label: '2',
                radius: radius,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onDigit('2'),
              ),
              _KeypadButton(
                label: '3',
                radius: radius,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onDigit('3'),
              ),
              _KeypadButton(
                label: '=',
                radius: radius,
                variant: showEquals
                    ? _KeypadVariant.accent
                    : _KeypadVariant.operator,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: onEvaluate,
              ),
            ],
          ),
          Row(
            children: [
              _KeypadButton(
                label: '0',
                radius: radius,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onDigit('0'),
              ),
              _KeypadButton(
                label: '000',
                radius: radius,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: () => onDigit('000'),
              ),
              _KeypadButton(
                label: s.keypadDone,
                icon: LucideIcons.check,
                tooltip: s.keypadDone,
                flex: 2,
                radius: radius,
                variant: _KeypadVariant.accent,
                accentColor: accentColor,
                accentSurface: accentSurface,
                onTap: onDone,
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

enum _KeypadVariant { number, operator, muted, accent }

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    this.label,
    this.icon,
    this.tooltip,
    this.flex = 1,
    this.height = 46,
    this.compact = false,
    required this.radius,
    this.variant = _KeypadVariant.number,
    required this.accentColor,
    required this.accentSurface,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final String? tooltip;
  final int flex;
  final double height;
  final bool compact;
  final double radius;
  final _KeypadVariant variant;
  final Color accentColor;
  final Color accentSurface;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ds = MihuuDesignSystem.of(context);

    final (bgColor, fgColor, borderColor) = switch (variant) {
      _KeypadVariant.number => (
          ds.cardBackground,
          theme.colorScheme.onSurface,
          ds.cardBorder.withValues(alpha: 0.5),
        ),
      _KeypadVariant.operator => (
          accentSurface.withValues(alpha: 0.72),
          accentColor,
          accentColor.withValues(alpha: 0.22),
        ),
      _KeypadVariant.muted => (
          theme.colorScheme.onSurface.withValues(alpha: 0.06),
          theme.colorScheme.onSurfaceVariant,
          ds.cardBorder.withValues(alpha: 0.35),
        ),
      _KeypadVariant.accent => (
          accentSurface,
          accentColor,
          accentColor.withValues(alpha: 0.45),
        ),
    };

    final child = Center(
      child: icon != null && label != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: fgColor),
                const SizedBox(width: 6),
                Text(
                  label!,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: fgColor,
                  ),
                ),
              ],
            )
          : icon != null
              ? Icon(icon, size: 20, color: fgColor)
              : Text(
                  label ?? '',
                  maxLines: 1,
                  style: (compact
                          ? theme.textTheme.labelMedium?.copyWith(
                              fontSize: 12.5,
                            )
                          : theme.textTheme.titleMedium)
                      ?.copyWith(
                    fontWeight: variant == _KeypadVariant.number
                        ? FontWeight.w600
                        : FontWeight.w800,
                    color: fgColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
    );

    final button = Padding(
      padding: const EdgeInsets.all(3),
      child: MihuuPressable(
        onTap: onTap,
        pressedScale: 0.94,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: borderColor),
          ),
          child: child,
        ),
      ),
    );

    return Expanded(
      flex: flex,
      child: tooltip != null ? Tooltip(message: tooltip!, child: button) : button,
    );
  }
}
