import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:subwise/core/database/tables.dart';

part 'app_database.g.dart';

/// Main local Drift (SQLite) database for SubWise.
///
/// Re-run `dart run build_runner build --delete-conflicting-outputs`
/// whenever table definitions change.
@DriftDatabase(
  tables: [Categories, Subscriptions, ExchangeRates, NotificationLogs],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Testing constructor allowing an in-memory [QueryExecutor].
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          // Enforce referential integrity (SET NULL / CASCADE) in SQLite.
          await customStatement('PRAGMA foreign_keys = ON');
        },
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaultCategories();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(categories, categories.customIconPath);
            await _refreshDefaultCategoryColors();
          }
        },
      );

  /// Refreshes default category accent hexes on schema migration from v1 -> v2.
  Future<void> _refreshDefaultCategoryColors() async {
    const updatedColors = <String, String>{
      'Streaming': '#9B4253',
      'Produktivitas': '#395578',
      'Rumah Tangga': '#2A6856',
      'Kesehatan': '#B04324',
      'Gaming': '#5F4B78',
      'Pendidikan': '#96651A',
      'Cloud & Hosting': '#2B6270',
      'Lainnya': '#57544A',
    };

    for (final entry in updatedColors.entries) {
      await (update(categories)
            ..where(
              (t) => t.name.equals(entry.key) & t.isDefault.equals(true),
            ))
          .write(CategoriesCompanion(colorHex: Value(entry.value)));
    }
  }

  /// Seeds the 8 curated botanical categories on first database creation.
  Future<void> _seedDefaultCategories() async {
    final defaults = [
      CategoriesCompanion.insert(
        name: 'Streaming',
        iconName: const Value('play_circle'),
        colorHex: const Value('#9B4253'),
      ),
      CategoriesCompanion.insert(
        name: 'Produktivitas',
        iconName: const Value('work'),
        colorHex: const Value('#395578'),
      ),
      CategoriesCompanion.insert(
        name: 'Rumah Tangga',
        iconName: const Value('home'),
        colorHex: const Value('#2A6856'),
      ),
      CategoriesCompanion.insert(
        name: 'Kesehatan',
        iconName: const Value('favorite'),
        colorHex: const Value('#B04324'),
      ),
      CategoriesCompanion.insert(
        name: 'Gaming',
        iconName: const Value('sports_esports'),
        colorHex: const Value('#5F4B78'),
      ),
      CategoriesCompanion.insert(
        name: 'Pendidikan',
        iconName: const Value('school'),
        colorHex: const Value('#96651A'),
      ),
      CategoriesCompanion.insert(
        name: 'Cloud & Hosting',
        iconName: const Value('cloud'),
        colorHex: const Value('#2B6270'),
      ),
      CategoriesCompanion.insert(
        name: 'Lainnya',
        iconName: const Value('more_horiz'),
        colorHex: const Value('#57544A'),
      ),
    ];

    await batch((batch) {
      batch.insertAll(categories, defaults);
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'subwise.db'));
    return NativeDatabase.createInBackground(file);
  });
}
