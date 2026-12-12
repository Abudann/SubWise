import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:subwise/core/database/app_database.dart';

/// Global provider for the singleton local SQLite database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
