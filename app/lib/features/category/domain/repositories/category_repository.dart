import 'package:fpdart/fpdart.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/features/category/domain/entities/category.dart';

/// Repository interface for categories.
abstract class CategoryRepository {
  /// Fetches all available categories ordered by id.
  Future<Either<Failure, List<Category>>> getAll();

  /// Reactive stream of categories.
  Stream<List<Category>> watchAll();

  /// Persists a new custom category and returns its generated ID.
  Future<Either<Failure, int>> add(Category category);

  /// Updates an existing category.
  Future<Either<Failure, void>> update(Category category);

  /// Deletes a user-created category by [id].
  Future<Either<Failure, void>> delete(int id);
}
