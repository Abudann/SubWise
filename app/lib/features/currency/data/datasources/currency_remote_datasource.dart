import 'dart:io';

import 'package:dio/dio.dart';

import 'package:subwise/core/errors/exceptions.dart';

class RemoteExchangeRateDto {
  const RemoteExchangeRateDto({
    required this.date,
    required this.base,
    required this.quote,
    required this.rate,
  });

  factory RemoteExchangeRateDto.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'];
    final rawBase = json['base'];
    final rawQuote = json['quote'];
    final rawRate = json['rate'];

    if (rawDate is! String ||
        rawBase is! String ||
        rawQuote is! String ||
        rawRate is! num) {
      throw const FormatException(
        'Struktur data kurs dari server tidak sesuai spesifikasi.',
      );
    }

    final parsedRate = rawRate.toDouble();
    if (!parsedRate.isFinite || parsedRate <= 0) {
      throw const FormatException(
        'Nilai kurs yang diterima dari server tidak valid.',
      );
    }

    return RemoteExchangeRateDto(
      date: rawDate.trim(),
      base: rawBase.trim().toUpperCase(),
      quote: rawQuote.trim().toUpperCase(),
      rate: parsedRate,
    );
  }

  final String date;
  final String base;
  final String quote;
  final double rate;
}

abstract class CurrencyRemoteDataSource {
  Future<RemoteExchangeRateDto> fetchSingleRate({
    required String base,
    required String quote,
  });

  Future<List<RemoteExchangeRateDto>> fetchRates({
    required String base,
    required List<String> quotes,
  });
}

class CurrencyRemoteDataSourceImpl implements CurrencyRemoteDataSource {
  CurrencyRemoteDataSourceImpl({Dio? dio}) : _dio = dio ?? createDefaultDio();

  static const String baseUrl = 'https://api.frankfurter.dev/v2';

  static Dio createDefaultDio() {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        sendTimeout: const Duration(seconds: 8),
        headers: const <String, dynamic>{
          'Accept': 'application/json',
        },
      ),
    );
  }

  final Dio _dio;

  @override
  Future<RemoteExchangeRateDto> fetchSingleRate({
    required String base,
    required String quote,
  }) async {
    final normalizedBase = base.trim().toUpperCase();
    final normalizedQuote = quote.trim().toUpperCase();

    if (normalizedBase.isEmpty || normalizedQuote.isEmpty) {
      throw const ServerException('Kode mata uang tidak boleh kosong.');
    }

    if (normalizedBase == normalizedQuote) {
      final today = DateTime.now().toUtc().toIso8601String().split('T').first;
      return RemoteExchangeRateDto(
        date: today,
        base: normalizedBase,
        quote: normalizedQuote,
        rate: 1,
      );
    }

    try {
      final response = await _dio.get<dynamic>(
        '/rate/$normalizedBase/$normalizedQuote',
      );
      final data = response.data;

      if (data is Map<String, dynamic>) {
        return RemoteExchangeRateDto.fromJson(data);
      }

      if (data is Map) {
        return RemoteExchangeRateDto.fromJson(
          Map<String, dynamic>.from(data),
        );
      }

      if (data is List && data.isNotEmpty) {
        final first = data.first;
        if (first is Map<String, dynamic>) {
          return RemoteExchangeRateDto.fromJson(first);
        }
        if (first is Map) {
          return RemoteExchangeRateDto.fromJson(
            Map<String, dynamic>.from(first),
          );
        }
      }

      throw ServerException(
        'Format respons kurs tunggal tidak valid.',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on FormatException catch (e) {
      throw ServerException(e.message);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw const ServerException(
        'Gagal memproses data kurs tunggal dari server.',
      );
    }
  }

  @override
  Future<List<RemoteExchangeRateDto>> fetchRates({
    required String base,
    required List<String> quotes,
  }) async {
    final normalizedBase = base.trim().toUpperCase();
    if (normalizedBase.isEmpty) {
      throw const ServerException('Mata uang dasar tidak boleh kosong.');
    }

    final filteredQuotes = quotes
        .map((code) => code.trim().toUpperCase())
        .where((code) => code.isNotEmpty && code != normalizedBase)
        .toSet()
        .toList(growable: false);

    if (filteredQuotes.isEmpty) {
      return const <RemoteExchangeRateDto>[];
    }

    try {
      final response = await _dio.get<dynamic>(
        '/rates',
        queryParameters: <String, dynamic>{
          'base': normalizedBase,
          'quotes': filteredQuotes.join(','),
        },
      );

      final data = response.data;
      if (data is! List<dynamic>) {
        throw ServerException(
          'Respons daftar kurs tidak berupa array JSON yang valid.',
          statusCode: response.statusCode,
        );
      }

      final parsedRates = <RemoteExchangeRateDto>[];
      for (final item in data) {
        if (item is Map<String, dynamic>) {
          parsedRates.add(RemoteExchangeRateDto.fromJson(item));
        } else if (item is Map) {
          parsedRates.add(
            RemoteExchangeRateDto.fromJson(Map<String, dynamic>.from(item)),
          );
        } else {
          throw ServerException(
            'Ditemukan entri kurs yang rusak dalam respons server.',
            statusCode: response.statusCode,
          );
        }
      }

      return parsedRates;
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on FormatException catch (e) {
      throw ServerException(e.message);
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (_) {
      throw const ServerException(
        'Gagal memproses daftar kurs dari server.',
      );
    }
  }

  Exception _mapDioException(DioException e) {
    final isTimeout = e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout;

    if (isTimeout ||
        e.type == DioExceptionType.connectionError ||
        e.error is SocketException) {
      return const NetworkException(
        'Koneksi ke layanan kurs terputus atau melewati batas waktu.',
      );
    }

    if (e.type == DioExceptionType.badResponse) {
      final statusCode = e.response?.statusCode;
      final statusInfo = statusCode != null ? '$statusCode' : 'tidak diketahui';
      return ServerException(
        'Layanan kurs mengembalikan kesalahan ($statusInfo).',
        statusCode: statusCode,
      );
    }

    return ServerException(
      e.message ?? 'Terjadi gangguan jaringan saat mengambil data kurs.',
      statusCode: e.response?.statusCode,
    );
  }
}
