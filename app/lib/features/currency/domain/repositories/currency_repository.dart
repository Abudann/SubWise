import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import 'package:subwise/core/errors/failures.dart';

@immutable
class ExchangeRatesResult {
  const ExchangeRatesResult({
    required this.ratesToTarget,
    required this.lastUpdatedAt,
    required this.isStale,
  });

  final Map<String, double> ratesToTarget;
  final DateTime? lastUpdatedAt;
  final bool isStale;

  ExchangeRatesResult copyWith({
    Map<String, double>? ratesToTarget,
    DateTime? lastUpdatedAt,
    bool? isStale,
  }) {
    return ExchangeRatesResult(
      ratesToTarget: ratesToTarget ?? this.ratesToTarget,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      isStale: isStale ?? this.isStale,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExchangeRatesResult &&
        mapEquals(other.ratesToTarget, ratesToTarget) &&
        other.lastUpdatedAt == lastUpdatedAt &&
        other.isStale == isStale;
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAllUnordered(
          ratesToTarget.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        lastUpdatedAt,
        isStale,
      );

  @override
  String toString() {
    return 'ExchangeRatesResult('
        'ratesCount: ${ratesToTarget.length}, '
        'lastUpdatedAt: $lastUpdatedAt, '
        'isStale: $isStale)';
  }
}

abstract class CurrencyRepository {
  Future<Either<Failure, double>> getRate({
    required String base,
    required String target,
  });

  Future<Either<Failure, ExchangeRatesResult>> getRatesToTarget({
    required String targetCurrency,
    required Set<String> sourceCurrencies,
  });

  Future<Either<Failure, ExchangeRatesResult>> forceRefreshRates({
    required String targetCurrency,
    required Set<String> sourceCurrencies,
  });
}
