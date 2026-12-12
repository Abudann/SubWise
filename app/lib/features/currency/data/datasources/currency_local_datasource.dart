import 'package:drift/drift.dart';
import 'package:subwise/core/database/app_database.dart';
import 'package:subwise/core/errors/exceptions.dart';

abstract class CurrencyLocalDataSource {
  Future<ExchangeRateEntry?> getRate(
    String baseCurrency,
    String targetCurrency,
  );

  Future<List<ExchangeRateEntry>> getAllRates();

  Future<List<ExchangeRateEntry>> getRatesByTarget(String targetCurrency);

  Future<void> upsertRate({
    required String baseCurrency,
    required String targetCurrency,
    required double rate,
    required DateTime fetchedAt,
  });

  Future<void> upsertBatch(List<ExchangeRatesCompanion> entries);

  Future<void> clearAllRates();
}

class CurrencyLocalDataSourceImpl implements CurrencyLocalDataSource {
  const CurrencyLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  @override
  Future<ExchangeRateEntry?> getRate(
    String baseCurrency,
    String targetCurrency,
  ) async {
    final normalizedBase = baseCurrency.trim().toUpperCase();
    final normalizedTarget = targetCurrency.trim().toUpperCase();

    try {
      final query = _db.select(_db.exchangeRates)
        ..where(
          (tbl) =>
              tbl.baseCurrency.equals(normalizedBase) &
              tbl.targetCurrency.equals(normalizedTarget),
        );
      return await query.getSingleOrNull();
    } catch (e) {
      throw CacheException('Gagal membaca kurs lokal: $e');
    }
  }

  @override
  Future<List<ExchangeRateEntry>> getAllRates() async {
    try {
      return await _db.select(_db.exchangeRates).get();
    } catch (e) {
      throw CacheException('Gagal membaca seluruh cache kurs: $e');
    }
  }

  @override
  Future<List<ExchangeRateEntry>> getRatesByTarget(
    String targetCurrency,
  ) async {
    final normalizedTarget = targetCurrency.trim().toUpperCase();

    try {
      final query = _db.select(_db.exchangeRates)
        ..where((tbl) => tbl.targetCurrency.equals(normalizedTarget));
      return await query.get();
    } catch (e) {
      throw CacheException(
        'Gagal membaca cache kurs untuk mata uang $normalizedTarget: $e',
      );
    }
  }

  @override
  Future<void> upsertRate({
    required String baseCurrency,
    required String targetCurrency,
    required double rate,
    required DateTime fetchedAt,
  }) async {
    final normalizedBase = baseCurrency.trim().toUpperCase();
    final normalizedTarget = targetCurrency.trim().toUpperCase();

    try {
      final companion = ExchangeRatesCompanion.insert(
        baseCurrency: normalizedBase,
        targetCurrency: normalizedTarget,
        rate: rate,
        fetchedAt: fetchedAt.toUtc(),
      );
      await _db.into(_db.exchangeRates).insert(
            companion,
            onConflict: DoUpdate(
              (old) => ExchangeRatesCompanion(
                rate: Value(rate),
                fetchedAt: Value(fetchedAt.toUtc()),
              ),
              target: <Column<Object>>[
                _db.exchangeRates.baseCurrency,
                _db.exchangeRates.targetCurrency,
              ],
            ),
          );
    } catch (_) {
      throw const CacheException('Gagal menyimpan kurs ke penyimpanan lokal.');
    }
  }

  @override
  Future<void> upsertBatch(List<ExchangeRatesCompanion> entries) async {
    if (entries.isEmpty) {
      return;
    }

    try {
      await _db.batch((batch) {
        for (final entry in entries) {
          batch.insert(
            _db.exchangeRates,
            entry,
            onConflict: DoUpdate(
              (old) => ExchangeRatesCompanion(
                rate: entry.rate,
                fetchedAt: entry.fetchedAt,
              ),
              target: <Column<Object>>[
                _db.exchangeRates.baseCurrency,
                _db.exchangeRates.targetCurrency,
              ],
            ),
          );
        }
      });
    } catch (_) {
      throw const CacheException(
        'Gagal menyimpan pembaruan kurs ke cache lokal.',
      );
    }
  }

  @override
  Future<void> clearAllRates() async {
    try {
      await _db.delete(_db.exchangeRates).go();
    } catch (e) {
      throw CacheException('Gagal menghapus cache kurs lokal: $e');
    }
  }
}
