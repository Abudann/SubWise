import 'package:equatable/equatable.dart';

/// Failure classes for explicit error handling with `Either<Failure, T>`.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Local SQLite read/write failure.
class DatabaseFailure extends Failure {
  const DatabaseFailure([
    super.message = 'Gagal mengakses database lokal.',
  ]);
}

/// Network timeout or connectivity failure when fetching exchange rates.
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Tidak ada koneksi internet.',
  ]);
}

/// User form or domain validation failure.
class ValidationFailure extends Failure {
  const ValidationFailure([
    super.message = 'Data yang dimasukkan tidak valid.',
  ]);
}

/// Missing or stale cached exchange rate while offline.
class CacheFailure extends Failure {
  const CacheFailure([
    super.message = 'Data kurs tidak tersedia. Periksa koneksi internet.',
  ]);
}

/// Unexpected or unhandled runtime failure.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([
    super.message = 'Terjadi kesalahan yang tidak terduga.',
  ]);
}
