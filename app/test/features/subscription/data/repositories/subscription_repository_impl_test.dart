import 'dart:ffi';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/open.dart';
import 'package:subwise/core/database/app_database.dart';
import 'package:subwise/features/subscription/data/repositories/subscription_repository_impl.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';

void main() {
  setUpAll(() {
    open.overrideFor(
      OperatingSystem.linux,
      () => DynamicLibrary.open('libsqlite3.so.0'),
    );
  });

  late AppDatabase db;
  late SubscriptionRepositoryImpl repository;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = SubscriptionRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  final testSub = Subscription(
    name: 'Netflix',
    brandKey: 'netflix',
    amount: 186000,
    billingCycle: BillingCycle.monthly,
    billingAnchor: 28,
    startDate: DateTime(2026, 1, 28),
    nextBillingDate: DateTime(2026, 11, 28),
    categoryId: 1, // Streaming
  );

  test('add and getById returns newly created subscription', () async {
    final addResult = await repository.add(testSub);
    expect(addResult.isRight(), isTrue);

    final id = addResult.getOrElse((_) => -1);
    expect(id, greaterThan(0));

    final getResult = await repository.getById(id);
    expect(getResult.isRight(), isTrue);

    final sub = getResult.getOrElse((_) => throw Exception());
    expect(sub.name, 'Netflix');
    expect(sub.categoryName, 'Streaming');
    expect(sub.amount, 186000);
    expect(sub.isActive, isTrue);
  });

  test('getAllActive filters out inactive subscriptions', () async {
    final id1 = (await repository.add(testSub)).getOrElse((_) => -1);
    final id2 = (await repository.add(
      testSub.copyWith(name: 'Spotify', isActive: false),
    ))
        .getOrElse((_) => -1);

    final activeResult = await repository.getAllActive();
    final activeList = activeResult.getOrElse((_) => <Subscription>[]);

    expect(activeList.length, 1);
    expect(activeList.first.id, id1);
    expect(activeList.any((s) => s.id == id2), isFalse);
  });

  test('toggleActive updates isActive state properly', () async {
    final id = (await repository.add(testSub)).getOrElse((_) => -1);

    await repository.toggleActive(id, isActive: false);
    var sub =
        (await repository.getById(id)).getOrElse((_) => throw Exception());
    expect(sub.isActive, isFalse);

    await repository.toggleActive(id, isActive: true);
    sub = (await repository.getById(id)).getOrElse((_) => throw Exception());
    expect(sub.isActive, isTrue);
  });

  test('update modifies subscription fields', () async {
    final id = (await repository.add(testSub)).getOrElse((_) => -1);

    final updated = testSub.copyWith(
      id: id,
      name: 'Netflix Premium 4K',
      amount: 216000,
    );

    final result = await repository.update(updated);
    expect(result.isRight(), isTrue);

    final fetched =
        (await repository.getById(id)).getOrElse((_) => throw Exception());
    expect(fetched.name, 'Netflix Premium 4K');
    expect(fetched.amount, 216000);
  });

  test('delete removes item from database', () async {
    final id = (await repository.add(testSub)).getOrElse((_) => -1);

    final deleteResult = await repository.delete(id);
    expect(deleteResult.isRight(), isTrue);

    final getResult = await repository.getById(id);
    expect(getResult.isLeft(), isTrue);
  });

  test('watchAll emits live updates on changes', () async {
    final expectation = expectLater(
      repository.watchAll(),
      emitsInOrder([
        isEmpty,
        hasLength(1),
      ]),
    );

    // Yield to let Drift emit the initial empty query result before inserting
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await repository.add(testSub);
    await expectation;
  });
}
