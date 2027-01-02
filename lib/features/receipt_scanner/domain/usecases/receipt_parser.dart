import '../entities/ocr_text_block.dart';
import '../entities/parsed_receipt.dart';

class ReceiptParser {
  const ReceiptParser();

  static final _currencyOrNumberRegex = RegExp(
    r'(?:rp\.?|idr)?\s*([0-9OoIl]+(?:[.,][0-9OoIl]{3})*(?:[.,][0-9OoIl]{2})?)',
    caseSensitive: false,
  );

  static final _dateSlashDashRegex = RegExp(
    r'\b(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})\b',
  );

  static const _ignoredTotalKeywords = [
    'kembali',
    'kembalian',
    'change',
    'subtotal',
    'sub total',
    'sub-total',
    'tunai',
    'cash',
    'bayar',
    'dibayar',
    'diskon',
    'discount',
    'hemat',
    'ppn',
    'pajak',
    'tax',
    'service',
  ];

  static const _priorityTotalPatterns = [
    ['grand total', 'grandtotal'],
    ['total bayar', 'total belanja', 'total tagihan', 'jumlah bayar'],
    ['qris', 'total'],
  ];

  ParsedReceipt parse(List<OcrTextLine> lines) {
    final cleanedLines = lines
        .where((line) => line.text.trim().isNotEmpty)
        .toList();

    if (cleanedLines.isEmpty) {
      return const ParsedReceipt(
        merchantName: null,
        totalAmount: null,
        occurredAt: null,
        items: [],
        rawText: '',
        confidenceNote:
            'Teks struk tidak terbaca. Silakan isi detail transaksi secara manual.',
      );
    }

    final rows = _groupIntoRows(cleanedLines);
    final rawText = rows.map((row) => row.text).join('\n');

    final merchantName = _extractMerchantName(rows);
    final occurredAt = _extractDate(rawText);
    final totalResult = _extractTotal(rows);
    final items = _extractItems(rows);

    final confidenceNote = _buildConfidenceNote(
      totalAmount: totalResult.amount,
      matchedPriority: totalResult.priorityLabel,
      merchantName: merchantName,
    );

    return ParsedReceipt(
      merchantName: merchantName,
      totalAmount: totalResult.amount,
      occurredAt: occurredAt,
      items: items,
      rawText: rawText,
      confidenceNote: confidenceNote,
    );
  }

  List<_VisualRow> _groupIntoRows(List<OcrTextLine> lines) {
    final heights = lines
        .map((line) => line.boundingBox.height)
        .where((h) => h > 0)
        .toList()
      ..sort();
    final medianHeight =
        heights.isEmpty ? 16.0 : heights[heights.length ~/ 2];
    final tolerance = medianHeight * 0.5;

    final sorted = [...lines]
      ..sort((a, b) => a.boundingBox.centerY.compareTo(b.boundingBox.centerY));

    final groups = <List<OcrTextLine>>[];
    for (final line in sorted) {
      List<OcrTextLine>? targetGroup;
      for (final group in groups) {
        final avgY = group
                .map((l) => l.boundingBox.centerY)
                .reduce((a, b) => a + b) /
            group.length;
        if ((line.boundingBox.centerY - avgY).abs() <= tolerance) {
          targetGroup = group;
          break;
        }
      }
      if (targetGroup != null) {
        targetGroup.add(line);
      } else {
        groups.add([line]);
      }
    }

    return groups.map((group) {
      group.sort((a, b) => a.boundingBox.left.compareTo(b.boundingBox.left));
      final text = group.map((l) => l.text.trim()).join(' ').trim();
      final centerY =
          group.map((l) => l.boundingBox.centerY).reduce((a, b) => a + b) /
              group.length;
      return _VisualRow(text: text, centerY: centerY);
    }).toList()
      ..sort((a, b) => a.centerY.compareTo(b.centerY));
  }

  String? _extractMerchantName(List<_VisualRow> rows) {
    for (final row in rows.take(3)) {
      final text = row.text.trim();
      final lower = text.toLowerCase();
      if (text.length < 3) continue;
      if (_containsAny(lower, ['jl.', 'jalan', 'telp', 'npwp', 'struk', 'nota'])) {
        continue;
      }
      if (RegExp(r'^[0-9\s\-/:.]+$').hasMatch(text)) continue;
      return text;
    }
    return null;
  }

  DateTime? _extractDate(String rawText) {
    final match = _dateSlashDashRegex.firstMatch(rawText);
    if (match == null) return null;

    final day = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    var year = int.tryParse(match.group(3)!);
    if (day == null || month == null || year == null) return null;
    if (year < 100) year += 2000;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;

    final dt = DateTime(year, month, day);
    if (dt.year != year || dt.month != month || dt.day != day) return null;
    return dt;
  }

