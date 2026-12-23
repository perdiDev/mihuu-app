class ParsedReceipt {
  const ParsedReceipt({
    required this.merchantName,
    required this.totalAmount,
    required this.occurredAt,
    required this.items,
    required this.rawText,
    required this.confidenceNote,
  });

  final String? merchantName;

  /// Whole Indonesian Rupiah. `null` when no clear total could be detected.
  final int? totalAmount;

  final DateTime? occurredAt;
  final List<String> items;
  final String rawText;
  final String confidenceNote;

  bool get hasTotal => totalAmount != null && totalAmount! > 0;
}
