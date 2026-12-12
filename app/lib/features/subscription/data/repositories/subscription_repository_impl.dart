import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:subwise/core/database/app_database.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/domain/repositories/subscription_repository.dart';

/// Implementation of [SubscriptionRepository] using Drift SQLite.
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  const SubscriptionRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Subscription>> watchAll() {
    final query = _db.select(_db.subscriptions).join([
      leftOuterJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.subscriptions.categoryId),
      ),
    ])..orderBy([OrderingTerm.asc(_db.subscriptions.nextBillingDate)]);

    return query.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Future<Either<Failure, List<Subscription>>> getAllActive() async {
    try {
      final query = _db.select(_db.subscriptions).join([
        leftOuterJoin(
          _db.categories,
          _db.categories.id.equalsExp(_db.subscriptions.categoryId),
        ),
      ])
        ..where(_db.subscriptions.isActive.equals(true))
        ..orderBy([OrderingTerm.asc(_db.subscriptions.nextBillingDate)]);

      final rows = await query.get();
      return Right(rows.map(_mapRow).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Subscription>> getById(int id) async {
    try {
      final query = _db.select(_db.subscriptions).join([
        leftOuterJoin(
          _db.categories,
          _db.categories.id.equalsExp(_db.subscriptions.categoryId),
        ),
      ])..where(_db.subscriptions.id.equals(id));

      final row = await query.getSingleOrNull();
      if (row == null) {
        return const Left(DatabaseFailure('Langganan tidak ditemukan.'));
      }
      return Right(_mapRow(row));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> add(Subscription subscription) async {
    try {
      final companion = SubscriptionsCompanion(
        name: Value(subscription.name),
        brandKey: Value(subscription.brandKey),
        amount: Value(subscription.amount),
        currencyCode: Value(subscription.currencyCode),
        billingCycle: Value(subscription.billingCycle.value),
        billingAnchor: Value(subscription.billingAnchor),
        startDate: Value(subscription.startDate),
        nextBillingDate: Value(subscription.nextBillingDate),
        categoryId: Value(subscription.categoryId),
        notifyEnabled: Value(subscription.notifyEnabled),
        notifyDaysBefore: Value(subscription.notifyDaysBefore),
        isActive: Value(subscription.isActive),
        notes: Value(subscription.notes),
        createdAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      );
      final id = await _db.into(_db.subscriptions).insert(companion);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> update(Subscription subscription) async {
    try {
      if (subscription.id == null) {
        return const Left(
          ValidationFailure('ID langganan tidak boleh kosong untuk update.'),
        );
      }
      final companion = SubscriptionsCompanion(
        name: Value(subscription.name),
        brandKey: Value(subscription.brandKey),
        amount: Value(subscription.amount),
        currencyCode: Value(subscription.currencyCode),
        billingCycle: Value(subscription.billingCycle.value),
        billingAnchor: Value(subscription.billingAnchor),
        startDate: Value(subscription.startDate),
        nextBillingDate: Value(subscription.nextBillingDate),
        categoryId: Value(subscription.categoryId),
        notifyEnabled: Value(subscription.notifyEnabled),
        notifyDaysBefore: Value(subscription.notifyDaysBefore),
        isActive: Value(subscription.isActive),
        notes: Value(subscription.notes),
        updatedAt: Value(DateTime.now()),
      );
      await (_db.update(_db.subscriptions)
            ..where((t) => t.id.equals(subscription.id!)))
          .write(companion);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> toggleActive(
    int id, {
    required bool isActive,
  }) async {
    try {
      final updateStatement = _db.update(_db.subscriptions)
        ..where((t) => t.id.equals(id));
      await updateStatement.write(
        SubscriptionsCompanion(
          isActive: Value(isActive),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> delete(int id) async {
    try {
      await (_db.delete(_db.subscriptions)..where((t) => t.id.equals(id))).go();
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAll() async {
    try {
      await _db.delete(_db.subscriptions).go();
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  Subscription _mapRow(TypedResult row) {
    final sub = row.readTable(_db.subscriptions);
    final cat = row.readTableOrNull(_db.categories);

    return Subscription(
      id: sub.id,
      name: sub.name,
      brandKey: sub.brandKey,
      amount: sub.amount,
      currencyCode: sub.currencyCode,
      billingCycle: BillingCycle.fromString(sub.billingCycle),
      billingAnchor: sub.billingAnchor,
      startDate: sub.startDate,
      nextBillingDate: sub.nextBillingDate,
      categoryId: sub.categoryId,
      categoryName: cat?.name,
      categoryIcon: cat?.iconName,
      categoryColor: cat?.colorHex,
      categoryCustomIconPath: cat?.customIconPath,
      notifyEnabled: sub.notifyEnabled,
      notifyDaysBefore: sub.notifyDaysBefore,
      isActive: sub.isActive,
      notes: sub.notes,
      createdAt: sub.createdAt,
      updatedAt: sub.updatedAt,
    );
  }
}
