import 'package:equatable/equatable.dart';

/// Entity domain — kurs mata uang yang di-cache.
class ExchangeRate extends Equatable {
  const ExchangeRate({
    required this.baseCurrency,
    required this.targetCurrency,
    required this.rate,
    required this.fetchedAt,
  });

  final String baseCurrency;
  final String targetCurrency;
  final double rate;
  final DateTime fetchedAt;

  /// Apakah kurs masih fresh (< 24 jam).
  bool get isFresh {
    final hoursSinceFetch =
        DateTime.now().difference(fetchedAt).inHours;
    return hoursSinceFetch < 24;
  }

  /// Konversi amount dari base ke target currency.
  double convert(double amount) => amount * rate;

  @override
  List<Object?> get props => [baseCurrency, targetCurrency, rate, fetchedAt];
}
