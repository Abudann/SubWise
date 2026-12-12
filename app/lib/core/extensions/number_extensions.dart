import 'package:intl/intl.dart';

/// Formatting helpers for currency values on [num].
extension NumberExtensions on num {
  static const Map<String, String> _currencySymbols = {
    'IDR': 'Rp ',
    'USD': r'$',
    'EUR': '€',
    'SGD': r'S$',
    'MYR': 'RM ',
    'JPY': '¥',
    'GBP': '£',
    'AUD': r'A$',
  };

  /// Formats number as localized currency, e.g. `Rp 186.000` or `$15.00`.
  String toCurrency({String currencyCode = 'IDR'}) {
    final symbol = _currencySymbols[currencyCode] ?? '$currencyCode ';
    final decimalDigits =
        (currencyCode == 'IDR' || currencyCode == 'JPY') ? 0 : 2;
    final locale = currencyCode == 'IDR' ? 'id_ID' : 'en_US';

    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: symbol,
      decimalDigits: decimalDigits,
    );

    return formatter.format(this);
  }

  /// Alias for [toCurrency].
  String toCurrencyString({String currencyCode = 'IDR'}) =>
      toCurrency(currencyCode: currencyCode);

  /// Formats large amounts compactly, e.g. `Rp 1,2 jt` or `$1.5K`.
  String toCompactCurrency({String currencyCode = 'IDR'}) {
    final symbol = _currencySymbols[currencyCode] ?? '$currencyCode ';
    final locale = currencyCode == 'IDR' ? 'id_ID' : 'en_US';
    final compact = NumberFormat.compact(locale: locale).format(this);

    return '$symbol$compact';
  }
}
