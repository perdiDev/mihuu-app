import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../transactions/domain/entities/category_entity.dart';

class ImportedTransactionDraft {
  const ImportedTransactionDraft({
    required this.title,
    required this.amount,
    required this.type,
    required this.occurredAt,
    this.note,
    this.selected = true,
    this.suggestedCategoryId,
    this.suggestedTag,
  });

  final String title;
  final int amount;
  final TransactionKind type;
  final DateTime occurredAt;
  final String? note;
  final bool selected;
  final int? suggestedCategoryId;
  final String? suggestedTag;

  ImportedTransactionDraft copyWith({
    bool? selected,
    int? suggestedCategoryId,
    String? suggestedTag,
  }) {
    return ImportedTransactionDraft(
      title: title,
      amount: amount,
      type: type,
      occurredAt: occurredAt,
      note: note,
      selected: selected ?? this.selected,
      suggestedCategoryId: suggestedCategoryId ?? this.suggestedCategoryId,
      suggestedTag: suggestedTag ?? this.suggestedTag,
    );
  }
}

class BankStatementParser {
  const BankStatementParser._();

  static final RegExp _dateRegex = RegExp(
    r'(\d{4}[-/]\d{1,2}[-/]\d{1,2}|\d{1,2}[-/]\d{1,2}(?:[-/]\d{2,4})?)',
  );
  static final RegExp _amountRegex = RegExp(
    r'(?:Rp\.?\s*)?([+-]?\d{1,3}(?:[.,]\d{3})+(?:[.,]\d{2})?|[+-]?\d{4,}(?:[.,]\d{2})?)',
    caseSensitive: false,
  );
  static final RegExp _pdfStreamRegex = RegExp(
    r'stream\r?\n([\s\S]*?)\r?\nendstream',
  );
  static final RegExp _pdfLiteralRegex = RegExp(r'\(([^()\\]*(?:\\.[^()\\]*)*)\)');

