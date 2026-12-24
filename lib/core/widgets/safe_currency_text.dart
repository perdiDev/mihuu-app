import 'package:material_ui/material_ui.dart';

/// Guards currency figures against ellipsis truncation or overflow when
/// amounts reach hundreds of millions or when system font scaling is large.
class SafeCurrencyText extends StatelessWidget {
  const SafeCurrencyText(
    this.text, {
    super.key,
    required this.style,
    this.alignment = Alignment.centerLeft,
    this.maxTextScale = 1.25,
    this.maxLines = 1,
  });

  final String text;
  final TextStyle? style;
  final AlignmentGeometry alignment;
  final double maxTextScale;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final currentScaler = MediaQuery.textScalerOf(context);
    final clampedScaler = currentScaler.clamp(
      minScaleFactor: 0.85,
      maxScaleFactor: maxTextScale,
    );

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: clampedScaler),
        child: Text(
          text,
          style: style,
          maxLines: maxLines,
          softWrap: false,
        ),
      ),
    );
  }
}
