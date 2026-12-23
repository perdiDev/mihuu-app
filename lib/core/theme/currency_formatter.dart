import 'package:intl/intl.dart';

class CurrencyFormatter {
  const CurrencyFormatter._();

  static final NumberFormat _rupiahFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  static String format(int amount) {
    return _rupiahFormat.format(amount);
  }

  static String formatSigned(int amount, {required bool isIncome}) {
    final prefix = isIncome ? '+' : '-';
    return '$prefix${_rupiahFormat.format(amount.abs())}';
  }
}
