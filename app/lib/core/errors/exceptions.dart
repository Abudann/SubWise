/// Base exception thrown by data sources.
abstract class AppException implements Exception {
  const AppException([this.message = 'Terjadi kesalahan sistem.']);

  final String message;

  @override
  String toString() => message;
}

/// Thrown when remote server responds with non-2xx status code.
class ServerException extends AppException {
  const ServerException(
    super.message, {
    this.statusCode,
  });

  final int? statusCode;
}




/// Thrown when network connection fails, timeouts, or is unavailable.
class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Tidak ada koneksi internet. Periksa jaringan Anda.',
  ]);
}

/// Thrown when reading or writing local database/cache fails.
class CacheException extends AppException {
  const CacheException([
    super.message = 'Gagal membaca atau menyimpan data lokal.',
  ]);
}
