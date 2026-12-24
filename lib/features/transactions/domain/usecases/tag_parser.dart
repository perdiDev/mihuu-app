/// Pure Dart parser for extracting and aggregating cross-category #hashtags.
class TagParser {
  const TagParser._();

  static final _hashtagRegex = RegExp(r'#([a-zA-Z0-9_]+)');

  static const List<String> defaultSuggestions = [
    '#jastip',
    '#diskon',
    '#barengteman',
    '#kebutuhan',
    '#selfreward',
  ];

  /// Extracts unique lowercase hashtags (with leading `#`) from free text.
  /// If [rawTag] has no `#` token, treats the trimmed value as a single tag.
  static List<String> extractTags(String? rawTag) {
    if (rawTag == null) return const [];
    final trimmed = rawTag.trim();
    if (trimmed.isEmpty) return const [];

    final matches = _hashtagRegex.allMatches(trimmed);
    if (matches.isEmpty) {
      final normalized = trimmed.toLowerCase().replaceAll(RegExp(r'\s+'), '');
      if (normalized.isEmpty) return const [];
      return [normalized.startsWith('#') ? normalized : '#$normalized'];
    }

    final seen = <String>{};
    final result = <String>[];
    for (final match in matches) {
      final tag = '#${match.group(1)!.toLowerCase()}';
      if (seen.add(tag)) {
        result.add(tag);
      }
    }
    return result;
  }

  /// Toggles [hashtag] inside [currentText] and returns the updated string.
  static String toggleTagInText(String currentText, String hashtag) {
    final normalized = hashtag.startsWith('#')
        ? hashtag.toLowerCase()
        : '#${hashtag.toLowerCase()}';
    final current = currentText.trim();
    if (current.isEmpty) return normalized;

    final tokens = current.split(RegExp(r'\s+'));
    final lowerTokens = tokens.map((t) => t.toLowerCase()).toList();
    final idx = lowerTokens.indexOf(normalized);
    if (idx != -1) {
      tokens.removeAt(idx);
      return tokens.join(' ');
    }
    return '$current $normalized';
  }
}
