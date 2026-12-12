import 'package:flutter/services.dart';

/// Formats and parses subscription price input based on the active currency.
///
/// Zero-decimal currencies (`IDR`, `JPY`) automatically insert `.` thousands
/// separators while typing (for example `300000` -> `300.000`) and preserve
/// cursor placement, including backspacing over a separator dot.
/// Decimal currencies (`USD`, `EUR`, etc.) permit up to two decimal digits.
class CurrencyAmountInputFormatter extends TextInputFormatter {
  /// Creates a [CurrencyAmountInputFormatter] for [currencyCode].
  const CurrencyAmountInputFormatter({required this.currencyCode});

  /// ISO 4217 currency code (e.g. `IDR`, `USD`).
  final String currencyCode;

  static const int _maxIntegerDigits = 12;

  /// Returns `true` for currencies formatted without decimal fractions.
  static bool isZeroDecimal(String currencyCode) {
    final upper = currencyCode.trim().toUpperCase();
    return upper == 'IDR' || upper == 'JPY';
  }

  /// Formats a stored numeric [amount] for display inside an editable field.
  static String formatAmount(double amount, String currencyCode) {
    if (isZeroDecimal(currencyCode)) {
      return formatGroupedInteger(amount.round().toString());
    }
    if (amount == amount.roundToDouble()) {
      return amount.toInt().toString();
    }
    return amount.toStringAsFixed(2);
  }

  /// Parses user-entered text [raw] into a numeric amount for [currencyCode].
  static double? parseAmount(String raw, String currencyCode) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (isZeroDecimal(currencyCode)) {
      final digitsOnly = trimmed.replaceAll(RegExp('[^0-9]'), '');
      if (digitsOnly.isEmpty) return null;
      return double.tryParse(digitsOnly);
    }
    final normalized = trimmed.replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  /// Inserts `.` thousands separators into a plain positive digit string.
  static String formatGroupedInteger(String rawDigits) {
    final digits = rawDigits.replaceAll(RegExp('[^0-9]'), '');
    if (digits.isEmpty) return '';
    final stripped = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final buffer = StringBuffer();
    final length = stripped.length;
    for (var i = 0; i < length; i++) {
      buffer.write(stripped[i]);
      final remaining = length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (isZeroDecimal(currencyCode)) {
      return _formatZeroDecimal(oldValue, newValue);
    }
    return _formatDecimal(oldValue, newValue);
  }

  TextEditingValue _formatZeroDecimal(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var workingText = newValue.text;
    var selectionEnd = newValue.selection.end.clamp(0, workingText.length);

    // Handle backspacing directly over a `.` separator by removing the digit
    // immediately preceding that dot so backspace never feels stuck.
    if (newValue.text.length == oldValue.text.length - 1 &&
        newValue.selection.isCollapsed &&
        selectionEnd >= 0 &&
        selectionEnd < oldValue.text.length &&
        oldValue.text[selectionEnd] == '.' &&
        selectionEnd > 0) {
      workingText = workingText.substring(0, selectionEnd - 1) +
          workingText.substring(selectionEnd);
      selectionEnd -= 1;
    }

    final rawDigits = workingText.replaceAll(RegExp('[^0-9]'), '');
    if (rawDigits.isEmpty) {
      return const TextEditingValue(
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final digitsBeforeCursor = _countDigitsBefore(workingText, selectionEnd);

    var stripped = rawDigits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final removedLeadingZeros = rawDigits.length - stripped.length;
    if (stripped.length > _maxIntegerDigits) {
      stripped = stripped.substring(0, _maxIntegerDigits);
    }

    final formatted = formatGroupedInteger(stripped);
    final targetDigitIndex = (digitsBeforeCursor - removedLeadingZeros)
        .clamp(0, stripped.length);
    final newCursorOffset = _cursorOffsetForDigitIndex(
      formatted,
      targetDigitIndex,
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: newCursorOffset),
    );
  }

  TextEditingValue _formatDecimal(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) {
      return const TextEditingValue(
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final buffer = StringBuffer();
    var hasSeparator = false;
    var integerDigits = 0;
    var decimalDigits = 0;

    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      if (ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57) {
        if (!hasSeparator) {
          if (integerDigits < _maxIntegerDigits) {
            buffer.write(ch);
            integerDigits++;
          }
        } else if (decimalDigits < 2) {
          buffer.write(ch);
          decimalDigits++;
        }
      } else if ((ch == '.' || ch == ',') && !hasSeparator) {
        if (integerDigits == 0) {
          buffer.write('0');
          integerDigits = 1;
        }
        buffer.write(ch);
        hasSeparator = true;
      }
    }

    final sanitized = buffer.toString();
    final offset = newValue.selection.end.clamp(0, sanitized.length);
    return TextEditingValue(
      text: sanitized,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  int _countDigitsBefore(String text, int cursorOffset) {
    var count = 0;
    final limit = cursorOffset.clamp(0, text.length);
    for (var i = 0; i < limit; i++) {
      final code = text.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        count++;
      }
    }
    return count;
  }

  int _cursorOffsetForDigitIndex(String formatted, int digitIndex) {
    if (digitIndex <= 0) return 0;
    var seenDigits = 0;
    for (var i = 0; i < formatted.length; i++) {
      final code = formatted.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        seenDigits++;
        if (seenDigits == digitIndex) {
          return i + 1;
        }
      }
    }
    return formatted.length;
  }
}
