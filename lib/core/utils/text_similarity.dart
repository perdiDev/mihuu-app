import 'dart:math' as math;

/// Pure Dart utilities for normalizing merchant/transaction titles and
/// computing fuzzy similarity scores for offline matching.
abstract final class TextSimilarity {
  static final RegExp _nonAlphanumeric = RegExp(r'[^a-z0-9\s]');
  static final RegExp _multiSpace = RegExp(r'\s+');
  static final RegExp _longDigits = RegExp(r'\b\d{4,}\b');

  static const Set<String> _noiseTokens = {
    'pt',
    'cv',
    'tbk',
    'ud',
    'qris',
    'edc',
    'pos',
    'id',
    'ref',
    'trx',
    'pay',
    'qr',
    'store',
    'cab',
    'cabang',
    'di',
    'ke',
    'dari',
    'dan',
    'the',
  };

  /// Normalizes a raw merchant/transaction title by lowercasing, stripping
  /// punctuation, long numeric reference codes, and common OCR/bank noise.
  static String normalizeMerchantText(String raw) {
    final lower = raw.toLowerCase();
    final cleaned = lower
        .replaceAll(_nonAlphanumeric, ' ')
        .replaceAll(_longDigits, ' ')
        .replaceAll(_multiSpace, ' ')
        .trim();
    if (cleaned.isEmpty) return '';

    final kept = <String>[];
    for (final token in cleaned.split(' ')) {
      if (token.isEmpty) continue;
      if (_noiseTokens.contains(token)) continue;
      kept.add(token);
    }
    return kept.isEmpty ? cleaned : kept.join(' ');
  }

  /// Splits [raw] into meaningful lowercase tokens, filtering short stopwords
  /// and common merchant noise tokens.
  static List<String> tokenize(String raw) {
    final normalized = normalizeMerchantText(raw);
    if (normalized.isEmpty) return const [];
    return normalized
        .split(' ')
        .where((t) => t.length >= 2)
        .toList(growable: false);
  }

  /// Returns a fuzzy similarity score in `[0.0, 1.0]` combining normalized
  /// Levenshtein similarity (good for OCR typos) and token Jaccard similarity
  /// (good for reordered words).
  static double similarityScore(String a, String b) {
    final na = normalizeMerchantText(a);
    final nb = normalizeMerchantText(b);
    if (na.isEmpty || nb.isEmpty) return 0.0;
    if (na == nb) return 1.0;

    final lev = _normalizedLevenshtein(na, nb);
    final ta = na.split(' ').toSet();
    final tb = nb.split(' ').toSet();
    final intersection = ta.intersection(tb).length;
    final union = ta.union(tb).length;
    final jaccard = union == 0 ? 0.0 : intersection / union;

    final combined = (lev * 0.6) + (jaccard * 0.4);
    // Single-token OCR typos have 0 exact Jaccard overlap despite high edit similarity.
    return math.max(lev, combined);
  }

  static double _normalizedLevenshtein(String a, String b) {
    final maxLen = math.max(a.length, b.length);
    if (maxLen == 0) return 1.0;
    final distance = _levenshteinDistance(a, b);
    return 1.0 - (distance / maxLen);
  }

  static int _levenshteinDistance(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    final prev = List<int>.generate(b.length + 1, (i) => i);
    final curr = List<int>.filled(b.length + 1, 0);

    for (var i = 1; i <= a.length; i++) {
      curr[0] = i;
      final ca = a.codeUnitAt(i - 1);
      for (var j = 1; j <= b.length; j++) {
        final cost = ca == b.codeUnitAt(j - 1) ? 0 : 1;
        final deletion = prev[j] + 1;
        final insertion = curr[j - 1] + 1;
        final substitution = prev[j - 1] + cost;
        curr[j] = math.min(math.min(deletion, insertion), substitution);
      }
      for (var j = 0; j <= b.length; j++) {
        prev[j] = curr[j];
      }
    }
    return prev[b.length];
  }
}
