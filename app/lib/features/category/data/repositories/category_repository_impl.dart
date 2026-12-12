import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:subwise/core/database/app_database.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/features/category/domain/entities/category.dart';
import 'package:subwise/features/category/domain/repositories/category_repository.dart';

/// Implementation of [CategoryRepository] backed by Drift SQLite [AppDatabase].
class CategoryRepositoryImpl implements CategoryRepository {
  const CategoryRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Either<Failure, List<Category>>> getAll() async {
    try {
      final rows = await (_db.select(_db.categories)
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();
      return Right(rows.map(_toEntity).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Stream<List<Category>> watchAll() {
    return (_db.select(_db.categories)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .watch()
        .map((rows) => rows.map(_toEntity).toList());
  }

  @override
  Future<Either<Failure, int>> add(Category category) async {
    final trimmedName = category.name.trim();
    if (trimmedName.isEmpty) {
      return const Left(
        ValidationFailure('Nama kategori tidak boleh kosong.'),
      );
    }

    try {
      final existing = await _db.select(_db.categories).get();
      final duplicate = existing.any(
        (row) => row.name.trim().toLowerCase() == trimmedName.toLowerCase(),
      );
      if (duplicate) {
        return const Left(
          ValidationFailure('Nama kategori sudah digunakan.'),
        );
      }

      final companion = CategoriesCompanion.insert(
        name: trimmedName,
        iconName: Value(
          category.iconName.trim().isEmpty
              ? 'more_horiz'
              : category.iconName.trim(),
        ),
        colorHex: Value(
          category.colorHex.trim().isEmpty
              ? '#525C6E'
              : category.colorHex.trim(),
        ),
        customIconPath: Value(category.customIconPath),
        isDefault: Value(category.isDefault),
      );

      final id = await _db.into(_db.categories).insert(companion);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> update(Category category) async {
    if (category.id == null) {
      return const Left(
        ValidationFailure('ID kategori tidak boleh kosong untuk update.'),
      );
    }
    final trimmedName = category.name.trim();
    if (trimmedName.isEmpty) {
      return const Left(
        ValidationFailure('Nama kategori tidak boleh kosong.'),
      );
    }

    try {
      final existing = await _db.select(_db.categories).get();
      final duplicate = existing.any(
        (row) =>
            row.id != category.id &&
            row.name.trim().toLowerCase() == trimmedName.toLowerCase(),
      );
      if (duplicate) {
        return const Left(
          ValidationFailure('Nama kategori sudah digunakan.'),
        );
      }

      final companion = CategoriesCompanion(
        name: Value(trimmedName),
        iconName: Value(
          category.iconName.trim().isEmpty
              ? 'more_horiz'
              : category.iconName.trim(),
        ),
        colorHex: Value(
          category.colorHex.trim().isEmpty
              ? '#525C6E'
              : category.colorHex.trim(),
        ),
        customIconPath: Value(category.customIconPath),
      );

      await (_db.update(_db.categories)
            ..where((t) => t.id.equals(category.id!)))
          .write(companion);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> delete(int id) async {
    try {
      final row = await (_db.select(_db.categories)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (row == null) {
        return const Left(DatabaseFailure('Kategori tidak ditemukan.'));
      }
      if (row.isDefault) {
        return const Left(
          ValidationFailure('Kategori bawaan tidak dapat dihapus.'),
        );
      }

      await (_db.delete(_db.categories)..where((t) => t.id.equals(id))).go();
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  Category _toEntity(CategoryEntry row) {
    return Category(
      id: row.id,
      name: row.name,
      iconName: row.iconName,
      colorHex: row.colorHex,
      customIconPath: row.customIconPath,
      isDefault: row.isDefault,
    );
  }
}
