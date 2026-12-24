import 'package:material_ui/material_ui.dart';

/// Highlights case-insensitive occurrences of [query] inside [text] using a
/// soft pastel marker background so matching rows stand out immediately.
class HighlightedText extends StatelessWidget {
  const HighlightedText(
    this.text, {
    super.key,
    required this.query,
    this.style,
    this.highlightColor,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  });

  final String text;
  final String query;
  final TextStyle? style;
  final Color? highlightColor;
  final int maxLines;
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context) {
    final trimmed = query.trim();
    if (trimmed.isEmpty || text.isEmpty) {
      return Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = trimmed.toLowerCase();
    final theme = Theme.of(context);
    final markerColor =
        highlightColor ?? theme.colorScheme.primary.withValues(alpha: 0.24);

    final spans = <InlineSpan>[];
    var start = 0;
    while (start < text.length) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index < 0) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }
      final end = index + lowerQuery.length;
      spans.add(
        TextSpan(
          text: text.substring(index, end),
          style: TextStyle(
            backgroundColor: markerColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
      start = end;
    }

    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
