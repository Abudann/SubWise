/// Supported currency codes displayed across forms and settings.
const List<String> supportedCurrencies = <String>[
  'IDR',
  'USD',
  'EUR',
  'SGD',
  'GBP',
  'JPY',
  'AUD',
  'MYR',
];

/// Conservative baseline EUR-pivoted reference rates used only when neither
/// live network rates nor SQLite cached rates exist (e.g. first-run offline).
const Map<String, double> fallbackEurReferenceRates = <String, double>{
  'EUR': 1.0,
  'IDR': 17000.0,
  'USD': 1.08,
  'SGD': 1.45,
  'GBP': 0.85,
  'JPY': 165.0,
  'AUD': 1.65,
  'MYR': 4.75,
};

/// Computes fallback conversion multipliers mapping source currencies to 1 unit
/// of [targetCurrency] via [fallbackEurReferenceRates].
Map<String, double> buildFallbackRatesToTarget(String targetCurrency) {
  final normalizedTarget = targetCurrency.trim().toUpperCase();
  if (normalizedTarget.isEmpty) {
    return const <String, double>{};
  }

  final rates = <String, double>{normalizedTarget: 1.0};
  final eurToTarget = fallbackEurReferenceRates[normalizedTarget];
  if (eurToTarget != null && eurToTarget.isFinite && eurToTarget > 0) {
    fallbackEurReferenceRates.forEach((src, eurToSrc) {
      if (src == normalizedTarget) return;
      final crossRate = eurToTarget / eurToSrc;
      if (crossRate.isFinite && crossRate > 0) {
        rates[src] = crossRate;
      }
    });
  }

  return Map<String, double>.unmodifiable(rates);
}

/// Converts [amount] from [fromCurrency] to [toCurrency] using precomputed
/// multipliers in [ratesToTarget] (mapping source currency code -> units of
/// [toCurrency] per 1 unit of source currency).
///
/// Returns `null` when [ratesToTarget] has no valid multiplier for
/// [fromCurrency].
double? convertCurrency({
  required double amount,
  required String fromCurrency,
  required String toCurrency,
  required Map<String, double> ratesToTarget,
}) {
  final normalizedFrom = fromCurrency.trim().toUpperCase();
  final normalizedTo = toCurrency.trim().toUpperCase();

  if (normalizedFrom.isEmpty || normalizedTo.isEmpty) {
    return null;
  }

  if (normalizedFrom == normalizedTo) {
    return amount;
  }

  final rate = ratesToTarget[normalizedFrom];
  if (rate == null || !rate.isFinite || rate <= 0) {
    return null;
  }

  return amount * rate;
}
