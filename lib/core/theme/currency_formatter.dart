import 'package:intl/intl.dart';

enum AmountDisplayStyle {
  full('full', 'Lengkap', 'Rp25.000'),
  noSymbol('no_symbol', 'Ringkas', '25.000'),
  compact('compact', 'Singkat', '25rb');

  const AmountDisplayStyle(this.storageKey, this.label, this.example);

  final String storageKey;
  final String label;
  final String example;

  static AmountDisplayStyle fromKey(String? key) {
    for (final style in values) {
      if (style.storageKey == key) return style;
    }
    return AmountDisplayStyle.full;
  }
}

class CurrencyFormatter {
  const CurrencyFormatter._();

  static final NumberFormat _rupiahFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  static final NumberFormat _plainFormat = NumberFormat.decimalPattern('id_ID');

  static String format(int amount) {
    return _rupiahFormat.format(amount);
  }

  static String formatWithStyle(int amount, AmountDisplayStyle style) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    return switch (style) {
      AmountDisplayStyle.full => _rupiahFormat.format(amount),
      AmountDisplayStyle.noSymbol => '$sign${_plainFormat.format(abs)}',
      AmountDisplayStyle.compact => '$sign${_formatCompact(abs)}',
    };
  }

  static String formatSigned(
    int amount, {
    required bool isIncome,
    AmountDisplayStyle style = AmountDisplayStyle.full,
  }) {
    final prefix = isIncome ? '+' : '-';
    final abs = amount.abs();
    return switch (style) {
      AmountDisplayStyle.full => '$prefix${_rupiahFormat.format(abs)}',
      AmountDisplayStyle.noSymbol => '$prefix${_plainFormat.format(abs)}',
      AmountDisplayStyle.compact => '$prefix${_formatCompact(abs)}',
    };
  }

  static String _formatCompact(int absAmount) {
    if (absAmount >= 1000000000) {
      final m = absAmount ~/ 1000000000;
      final rem = (absAmount % 1000000000) ~/ 100000000;
      return rem == 0 ? '${m}M' : '$m,${rem}M';
    }
    if (absAmount >= 1000000) {
      final jt = absAmount ~/ 1000000;
      final rem = (absAmount % 1000000) ~/ 100000;
      return rem == 0 ? '${jt}jt' : '$jt,${rem}jt';
    }
    if (absAmount >= 1000) {
      final rb = absAmount ~/ 1000;
      final rem = (absAmount % 1000) ~/ 100;
      return rem == 0 ? '${rb}rb' : '$rb,${rem}rb';
    }
    return absAmount.toString();
  }
}