  static const _hardIgnoredTotalKeywords = [
    'kembali',
    'kembalian',
    'change',
    'subtotal',
    'sub total',
    'sub-total',
    'diskon',
    'discount',
    'hemat',
    'ppn',
    'pajak',
    'tax',
    'service',
  ];

  _TotalMatch _extractTotal(List<_VisualRow> rows) {
    for (var priority = 0; priority < _priorityTotalPatterns.length; priority++) {
      final keywords = _priorityTotalPatterns[priority];
      for (final row in rows.reversed) {
        final lower = row.text.toLowerCase();
        if (_containsAny(lower, _hardIgnoredTotalKeywords)) continue;
        // For generic Priority 2 ('qris', 'total'), also ignore standalone
        // payment lines like 'tunai' / 'cash' / 'bayar' / 'dibayar'.
        if (priority >= 2 && _containsAny(lower, _ignoredTotalKeywords)) {
          continue;
        }
        final matchedKeyword = _firstMatch(lower, keywords);
        if (matchedKeyword == null) continue;

        final amount = _extractLastAmount(row.text);
        if (amount != null && amount > 0) {
          return _TotalMatch(amount: amount, priorityLabel: matchedKeyword);
        }
      }
    }

    return const _TotalMatch(amount: null, priorityLabel: null);
  }

  List<String> _extractItems(List<_VisualRow> rows) {
    final items = <String>[];
    for (final row in rows.skip(1)) {
      final lower = row.text.toLowerCase();
      if (_containsAny(lower, _ignoredTotalKeywords)) continue;
      if (_containsAny(lower, ['grand total', 'total', 'qris', 'terima kasih'])) {
        continue;
      }
      if (_dateSlashDashRegex.hasMatch(row.text)) continue;
      final amount = _extractLastAmount(row.text);
      if (amount != null && amount >= 500) {
        items.add(row.text);
      }
    }
    return items;
  }

  int? _extractLastAmount(String rowText) {
    final matches = _currencyOrNumberRegex.allMatches(rowText).toList();
    for (final match in matches.reversed) {
      final rawToken = match.group(1);
      if (rawToken == null) continue;
      final parsed = _normalizeRupiah(rawToken);
      if (parsed != null && parsed >= 100) {
        return parsed;
      }
    }
    return null;
  }

  int? _normalizeRupiah(String token) {
    // Require at least one actual digit so pure-letter words like "LOO" or
    // "OILO" are never misinterpreted as Rupiah amounts.
    if (!RegExp(r'[0-9]').hasMatch(token)) return null;

    // Fix common OCR digit confusions only inside numeric price tokens.
    var cleaned = token
        .replaceAll('O', '0')
        .replaceAll('o', '0')
        .replaceAll('I', '1')
        .replaceAll('l', '1')
        .trim();

    if (cleaned.isEmpty) return null;

    // Strip trailing 2-digit fractional decimals such as ",00", ",50", or ".00"
    // so non-zero cents are never inflated 100x.
    if (RegExp(r'[.,][0-9]{2}$').hasMatch(cleaned)) {
      cleaned = cleaned.substring(0, cleaned.length - 3);
    }

    // Remove Indonesian/international thousands separators.
    final digitsOnly = cleaned.replaceAll(RegExp(r'[.,]'), '');
    if (digitsOnly.isEmpty || !RegExp(r'^[0-9]+$').hasMatch(digitsOnly)) {
      return null;
    }

    return int.tryParse(digitsOnly);
  }

  String _buildConfidenceNote({
    required int? totalAmount,
    required String? matchedPriority,
    required String? merchantName,
  }) {
    if (totalAmount == null) {
      return 'Total belum terdeteksi otomatis. Silakan cek struk dan isi nominalnya ya.';
    }
    final label = matchedPriority == null
        ? 'total'
        : matchedPriority.toUpperCase();
    if (merchantName != null) {
      return 'Nominal diambil dari baris $label. Periksa kembali sebelum menyimpan.';
    }
    return 'Nominal diambil dari baris $label. Nama toko belum terbaca jelas, silakan lengkapi.';
  }

  bool _containsAny(String text, List<String> keywords) =>
      _firstMatch(text, keywords) != null;

  String? _firstMatch(String text, List<String> keywords) {
    for (final keyword in keywords) {
      if (text.contains(keyword)) return keyword;
    }
    return null;
  }
}

class _VisualRow {
  const _VisualRow({required this.text, required this.centerY});

  final String text;
  final double centerY;
}

class _TotalMatch {
  const _TotalMatch({required this.amount, required this.priorityLabel});

  final int? amount;
  final String? priorityLabel;
}
