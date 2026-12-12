import 'dart:ffi';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/open.dart';
import 'package:subwise/core/database/app_database.dart';
import 'package:subwise/core/database/database_provider.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/features/currency/domain/repositories/currency_repository.dart';
import 'package:subwise/features/currency/presentation/providers/currency_providers.dart';
import 'package:subwise/features/notification/data/services/notification_service.dart';
import 'package:subwise/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';

class _FakeNotificationService implements NotificationService {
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
  Future<void> scheduleSubscriptionReminder(Subscription subscription) async {}

  @override
  Future<void> cancelReminder(int subscriptionId) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> rescheduleAll(List<Subscription> subscriptions) async {}
}

class _FakeCurrencyRepository implements CurrencyRepository {
  static final ExchangeRatesResult _rates = ExchangeRatesResult(
    ratesToTarget: const <String, double>{'IDR': 1, 'USD': 16000},
    lastUpdatedAt: DateTime.utc(2026, 11, 21),
    isStale: false,
  );

  @override
  Future<Either<Failure, double>> getRate({
    required String base,
    required String target,
  }) async =>
      const Right<Failure, double>(16000);

  @override
  Future<Either<Failure, ExchangeRatesResult>> getRatesToTarget({
    required String targetCurrency,
    required Set<String> sourceCurrencies,
  }) async =>
      Right<Failure, ExchangeRatesResult>(_rates);

  @override
  Future<Either<Failure, ExchangeRatesResult>> forceRefreshRates({
    required String targetCurrency,
    required Set<String> sourceCurrencies,
  }) async =>
      Right<Failure, ExchangeRatesResult>(_rates);
}

void main() {
  setUpAll(() {
    open.overrideFor(
      OperatingSystem.linux,
      () => DynamicLibrary.open('libsqlite3.so.0'),
    );
  });

  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        notificationServiceProvider.overrideWithValue(
          _FakeNotificationService(),
        ),
        currencyRepositoryProvider.overrideWithValue(
          _FakeCurrencyRepository(),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  final netflix = Subscription(
    name: 'Netflix',
    brandKey: 'netflix',
    amount: 186000,
    billingCycle: BillingCycle.monthly,
    billingAnchor: 28,
    startDate: DateTime(2026, 1, 28),
    nextBillingDate: DateTime(2026, 11, 28),
    categoryId: 1,
    notes: 'Paket 4K UHD',
  );

  final spotify = Subscription(
    name: 'Spotify',
    brandKey: 'spotify',
    amount: 54990,
    billingCycle: BillingCycle.monthly,
    billingAnchor: 10,
    startDate: DateTime(2026, 1, 10),
    nextBillingDate: DateTime(2026, 11, 10),
    categoryId: 1,
    isActive: false, // Paused
  );

  final github = Subscription(
    name: 'GitHub Pro',
    brandKey: 'github',
    amount: 60000,
    billingCycle: BillingCycle.monthly,
    billingAnchor: 5,
    startDate: DateTime(2026, 1, 5),
    nextBillingDate: DateTime(2026, 11, 5),
    categoryId: 2,
    notes: 'Akun organisasi',
  );

  test(
    'filteredSubscriptionsProvider filters query and respects active state',
    () async {
      final sub = container.listen(subscriptionsStreamProvider, (_, __) {});
      final controller =
          container.read(subscriptionActionControllerProvider.notifier);
      await controller.addSubscription(netflix);
      await controller.addSubscription(spotify);
      await controller.addSubscription(github);

    await Future<void>.delayed(const Duration(milliseconds: 30));

    // All 3 items should exist in stream
    expect(container.read(filteredSubscriptionsProvider).length, 3);
    expect(container.read(activeSubscriptionsProvider).length, 2);
    expect(container.read(inactiveSubscriptionsProvider).length, 1);

    // Search for "4K" in notes
    container.read(searchQueryProvider.notifier).state = '4K';
    var filtered = container.read(filteredSubscriptionsProvider);
    expect(filtered.length, 1);
    expect(filtered.first.name, 'Netflix');

    // Search for "git" in name
    container.read(searchQueryProvider.notifier).state = 'git';
    filtered = container.read(filteredSubscriptionsProvider);
    expect(filtered.length, 1);
    expect(filtered.first.name, 'GitHub Pro');

    // Reset search
    container.read(searchQueryProvider.notifier).state = '';

    // Sort by highest price
    container.read(subscriptionSortProvider.notifier).state =
        SubscriptionSortOption.highestPrice;
    filtered = container.read(filteredSubscriptionsProvider);
    expect(filtered.first.name, 'Netflix'); // 186.000 is highest

    // Sort by name A-Z
    container.read(subscriptionSortProvider.notifier).state =
        SubscriptionSortOption.nameAz;
    filtered = container.read(filteredSubscriptionsProvider);
    expect(filtered.first.name, 'GitHub Pro');
    expect(filtered.last.name, 'Spotify');
    sub.close();
  });

  test('toggleActive updates active status and splits cleanly', () async {
    final sub = container.listen(subscriptionsStreamProvider, (_, __) {});
    final controller =
        container.read(subscriptionActionControllerProvider.notifier);
    final addRes = await controller.addSubscription(netflix);
    final id = addRes.getOrElse((_) => -1);

    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(container.read(activeSubscriptionsProvider).length, 1);
    expect(container.read(inactiveSubscriptionsProvider).length, 0);

    // Toggle pause
    await controller.toggleActive(id, isActive: false);
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(container.read(activeSubscriptionsProvider).length, 0);
    expect(container.read(inactiveSubscriptionsProvider).length, 1);
    sub.close();
  });

  test('price sorting normalizes foreign currencies into primary currency',
      () async {
    final sub = container.listen(subscriptionsStreamProvider, (_, __) {});
    final ratesSub = container.listen(exchangeRatesResultProvider, (_, __) {});
    final controller =
        container.read(subscriptionActionControllerProvider.notifier);

    final usdSub = Subscription(
      name: 'Claude Pro',
      amount: 10,
      currencyCode: 'USD',
      billingCycle: BillingCycle.monthly,
      billingAnchor: 1,
      startDate: DateTime(2026),
      nextBillingDate: DateTime(2026, 12),
    );
    final idrSub = Subscription(
      name: 'Local Gym',
      amount: 100000,
      billingCycle: BillingCycle.monthly,
      billingAnchor: 2,
      startDate: DateTime(2026),
      nextBillingDate: DateTime(2026, 12, 2),
    );

    await controller.addSubscription(usdSub);
    await controller.addSubscription(idrSub);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    // USD 10 * 16000 = IDR 160.000 > IDR 100.000
    container.read(subscriptionSortProvider.notifier).state =
        SubscriptionSortOption.highestPrice;
    var sorted = container.read(filteredSubscriptionsProvider);
    expect(sorted.first.name, 'Claude Pro');
    expect(sorted.last.name, 'Local Gym');

    container.read(subscriptionSortProvider.notifier).state =
        SubscriptionSortOption.lowestPrice;
    sorted = container.read(filteredSubscriptionsProvider);
    expect(sorted.first.name, 'Local Gym');
    expect(sorted.last.name, 'Claude Pro');

    sub.close();
    ratesSub.close();
  });
}
