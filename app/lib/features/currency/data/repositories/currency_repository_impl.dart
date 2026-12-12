import 'package:fpdart/fpdart.dart';
import 'package:subwise/core/database/app_database.dart';
import 'package:subwise/core/errors/exceptions.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/features/currency/data/datasources/currency_local_datasource.dart';
import 'package:subwise/features/currency/data/datasources/currency_remote_datasource.dart';
import 'package:subwise/features/currency/domain/repositories/currency_repository.dart';

class CurrencyRepositoryImpl implements CurrencyRepository {
  const CurrencyRepositoryImpl(this._remote, this._local);

  static const Duration cacheTtl = Duration(hours: 24);
  static const String _pivotCurrency = 'EUR';

  final CurrencyRemoteDataSource _remote;
  final CurrencyLocalDataSource _local;

  bool _isFresh(DateTime fetchedAt) {
    final nowUtc = DateTime.now().toUtc();
    final elapsed = nowUtc.difference(fetchedAt.toUtc());
    return !elapsed.isNegative && elapsed < cacheTtl;
  }

  @override
  Future<Either<Failure, double>> getRate({
    required String base,
    required String target,
  }) async {
    final normalizedBase = base.trim().toUpperCase();
    final normalizedTarget = target.trim().toUpperCase();

    if (normalizedBase.isEmpty || normalizedTarget.isEmpty) {
      return const Left(
        UnexpectedFailure('Kode mata uang tidak valid.'),
      );
    }

    if (normalizedBase == normalizedTarget) {
      return const Right(1);
    }

    ExchangeRateEntry? cached;
    try {
      cached = await _local.getRate(normalizedBase, normalizedTarget);
      if (cached != null && _isFresh(cached.fetchedAt)) {
        return Right(cached.rate);
      }
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }

    try {
      final dto = await _remote.fetchSingleRate(
        base: normalizedBase,
        quote: normalizedTarget,
      );
      await _local.upsertRate(
        baseCurrency: normalizedBase,
        targetCurrency: normalizedTarget,
        rate: dto.rate,
        fetchedAt: DateTime.now().toUtc(),
      );
      return Right(dto.rate);
    } on NetworkException {
      if (cached != null) {
        return Right(cached.rate);
      }
      return Left(
        CacheFailure(
          'Kurs $normalizedBase ke $normalizedTarget '
          'belum tersedia secara offline.',
        ),
      );
    } on ServerException {
      if (cached != null) {
        return Right(cached.rate);
      }
      return Left(
        CacheFailure(
          'Kurs $normalizedBase ke $normalizedTarget '
          'belum tersedia secara offline.',
        ),
      );
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (_) {
      if (cached != null) {
        return Right(cached.rate);
      }
      return const Left(
        UnexpectedFailure('Terjadi kesalahan tak terduga saat memuat kurs.'),
      );
    }
  }

  @override
  Future<Either<Failure, ExchangeRatesResult>> getRatesToTarget({
    required String targetCurrency,
    required Set<String> sourceCurrencies,
  }) {
    return _resolveRatesToTarget(
      targetCurrency: targetCurrency,
      sourceCurrencies: sourceCurrencies,
      forceRefresh: false,
    );
  }

  @override
  Future<Either<Failure, ExchangeRatesResult>> forceRefreshRates({
    required String targetCurrency,
    required Set<String> sourceCurrencies,
  }) {
    return _resolveRatesToTarget(
      targetCurrency: targetCurrency,
      sourceCurrencies: sourceCurrencies,
      forceRefresh: true,
    );
  }

  Future<Either<Failure, ExchangeRatesResult>> _resolveRatesToTarget({
    required String targetCurrency,
    required Set<String> sourceCurrencies,
    required bool forceRefresh,
  }) async {
    final normalizedTarget = targetCurrency.trim().toUpperCase();
    if (normalizedTarget.isEmpty) {
      return const Left(
        UnexpectedFailure('Mata uang utama tidak boleh kosong.'),
      );
    }

    final neededSources = sourceCurrencies
        .map((c) => c.trim().toUpperCase())
        .where((c) => c.isNotEmpty && c != normalizedTarget)
        .toSet();

    if (neededSources.isEmpty) {
      return Right(
        ExchangeRatesResult(
          ratesToTarget: Map<String, double>.unmodifiable(
            <String, double>{normalizedTarget: 1.0},
          ),
          lastUpdatedAt: DateTime.now().toUtc(),
          isStale: false,
        ),
      );
    }

    if (!forceRefresh) {
      try {
        final cachedEntries = await _local.getRatesByTarget(normalizedTarget);
        final cachedByBase = <String, ExchangeRateEntry>{
          for (final entry in cachedEntries)
            entry.baseCurrency.toUpperCase(): entry,
        };

        final allFresh = neededSources.every((src) {
          final entry = cachedByBase[src];
          return entry != null &&
              entry.rate > 0 &&
              entry.rate.isFinite &&
              _isFresh(entry.fetchedAt);
        });

        if (allFresh) {
          final rates = <String, double>{normalizedTarget: 1.0};
          DateTime? oldestUpdatedAt;

          for (final src in neededSources) {
            final entry = cachedByBase[src]!;
            rates[src] = entry.rate;
            final entryTime = entry.fetchedAt.toUtc();
            if (oldestUpdatedAt == null ||
                entryTime.isBefore(oldestUpdatedAt)) {
              oldestUpdatedAt = entryTime;
            }
          }

          return Right(
            ExchangeRatesResult(
              ratesToTarget: Map<String, double>.unmodifiable(rates),
              lastUpdatedAt: oldestUpdatedAt,
              isStale: false,
            ),
          );
        }
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      }
    }

    try {
      final quotesToFetch = <String>{...neededSources, normalizedTarget}
        ..remove(_pivotCurrency);

      final dtos = await _remote.fetchRates(
        base: _pivotCurrency,
        quotes: quotesToFetch.toList(growable: false),
      );

      final eurRates = <String, double>{
        _pivotCurrency: 1.0,
        for (final dto in dtos) dto.quote.toUpperCase(): dto.rate,
      };

      final eurToTarget = eurRates[normalizedTarget];
      if (eurToTarget == null || !eurToTarget.isFinite || eurToTarget <= 0) {
        throw ServerException(
          'Kurs mata uang target $normalizedTarget tidak ditemukan.',
        );
      }

      final nowUtc = DateTime.now().toUtc();
      final computedRates = <String, double>{normalizedTarget: 1.0};
      final companions = <ExchangeRatesCompanion>[];

      for (final src in neededSources) {
        final eurToSrc = eurRates[src];
        if (eurToSrc == null || !eurToSrc.isFinite || eurToSrc <= 0) {
          continue;
        }
        final crossRate = eurToTarget / eurToSrc;
        if (!crossRate.isFinite || crossRate <= 0) {
          continue;
        }
        computedRates[src] = crossRate;
        companions.add(
          ExchangeRatesCompanion.insert(
            baseCurrency: src,
            targetCurrency: normalizedTarget,
            rate: crossRate,
            fetchedAt: nowUtc,
          ),
        );
      }

      if (companions.isEmpty) {
        throw const ServerException(
          'Tidak ada pasangan kurs yang valid dari respons server.',
        );
      }

      await _local.upsertBatch(companions);

      return Right(
        ExchangeRatesResult(
          ratesToTarget: Map<String, double>.unmodifiable(computedRates),
          lastUpdatedAt: nowUtc,
          isStale: false,
        ),
      );
    } on NetworkException {
      return _fallbackToOfflineCache(
        normalizedTarget: normalizedTarget,
        neededSources: neededSources,
      );
    } on ServerException {
      return _fallbackToOfflineCache(
        normalizedTarget: normalizedTarget,
        neededSources: neededSources,
      );
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (_) {
      return _fallbackToOfflineCache(
        normalizedTarget: normalizedTarget,
        neededSources: neededSources,
      );
    }
  }

  Future<Either<Failure, ExchangeRatesResult>> _fallbackToOfflineCache({
    required String normalizedTarget,
    required Set<String> neededSources,
  }) async {
    try {
      final cachedEntries = await _local.getRatesByTarget(normalizedTarget);
      final cachedRates = <String, double>{normalizedTarget: 1.0};
      DateTime? latestUpdatedAt;
      var matchedCount = 0;

      for (final entry in cachedEntries) {
        final baseCode = entry.baseCurrency.toUpperCase();
        if (!neededSources.contains(baseCode)) {
          continue;
        }
        if (!entry.rate.isFinite || entry.rate <= 0) {
          continue;
        }
        cachedRates[baseCode] = entry.rate;
        matchedCount++;
        final entryTime = entry.fetchedAt.toUtc();
        if (latestUpdatedAt == null || entryTime.isAfter(latestUpdatedAt)) {
          latestUpdatedAt = entryTime;
        }
      }

      if (matchedCount > 0) {
        return Right(
          ExchangeRatesResult(
            ratesToTarget: Map<String, double>.unmodifiable(cachedRates),
            lastUpdatedAt: latestUpdatedAt,
            isStale: true,
          ),
        );
      }

      return const Left(
        CacheFailure(
          'Tidak dapat memuat kurs. Periksa koneksi internet Anda.',
        ),
      );
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