  static List<ImportedTransactionDraft> parseBytes({
    required Uint8List bytes,
    required String fileName,
    DateTime? fallbackDate,
  }) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.pdf')) {
      final text = extractTextFromPdfBytes(bytes);
      return parsePlainTextLines(text, fallbackDate: fallbackDate);
    }
    final content = utf8.decode(bytes, allowMalformed: true);
    return parseCsv(content, fallbackDate: fallbackDate);
  }

  /// Parses bank / e-wallet CSV exports with flexible `,` or `;` delimiters.
  static List<ImportedTransactionDraft> parseCsv(
    String rawCsv, {
    DateTime? fallbackDate,
  }) {
    final clean = rawCsv.replaceFirst('\uFEFF', '');
    final lines = const LineSplitter()
        .convert(clean)
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.isEmpty) return const [];

    final drafts = <ImportedTransactionDraft>[];
    final now = fallbackDate ?? DateTime.now();

    int? debitColIdx;
    int? creditColIdx;

    for (final line in lines) {
      final semiCount = ';'.allMatches(line).length;
      final commaCount = ','.allMatches(line).length;
      final delimiter = semiCount > 0 && semiCount >= commaCount ? ';' : ',';
      final cols = _splitCsvLine(line, delimiter);
      if (cols.length < 2) continue;

      final joinedLower = line.toLowerCase();
      if (_isHeaderLine(joinedLower)) {
        for (var i = 0; i < cols.length; i++) {
          final h = cols[i].trim().toLowerCase();
          if (h.contains('debit') || h == 'db' || h.contains('keluar')) {
            debitColIdx = i;
          } else if (h.contains('kredit') ||
              h.contains('credit') ||
              h == 'cr' ||
              h.contains('masuk')) {
            creditColIdx = i;
          }
        }
        continue;
      }

      DateTime? parsedDate;
      String? title;
      int? amount;
      TransactionKind type = TransactionKind.expense;
      bool explicitTypeFound = false;

      if (debitColIdx != null &&
          creditColIdx != null &&
          debitColIdx != creditColIdx) {
        final debitAmt = debitColIdx < cols.length
            ? _parseRupiahAmount(cols[debitColIdx].trim())
            : null;
        final creditAmt = creditColIdx < cols.length
            ? _parseRupiahAmount(cols[creditColIdx].trim())
            : null;
        if (creditAmt != null && creditAmt > 0 && (debitAmt == null || debitAmt <= 0)) {
          amount = creditAmt;
          type = TransactionKind.income;
          explicitTypeFound = true;
        } else if (debitAmt != null && debitAmt > 0) {
          amount = debitAmt;
          type = TransactionKind.expense;
          explicitTypeFound = true;
        }
      }

      for (final rawCol in cols) {
        final col = rawCol.trim();
        if (col.isEmpty) continue;
        final lower = col.toLowerCase();

        if (parsedDate == null) {
          final maybeDate = _parseDate(col, now);
          if (maybeDate != null) {
            parsedDate = maybeDate;
            continue;
          }
        }

        if (lower == 'db' ||
            lower == 'd' ||
            lower == 'debit' ||
            lower == 'pengeluaran' ||
            lower == 'keluar' ||
            lower == 'expense') {
          type = TransactionKind.expense;
          explicitTypeFound = true;
          continue;
        }
        if (lower == 'cr' ||
            lower == 'c' ||
            lower == 'kredit' ||
            lower == 'credit' ||
            lower == 'pemasukan' ||
            lower == 'masuk' ||
            lower == 'income') {
          type = TransactionKind.income;
          explicitTypeFound = true;
          continue;
        }

        final maybeAmt = _parseRupiahAmount(col);
        if (maybeAmt != null && maybeAmt > 0 && amount == null) {
          amount = maybeAmt;
          if (!explicitTypeFound) {
            if (col.startsWith('+')) {
              type = TransactionKind.income;
            } else if (col.startsWith('-')) {
              type = TransactionKind.expense;
            }
          }
          continue;
        }

        if (title == null && col.length >= 2 && RegExp(r'[a-zA-Z]').hasMatch(col)) {
          title = col;
        }
      }

      if (amount == null || amount <= 0) continue;
      if (!explicitTypeFound && RegExp(r'\b(cr|kredit|masuk|refund|cashback|gaji)\b').hasMatch(joinedLower)) {
        type = TransactionKind.income;
      }

      drafts.add(
        ImportedTransactionDraft(
          title: _sanitizeTitle(title ?? 'Mutasi Bank'),
          amount: amount,
          type: type,
          occurredAt: parsedDate ?? now,
          note: 'Diimpor dari CSV',
        ),
      );
    }

    return drafts;
  }

  /// Extracts readable text offline from standard text-based PDF streams
  /// (including FlateDecode compressed streams) without external packages.
  static String extractTextFromPdfBytes(Uint8List bytes) {
    final latin = latin1.decode(bytes, allowInvalid: true);
    final buffer = StringBuffer();

    for (final match in _pdfStreamRegex.allMatches(latin)) {
      final rawStream = match.group(1);
      if (rawStream == null || rawStream.isEmpty) continue;
      final streamBytes = latin1.encode(rawStream);

      String decodedText;
      try {
        final inflated = ZLibDecoder().convert(streamBytes);
        decodedText = latin1.decode(inflated, allowInvalid: true);
      } on FormatException {
        decodedText = rawStream;
      }

      for (final lit in _pdfLiteralRegex.allMatches(decodedText)) {
        final piece = _unescapePdfLiteral(lit.group(1) ?? '');
        if (piece.trim().isNotEmpty) {
          buffer.write(piece);
          buffer.write(' ');
        }
      }
      buffer.writeln();
    }

    final result = buffer.toString().trim();
    if (result.isNotEmpty) return result;

    // Fallback for plain/uncompressed PDFs
    return latin;
  }

  static List<ImportedTransactionDraft> parsePlainTextLines(
    String text, {
    DateTime? fallbackDate,
  }) {
    final now = fallbackDate ?? DateTime.now();
    final drafts = <ImportedTransactionDraft>[];
    final lines = const LineSplitter()
        .convert(text)
        .map((l) => l.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((l) => l.length >= 6);

    for (final line in lines) {
      final dateMatch = _dateRegex.firstMatch(line);
      if (dateMatch == null) continue;
      final parsedDate = _parseDate(dateMatch.group(1)!, now);
      if (parsedDate == null) continue;

      final afterDate = line.substring(dateMatch.end).trim();
      final amountMatches = _amountRegex.allMatches(afterDate).toList();
      if (amountMatches.isEmpty) continue;

      int? chosenAmount;
      RegExpMatch? chosenMatch;
      for (final m in amountMatches) {
        final val = _parseRupiahAmount(m.group(1) ?? '');
        if (val != null && val >= 500) {
          chosenAmount = val;
          chosenMatch = m;
          break;
        }
      }
      if (chosenAmount == null || chosenMatch == null) continue;

      final descRaw = afterDate.substring(0, chosenMatch.start).trim();
      final lower = line.toLowerCase();
      final isIncome = lower.contains(' cr') ||
          lower.contains('kredit') ||
          lower.contains('masuk') ||
          lower.contains('refund') ||
          lower.contains('cashback') ||
          chosenMatch.group(1)!.startsWith('+');

      drafts.add(
        ImportedTransactionDraft(
          title: _sanitizeTitle(descRaw.isEmpty ? 'Mutasi PDF' : descRaw),
          amount: chosenAmount,
          type: isIncome ? TransactionKind.income : TransactionKind.expense,
          occurredAt: parsedDate,
          note: 'Diimpor dari PDF',
        ),
      );
    }

    return drafts;
  }

  static bool _isHeaderLine(String lower) {
    return (lower.contains('tanggal') || lower.contains('date')) &&
        (lower.contains('nominal') ||
            lower.contains('amount') ||
            lower.contains('jumlah') ||
            lower.contains('keterangan') ||
            lower.contains('deskripsi'));
  }

  static List<String> _splitCsvLine(String line, String delimiter) {
    final result = <String>[];
    final current = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          current.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == delimiter && !inQuotes) {
        result.add(current.toString());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    result.add(current.toString());
    return result;
  }

  static DateTime? _parseDate(String raw, DateTime now) {
    final trimmed = raw.trim();
    final isoMatch = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$').firstMatch(trimmed);
    if (isoMatch != null) {
      final y = int.tryParse(isoMatch.group(1)!);
      final m = int.tryParse(isoMatch.group(2)!);
      final d = int.tryParse(isoMatch.group(3)!);
      if (_validDate(y, m, d)) return DateTime(y!, m!, d!);
    }
    final dmyMatch = RegExp(r'^(\d{1,2})[-/](\d{1,2})(?:[-/](\d{2,4}))?$').firstMatch(trimmed);
    if (dmyMatch != null) {
      final d = int.tryParse(dmyMatch.group(1)!);
      final m = int.tryParse(dmyMatch.group(2)!);
      var y = dmyMatch.group(3) != null ? int.tryParse(dmyMatch.group(3)!) : now.year;
      if (y != null && y < 100) y += 2000;
      if (_validDate(y, m, d)) return DateTime(y!, m!, d!);
    }
    return null;
  }

  static bool _validDate(int? y, int? m, int? d) {
    if (y == null || m == null || d == null) return false;
    if (y < 2000 || y > 2100 || m < 1 || m > 12 || d < 1 || d > 31) {
      return false;
    }
    final dt = DateTime(y, m, d);
    return dt.year == y && dt.month == m && dt.day == d;
  }

  static int? _parseRupiahAmount(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    // Reject timestamps (14:30:00), dates (12/04/2026), or alphanumeric codes.
    if (trimmed.contains(':') || trimmed.contains('/')) return null;

    var clean = trimmed
        .replaceAll(RegExp(r'(?:^|\s)(?:idr|rp)\.?\s*', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll('+', '')
        .replaceAll('-', '')
        .replaceAll('(', '')
        .replaceAll(')', '');
    if (clean.isEmpty) return null;
    // Must contain only digits and thousand/decimal separators after stripping currency.
    if (!RegExp(r'^[0-9.,]+$').hasMatch(clean)) return null;

    // Strip decimal cents like ,00 or .00 at the end
    clean = clean.replaceAll(RegExp(r'[.,]\d{2}$'), '');
    final digits = clean.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    final parsed = int.tryParse(digits);
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  static String _sanitizeTitle(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned.isEmpty) return 'Mutasi Bank';
    return cleaned.length > 80 ? cleaned.substring(0, 80).trim() : cleaned;
  }

  static String _unescapePdfLiteral(String input) {
    return input
        .replaceAll(r'\n', '\n')
        .replaceAll(r'\r', '\n')
        .replaceAll(r'\t', ' ')
        .replaceAll(r'\(', '(')
        .replaceAll(r'\)', ')')
        .replaceAll(r'\\', '\\');
  }
}
