import 'package:flutter_test/flutter_test.dart';

import 'package:subwise/core/extensions/number_extensions.dart';

void main() {
  group('NumberExtensions.toCurrency', () {
    test('should format IDR with dot thousand separators and no decimals', () {
      // Arrange
      const amount = 186000;

      // Act
      final formatted = amount.toCurrency();

      // Assert
      expect(formatted, 'Rp 186.000');
    });

    test('should format USD with two decimal places', () {
      // Arrange
      const amount = 15;

      // Act
      final formatted = amount.toCurrency(currencyCode: 'USD');

      // Assert
      expect(formatted, r'$15.00');
    });

    test('should format JPY with no decimal places', () {
      // Arrange
      const amount = 1500;

      // Act
      final formatted = amount.toCurrency(currencyCode: 'JPY');

      // Assert
      expect(formatted, '¥1,500');
    });
  });
}
