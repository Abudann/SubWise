import 'dart:ffi';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sqlite3/open.dart';
import 'package:subwise/core/database/app_database.dart';
import 'package:subwise/core/errors/exceptions.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/features/currency/data/datasources/currency_local_datasource.dart';
import 'package:subwise/features/currency/data/datasources/currency_remote_datasource.dart';
import 'package:subwise/features/currency/data/repositories/currency_repository_impl.dart';

class _FakeLocalDataSource implements CurrencyLocalDataSource {
  final Map<String, ExchangeRateEntry> rates = <String, ExchangeRateEntry>{};

  @override
  Future<ExchangeRateEntry?> getRate(
    String baseCurrency,
    String targetCurrency,
  ) async {
    return rates['$baseCurrency-$targetCurrency'];
  }

  @override
  Future<List<ExchangeRateEntry>> getAllRates() async => rates.values.toList();

  @override
  Future<List<ExchangeRateEntry>> getRatesByTarget(
    String targetCurrency,
  ) async {
    return rates.values
        .where((e) => e.targetCurrency == targetCurrency)
        .toList();
  }

  @override
  Future<void> upsertRate({
    required String baseCurrency,
    required String targetCurrency,
    required double rate,
    required DateTime fetchedAt,
  }) async {
    rates['$baseCurrency-$targetCurrency'] = ExchangeRateEntry(
      id: rates.length + 1,
      baseCurrency: baseCurrency,
      targetCurrency: targetCurrency,
      rate: rate,
      fetchedAt: fetchedAt,
    );
  }

  @override
  Future<void> upsertBatch(List<ExchangeRatesCompanion> entries) async {}

  @override
  Future<void> clearAllRates() async {
    rates.clear();
  }
}

class _FakeRemoteDataSource implements CurrencyRemoteDataSource {
  double singleRate = 16000;
  bool shouldThrowNetworkException = false;

  @override
  Future<RemoteExchangeRateDto> fetchSingleRate({
    required String base,
    required String quote,
  }) async {
    if (shouldThrowNetworkException) {
      throw const NetworkException('Network error');
    }
    return RemoteExchangeRateDto(
      date: '2026-11-21',
      base: base,
      quote: quote,
      rate: singleRate,
    );
  }

  @override
  Future<List<RemoteExchangeRateDto>> fetchRates({
    required String base,
    required List<String> quotes,
  }) async {
    if (shouldThrowNetworkException) {
      throw const NetworkException('Network error');
    }
    return quotes.map((q) {
      return RemoteExchangeRateDto(
        date: '2026-11-21',
        base: base,
        quote: q,
        rate: singleRate,
      );
    }).toList();
  }
}

void main() {
  group('CurrencyRepositoryImpl', () {
    late _FakeLocalDataSource local;
    late _FakeRemoteDataSource remote;
    late CurrencyRepositoryImpl repository;

    setUp(() {
      local = _FakeLocalDataSource();
      remote = _FakeRemoteDataSource();
      repository = CurrencyRepositoryImpl(remote, local);
    });

    test('returns Right(1) immediately when base and target are identical',
        () async {
      final result = await repository.getRate(base: 'IDR', target: 'IDR');
      expect(result, const Right<Failure, double>(1));
    });

    test('returns Left(UnexpectedFailure) when currency codes are empty',
        () async {
      final result = await repository.getRate(base: '', target: 'IDR');
      expect(result.isLeft(), isTrue);
    });

    test('returns cached rate if cached within 24 hours', () async {
      final freshDate = DateTime.now().toUtc().subtract(
            const Duration(hours: 2),
          );
      local.rates['USD-IDR'] = ExchangeRateEntry(
        id: 1,
        baseCurrency: 'USD',
        targetCurrency: 'IDR',
        rate: 15500,
        fetchedAt: freshDate,
      );

      final result = await repository.getRate(base: 'USD', target: 'IDR');
      expect(result, const Right<Failure, double>(15500));
    });

    test('fetches from remote and caches locally when cache is missing',
        () async {
      remote.singleRate = 16250;
      final result = await repository.getRate(base: 'USD', target: 'IDR');

      expect(result, const Right<Failure, double>(16250));
      expect(local.rates['USD-IDR']?.rate, 16250);
    });

    test('falls back to stale cache when remote fetch encounters network error',
        () async {
      final staleDate = DateTime.now().toUtc().subtract(
            const Duration(hours: 30),
          );
      local.rates['USD-IDR'] = ExchangeRateEntry(
        id: 2,
        baseCurrency: 'USD',
        targetCurrency: 'IDR',
        rate: 15000,
        fetchedAt: staleDate,
      );

      remote.shouldThrowNetworkException = true;
      final result = await repository.getRate(base: 'USD', target: 'IDR');

      expect(result, const Right<Failure, double>(15000));
    });

    test('returns Left(CacheFailure) when remote fails and no cache exists',
        () async {
      remote.shouldThrowNetworkException = true;
      final result = await repository.getRate(base: 'USD', target: 'IDR');

      expect(result.isLeft(), isTrue);
    });
  });

  group('CurrencyLocalDataSourceImpl (real SQLite upsert)', () {
    setUpAll(() {
      open.overrideFor(
        OperatingSystem.linux,
        () => DynamicLibrary.open('libsqlite3.so.0'),
      );
    });

    late AppDatabase db;
    late CurrencyLocalDataSourceImpl localDataSource;
    late _FakeRemoteDataSource remote;
    late CurrencyRepositoryImpl repository;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      localDataSource = CurrencyLocalDataSourceImpl(db);
      remote = _FakeRemoteDataSource();
      repository = CurrencyRepositoryImpl(remote, localDataSource);
    });

    tearDown(() async {
      await db.close();
    });

    test('upsertRate updates existing currency pair without UNIQUE violation',
        () async {
      final t1 = DateTime.utc(2026, 11, 24, 6);
      final t2 = DateTime.utc(2026, 11, 24, 7);

      await localDataSource.upsertRate(
        baseCurrency: 'USD',
        targetCurrency: 'IDR',
        rate: 16100,
        fetchedAt: t1,
      );
      await localDataSource.upsertRate(
        baseCurrency: 'USD',
        targetCurrency: 'IDR',
        rate: 16350,
        fetchedAt: t2,
      );

      final all = await localDataSource.getAllRates();
      expect(all, hasLength(1));
      expect(all.first.rate, 16350);
      expect(all.first.fetchedAt.toUtc(), t2);
    });

    test('upsertBatch & repeated forceRefreshRates update cleanly without 2067',
        () async {
      final first = await repository.forceRefreshRates(
        targetCurrency: 'IDR',
        sourceCurrencies: const <String>{'USD', 'SGD', 'EUR'},
      );
      expect(first.isRight(), isTrue);

      remote.singleRate = 17500;
      final second = await repository.forceRefreshRates(
        targetCurrency: 'IDR',
        sourceCurrencies: const <String>{'USD', 'SGD', 'EUR'},
      );
      expect(second.isRight(), isTrue);

      final cached = await localDataSource.getRatesByTarget('IDR');
      expect(cached, hasLength(3));
      final eurEntry = cached.firstWhere((e) => e.baseCurrency == 'EUR');
      expect(eurEntry.rate, 17500);
    });
  });
}
