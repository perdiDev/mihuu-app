import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Formats numeric text inputs as Indonesian thousand-separated digits
/// (e.g. `3000` -> `3.000`, `1250000` -> `1.250.000`) while keeping the cursor
/// naturally aligned to the user's typing position.
class RupiahInputFormatter extends TextInputFormatter {
  const RupiahInputFormatter();

  static final NumberFormat _format = NumberFormat.decimalPattern('id_ID');

  static String formatDigits(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    final value = int.tryParse(digits);
    if (value == null) return digits;
    return _format.format(value);
  }

  static int? parse(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue();
    }

    final value = int.tryParse(digits);
    if (value == null) return oldValue;

    final formatted = _format.format(value);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
