/// Pure integer arithmetic evaluator for Indonesian Rupiah expressions.
///
/// Supports `+`, `-`, `*` (`×`), and `/` (`÷`) with standard operator
/// precedence (`×`/`÷` before `+`/`-`). Uses integer-only arithmetic to
/// comply with Mihuu's strict integer IDR rule.
class AmountExpressionEvaluator {
  const AmountExpressionEvaluator._();

  static const Set<String> operators = {'+', '-', '×', '÷'};

  /// Normalizes ASCII operators to display symbols.
  static String normalize(String input) {
    return input
        .replaceAll('*', '×')
        .replaceAll('/', '÷')
        .replaceAll('.', '')
        .replaceAll(' ', '');
  }

  /// Returns true if the expression contains at least one binary operator.
  static bool hasOperator(String expression) {
    final normalized = normalize(expression);
    for (var i = 0; i < normalized.length; i++) {
      if (operators.contains(normalized[i])) return true;
    }
    return false;
  }

  /// Evaluates [expression] using integer arithmetic.
  ///
  /// Returns `null` if the expression is empty, malformed, overflows,
  /// or attempts division by zero.
  static int? evaluate(String expression) {
    final normalized = normalize(expression);
    if (normalized.isEmpty) return null;

    final values = <int>[];
    final ops = <String>[];

    var index = 0;
    while (index < normalized.length) {
      final char = normalized[index];
      if (_isDigit(char)) {
        var end = index;
        while (end < normalized.length && _isDigit(normalized[end])) {
          end++;
        }
        final number = int.tryParse(normalized.substring(index, end));
        if (number == null) return null;
        values.add(number);
        index = end;
      } else if (operators.contains(char)) {
        // Disallow leading operator or consecutive operators.
        if (values.isEmpty || ops.length >= values.length) return null;
        ops.add(char);
        index++;
      } else {
        return null;
      }
    }

    // Trailing operator or mismatched operands/operators.
    if (values.isEmpty || ops.length != values.length - 1) return null;

    // Pass 1: evaluate × and ÷ left-to-right with BigInt overflow guard.
    const maxSafeResult = 999999999999999; // ~1 quadrillion IDR
    final reducedValues = <BigInt>[BigInt.from(values.first)];
    final reducedOps = <String>[];

    for (var i = 0; i < ops.length; i++) {
      final op = ops[i];
      final right = BigInt.from(values[i + 1]);
      if (op == '×') {
        final left = reducedValues.removeLast();
        final prod = left * right;
        if (prod.abs() > BigInt.from(maxSafeResult)) return null;
        reducedValues.add(prod);
      } else if (op == '÷') {
        if (right == BigInt.zero) return null;
        final left = reducedValues.removeLast();
        final div = left.toInt();
        reducedValues.add(BigInt.from(_intDivideRounded(div, right.toInt())));
      } else {
        reducedOps.add(op);
        reducedValues.add(right);
      }
    }

    // Pass 2: evaluate + and - left-to-right.
    var result = reducedValues.first;
    for (var i = 0; i < reducedOps.length; i++) {
      final op = reducedOps[i];
      final right = reducedValues[i + 1];
      if (op == '+') {
        result += right;
      } else {
        result -= right;
      }
      if (result.abs() > BigInt.from(maxSafeResult)) return null;
    }

    return result.toInt();
  }

  /// Evaluates the expression if valid; if it ends with a trailing operator,
  /// strips the trailing operator to show a live preview result.
  static int? evaluatePreview(String expression) {
    final normalized = normalize(expression);
    if (normalized.isEmpty) return null;
    if (operators.contains(normalized[normalized.length - 1])) {
      final trimmed = normalized.substring(0, normalized.length - 1);
      return evaluate(trimmed);
    }
    return evaluate(normalized);
  }

  /// Formats an expression string with Indonesian thousands separators
  /// on each numeric operand, preserving operators and spacing.
  static String formatExpression(String expression) {
    final normalized = normalize(expression);
    if (normalized.isEmpty) return '';

    final buffer = StringBuffer();
    var index = 0;
    while (index < normalized.length) {
      final char = normalized[index];
      if (_isDigit(char)) {
        var end = index;
        while (end < normalized.length && _isDigit(normalized[end])) {
          end++;
        }
        final rawDigits = normalized.substring(index, end);
        buffer.write(_formatWithDots(rawDigits));
        index = end;
      } else if (operators.contains(char)) {
        buffer.write(' $char ');
        index++;
      } else {
        index++;
      }
    }
    return buffer.toString();
  }

  static bool _isDigit(String char) {
    final code = char.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  static int _intDivideRounded(int left, int right) {
    final quotient = left ~/ right;
    final remainder = left.remainder(right);
    if (remainder.abs() * 2 >= right.abs()) {
      return quotient + (left.isNegative == right.isNegative ? 1 : -1);
    }
    return quotient;
  }

  static String _formatWithDots(String digits) {
    if (digits.isEmpty) return '';
    // Strip leading zeros except when the entire operand is "0".
    final stripped = digits.replaceFirst(RegExp(r'^0+'), '');
    final normalized = stripped.isEmpty ? '0' : stripped;
    final buffer = StringBuffer();
    final len = normalized.length;
    for (var i = 0; i < len; i++) {
      buffer.write(normalized[i]);
      final remaining = len - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }
    return buffer.toString();
  }
}
