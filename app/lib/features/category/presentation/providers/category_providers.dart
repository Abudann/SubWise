import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:subwise/core/database/database_provider.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/features/category/data/repositories/category_repository_impl.dart';
import 'package:subwise/features/category/data/services/category_icon_storage_service.dart';
import 'package:subwise/features/category/domain/entities/category.dart';
import 'package:subwise/features/category/domain/repositories/category_repository.dart';

/// Provider for [CategoryRepository].
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return CategoryRepositoryImpl(db);
});

/// Provider for [CategoryIconStorageService].
final categoryIconStorageServiceProvider = Provider<CategoryIconStorageService>(
  (ref) => const CategoryIconStorageService(),
);

/// Reactive stream of all available categories.
final categoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.watchAll();
});

/// Controller handling create, update, and delete mutations for categories
/// along with cleaning up orphaned uploaded icon files.
class CategoryActionController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<Either<Failure, int>> addCategory(Category category) async {
    state = const AsyncLoading();
    final repo = ref.read(categoryRepositoryProvider);
    final result = await repo.add(category);
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
    return result;
  }

  Future<Either<Failure, void>> updateCategory(
    Category category, {
    String? previousCustomIconPath,
  }) async {
    state = const AsyncLoading();
    final repo = ref.read(categoryRepositoryProvider);
    final result = await repo.update(category);
    if (result.isRight() &&
        previousCustomIconPath != null &&
        previousCustomIconPath != category.customIconPath) {
      await ref
          .read(categoryIconStorageServiceProvider)
          .deleteIconFile(previousCustomIconPath);
    }
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
    return result;
  }

  Future<Either<Failure, void>> deleteCategory(Category category) async {
    if (category.id == null) {
      return const Left(ValidationFailure('ID kategori tidak valid.'));
    }
    state = const AsyncLoading();
    final repo = ref.read(categoryRepositoryProvider);
    final result = await repo.delete(category.id!);
    if (result.isRight() && category.customIconPath != null) {
      await ref
          .read(categoryIconStorageServiceProvider)
          .deleteIconFile(category.customIconPath);
    }
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
    return result;
  }
}

/// Provider for [CategoryActionController].
final categoryActionControllerProvider =
    AutoDisposeAsyncNotifierProvider<CategoryActionController, void>(
  CategoryActionController.new,
);
