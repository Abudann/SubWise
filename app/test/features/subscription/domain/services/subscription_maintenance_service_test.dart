import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/features/notification/data/services/notification_service.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:subwise/features/subscription/domain/services/subscription_maintenance_service.dart';

class _InMemorySubscriptionRepository implements SubscriptionRepository {
  _InMemorySubscriptionRepository(List<Subscription> initial)
      : items = <int, Subscription>{
          for (final sub in initial)
            if (sub.id != null) sub.id!: sub,
        };

  final Map<int, Subscription> items;
  final List<Subscription> updatedCalls = <Subscription>[];

  @override
  Stream<List<Subscription>> watchAll() => Stream.value(items.values.toList());

  @override
  Future<Either<Failure, List<Subscription>>> getAllActive() async {
    return Right<Failure, List<Subscription>>(
      items.values.where((s) => s.isActive).toList(),
    );
  }

  @override
  Future<Either<Failure, Subscription>> getById(int id) async {
    final found = items[id];
    if (found == null) {
      return const Left<Failure, Subscription>(
        DatabaseFailure('Not found'),
      );
    }
    return Right<Failure, Subscription>(found);
  }

  @override
  Future<Either<Failure, int>> add(Subscription subscription) async =>
      const Right<Failure, int>(1);

  @override
  Future<Either<Failure, void>> update(Subscription subscription) async {
    if (subscription.id != null) {
      items[subscription.id!] = subscription;
      updatedCalls.add(subscription);
    }
    return const Right<Failure, void>(null);
  }

  @override
  Future<Either<Failure, void>> toggleActive(
    int id, {
    required bool isActive,
  }) async =>
      const Right<Failure, void>(null);

  @override
  Future<Either<Failure, void>> delete(int id) async =>
      const Right<Failure, void>(null);

  @override
  Future<Either<Failure, void>> deleteAll() async =>
      const Right<Failure, void>(null);
}

class _SpyNotificationService implements NotificationService {
  final List<Subscription> scheduledSubscriptions = <Subscription>[];

  @override
  Future<void> initialize({
    required void Function(String route) onRouteSelected,
  }) async {}

  @override
  Future<String?> getInitialNotificationRoute() async => null;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleSubscriptionReminder(Subscription subscription) async {
    scheduledSubscriptions.add(subscription);
  }

  @override
  Future<void> cancelReminder(int subscriptionId) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> rescheduleAll(List<Subscription> subscriptions) async {}
}

void main() {
  group('SubscriptionMaintenanceService', () {
    test(
      'advances overdue active subscriptions across weekly, clamped monthly, '
      'and yearly cycles and leaves future/paused untouched',
      () async {
        final referenceDate = DateTime(2026, 3, 5);

        final weeklyOverdue = Subscription(
          id: 1,
          name: 'Weekly Box',
          amount: 25000,
          billingCycle: BillingCycle.weekly,
          billingAnchor: 1,
          startDate: DateTime(2026, 2, 23),
          nextBillingDate: DateTime(2026, 3, 2),
        );

        final monthlyAnchor31Overdue = Subscription(
          id: 2,
          name: 'Anchor 31 Plan',
          amount: 100000,
          billingCycle: BillingCycle.monthly,
          billingAnchor: 31,
          startDate: DateTime(2026, 1, 31),
          nextBillingDate: DateTime(2026, 2, 28),
          notifyEnabled: false,
        );

        final yearlyOverdue = Subscription(
          id: 3,
          name: 'Yearly Domain',
          amount: 300000,
          billingCycle: BillingCycle.yearly,
          billingAnchor: 1,
          startDate: DateTime(2025, 3),
          nextBillingDate: DateTime(2026, 3),
        );

        final futureSub = Subscription(
          id: 4,
          name: 'Future Plan',
          amount: 50000,
          billingCycle: BillingCycle.monthly,
          billingAnchor: 15,
          startDate: DateTime(2026, 2, 15),
          nextBillingDate: DateTime(2026, 3, 15),
        );

        final pausedOverdue = Subscription(
          id: 5,
          name: 'Paused Old Plan',
          amount: 40000,
          billingCycle: BillingCycle.monthly,
          billingAnchor: 1,
          startDate: DateTime(2025),
          nextBillingDate: DateTime(2026),
          isActive: false,
        );

        final repo = _InMemorySubscriptionRepository(<Subscription>[
          weeklyOverdue,
          monthlyAnchor31Overdue,
          yearlyOverdue,
          futureSub,
          pausedOverdue,
        ]);
        final notif = _SpyNotificationService();
        final service = SubscriptionMaintenanceService(repo, notif);

        final count = await service.advanceOverdueSubscriptions(
          referenceDate: referenceDate,
        );

        expect(count, equals(3));
        expect(repo.items[1]?.nextBillingDate, equals(DateTime(2026, 3, 9)));
        expect(repo.items[2]?.nextBillingDate, equals(DateTime(2026, 3, 31)));
        expect(repo.items[3]?.nextBillingDate, equals(DateTime(2027, 3)));
        expect(repo.items[4]?.nextBillingDate, equals(DateTime(2026, 3, 15)));
        expect(repo.items[5]?.nextBillingDate, equals(DateTime(2026)));

        // Notifications only scheduled for notifyEnabled == true (id 1 and 3)
        expect(
          notif.scheduledSubscriptions.map((s) => s.id),
          unorderedEquals(<int>[1, 3]),
        );
      },
    );
  });
}
