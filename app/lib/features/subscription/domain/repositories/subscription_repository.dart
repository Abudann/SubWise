import 'package:fpdart/fpdart.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';

/// Contract for subscription data access, reactive stream, and persistence.
abstract class SubscriptionRepository {
  /// Reactive stream of all subscriptions joined with category details,
  /// ordered by `nextBillingDate` ascending.
  Stream<List<Subscription>> watchAll();

  /// Retrieves all active subscriptions (`isActive == true`).
  Future<Either<Failure, List<Subscription>>> getAllActive();

  /// Finds a single subscription by its unique database [id].
  Future<Either<Failure, Subscription>> getById(int id);

  /// Inserts a new subscription, returning the generated id.
  Future<Either<Failure, int>> add(Subscription subscription);

  /// Updates an existing subscription by [Subscription.id].
  Future<Either<Failure, void>> update(Subscription subscription);

  /// Toggles the active status of a subscription (pause / unpause).
  Future<Either<Failure, void>> toggleActive(int id, {required bool isActive});

  /// Permanently deletes a subscription by [id].
  Future<Either<Failure, void>> delete(int id);

  /// Deletes all user subscriptions (used in factory reset / privacy settings).
  Future<Either<Failure, void>> deleteAll();
}
