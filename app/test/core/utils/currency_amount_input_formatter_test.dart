import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subwise/core/utils/currency_amount_input_formatter.dart';

void main() {
  group('CurrencyAmountInputFormatter (IDR/JPY zero-decimal)', () {
    const formatter = CurrencyAmountInputFormatter(currencyCode: 'IDR');

    test('formats typed digits with dot thousands separators', () {
      final result = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '30.000',
          selection: TextSelection.collapsed(offset: 6),
        ),
        const TextEditingValue(
          text: '30.0000',
          selection: TextSelection.collapsed(offset: 7),
        ),
      );
      expect(result.text, equals('300.000'));
      expect(result.selection.baseOffset, equals(7));
    });

    test('handles backspacing directly over a separator dot', () {
      // Cursor was right after the dot in "300.|000" and user pressed backspace
      final result = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '300.000',
          selection: TextSelection.collapsed(offset: 4),
        ),
        const TextEditingValue(
          text: '300000',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );
      expect(result.text, equals('30.000'));
      expect(result.selection.baseOffset, equals(2));
    });

    test('strips leading zeros and parses formatted value back cleanly', () {
      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '00081000',
          selection: TextSelection.collapsed(offset: 8),
        ),
      );
      expect(result.text, equals('81.000'));
      expect(
        CurrencyAmountInputFormatter.parseAmount(result.text, 'IDR'),
        equals(81000),
      );
    });

    test('formatAmount groups stored IDR values', () {
      expect(
        CurrencyAmountInputFormatter.formatAmount(186000, 'IDR'),
        equals('186.000'),
      );
      expect(
        CurrencyAmountInputFormatter.formatAmount(1250000, 'JPY'),
        equals('1.250.000'),
      );
    });
  });

  group('CurrencyAmountInputFormatter (decimal currencies)', () {
    const formatter = CurrencyAmountInputFormatter(currencyCode: 'USD');

    test('allows up to two decimal places and ignores extra separators', () {
      final result = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '15.9',
          selection: TextSelection.collapsed(offset: 4),
        ),
        const TextEditingValue(
          text: '15.999',
          selection: TextSelection.collapsed(offset: 6),
        ),
      );
      expect(result.text, equals('15.99'));
      expect(
        CurrencyAmountInputFormatter.parseAmount(result.text, 'USD'),
        equals(15.99),
      );
    });

    test('normalizes comma decimals when parsing', () {
      expect(
        CurrencyAmountInputFormatter.parseAmount('9,99', 'EUR'),
        equals(9.99),
      );
    });
  });
}
