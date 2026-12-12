import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:subwise/core/database/database_provider.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/features/currency/data/datasources/currency_local_datasource.dart';
import 'package:subwise/features/currency/data/datasources/currency_remote_datasource.dart';
import 'package:subwise/features/currency/data/repositories/currency_repository_impl.dart';
import 'package:subwise/features/currency/domain/repositories/currency_repository.dart';
import 'package:subwise/features/currency/domain/services/currency_converter.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';

export 'package:subwise/features/currency/domain/services/currency_converter.dart';

final dioProvider = Provider<Dio>((ref) {
  return CurrencyRemoteDataSourceImpl.createDefaultDio();
});

final currencyRemoteDataSourceProvider =
    Provider<CurrencyRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return CurrencyRemoteDataSourceImpl(dio: dio);
});

final currencyLocalDataSourceProvider =
    Provider<CurrencyLocalDataSource>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return CurrencyLocalDataSourceImpl(db);
});

final currencyRepositoryProvider = Provider<CurrencyRepository>((ref) {
  final remote = ref.watch(currencyRemoteDataSourceProvider);
  final local = ref.watch(currencyLocalDataSourceProvider);
  return CurrencyRepositoryImpl(remote, local);
});

final exchangeRatesRefreshTriggerProvider = StateProvider<int>((ref) => 0);

Set<String> _collectRequiredCurrencies(Ref ref) {
  final subscriptions =
      ref.watch(subscriptionsStreamProvider).valueOrNull ?? const [];
  final activeCurrencies = subscriptions
      .where((sub) => sub.isActive)
      .map((sub) => sub.currencyCode.trim().toUpperCase())
      .where((code) => code.isNotEmpty);

  return <String>{
    ...supportedCurrencies,
    ...activeCurrencies,
  };
}

final exchangeRatesResultProvider =
    FutureProvider<ExchangeRatesResult>((ref) async {
  final primaryCurrency =
      ref.watch(primaryCurrencyProvider).trim().toUpperCase();
  final sourceCurrencies = _collectRequiredCurrencies(ref);
  ref.watch(exchangeRatesRefreshTriggerProvider);

  final repository = ref.watch(currencyRepositoryProvider);
  final result = await repository.getRatesToTarget(
    targetCurrency: primaryCurrency,
    sourceCurrencies: sourceCurrencies,
  );

  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});

final exchangeRatesMapProvider = Provider<Map<String, double>>((ref) {
  final primaryCurrency =
      ref.watch(primaryCurrencyProvider).trim().toUpperCase();
  final ratesResult = ref.watch(exchangeRatesResultProvider).valueOrNull;
  final fallback = buildFallbackRatesToTarget(primaryCurrency);

  if (ratesResult != null && ratesResult.ratesToTarget.isNotEmpty) {
    return Map<String, double>.unmodifiable(<String, double>{
      ...fallback,
      ...ratesResult.ratesToTarget,
      primaryCurrency: 1.0,
    });
  }

  return fallback;
});

class CurrencyRefreshController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<Either<Failure, ExchangeRatesResult>> forceRefresh() async {
    if (state) {
      final current = ref.read(exchangeRatesResultProvider).valueOrNull;
      if (current != null) {
        return Right(current);
      }
      return const Left(
        UnexpectedFailure('Pembaruan kurs sedang berlangsung.'),
      );
    }

    state = true;
    try {
      final primaryCurrency =
          ref.read(primaryCurrencyProvider).trim().toUpperCase();
      final subscriptions =
          ref.read(subscriptionsStreamProvider).valueOrNull ?? const [];
      final sourceCurrencies = <String>{
        ...supportedCurrencies,
        ...subscriptions
            .where((sub) => sub.isActive)
            .map((sub) => sub.currencyCode.trim().toUpperCase())
            .where((code) => code.isNotEmpty),
      };

      final repository = ref.read(currencyRepositoryProvider);
      final result = await repository.forceRefreshRates(
        targetCurrency: primaryCurrency,
        sourceCurrencies: sourceCurrencies,
      );

      if (result.isRight()) {
        ref.read(exchangeRatesRefreshTriggerProvider.notifier).state++;
      }

      return result;
    } finally {
      state = false;
    }
  }
}

final currencyRefreshControllerProvider =
    NotifierProvider<CurrencyRefreshController, bool>(
  CurrencyRefreshController.new,
);
