import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:subwise/core/database/database_provider.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/features/currency/presentation/providers/currency_providers.dart';
import 'package:subwise/features/notification/data/services/notification_service.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/subscription/data/repositories/subscription_repository_impl.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/domain/repositories/subscription_repository.dart';

/// Available sorting options for subscription list (US-13).
enum SubscriptionSortOption {
  nearestDue('Jatuh tempo terdekat'),
  highestPrice('Harga tertinggi'),
  lowestPrice('Harga terendah'),
  nameAz('Nama A-Z');

  const SubscriptionSortOption(this.label);
  final String label;
}

/// Provider for [SubscriptionRepository].
final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SubscriptionRepositoryImpl(db);
});

/// Reactive stream of all subscriptions from SQLite.
final subscriptionsStreamProvider = StreamProvider<List<Subscription>>((ref) {
  final repository = ref.watch(subscriptionRepositoryProvider);
  return repository.watchAll();
});

/// Provider for single subscription by id.
final subscriptionDetailProvider =
    Provider.family<Subscription?, int>((ref, id) {
  final asyncSubscriptions = ref.watch(subscriptionsStreamProvider);
  return asyncSubscriptions.maybeWhen(
    data: (list) {
      for (final item in list) {
        if (item.id == id) return item;
      }
      return null;
    },
    orElse: () => null,
  );
});

/// Current search query in subscription list.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Selected sort option in subscription list.
final subscriptionSortProvider = StateProvider<SubscriptionSortOption>(
  (ref) => SubscriptionSortOption.nearestDue,
);

/// Filtered and sorted subscription list according to query and sort option.
final filteredSubscriptionsProvider = Provider<List<Subscription>>((ref) {
  final asyncList = ref.watch(subscriptionsStreamProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final sort = ref.watch(subscriptionSortProvider);
  final primaryCurrency = ref.watch(primaryCurrencyProvider);
  final rates = ref.watch(exchangeRatesMapProvider);
  final fallbackRates = buildFallbackRatesToTarget(primaryCurrency);

  double normalizedMonthly(Subscription sub) {
    return convertCurrency(
          amount: sub.monthlyAmount,
          fromCurrency: sub.currencyCode,
          toCurrency: primaryCurrency,
          ratesToTarget: rates,
        ) ??
        convertCurrency(
          amount: sub.monthlyAmount,
          fromCurrency: sub.currencyCode,
          toCurrency: primaryCurrency,
          ratesToTarget: fallbackRates,
        ) ??
        sub.monthlyAmount;
  }

  return asyncList.maybeWhen(
    data: (subscriptions) {
      var result = subscriptions;

      // Filter by search query (name or notes)
      if (query.isNotEmpty) {
        result = result.where((sub) {
          final matchesName = sub.name.toLowerCase().contains(query);
          final matchesNotes =
              sub.notes?.toLowerCase().contains(query) ?? false;
          return matchesName || matchesNotes;
        }).toList();
      }

      // Sort
      final sorted = List<Subscription>.from(result);
      switch (sort) {
        case SubscriptionSortOption.nearestDue:
          sorted.sort((a, b) => a.nextBillingDate.compareTo(b.nextBillingDate));
        case SubscriptionSortOption.highestPrice:
          sorted.sort(
            (a, b) => normalizedMonthly(b).compareTo(normalizedMonthly(a)),
          );
        case SubscriptionSortOption.lowestPrice:
          sorted.sort(
            (a, b) => normalizedMonthly(a).compareTo(normalizedMonthly(b)),
          );
        case SubscriptionSortOption.nameAz:
          sorted.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
      }
      return sorted;
    },
    orElse: () => const [],
  );
});

/// Active subscriptions subset from filtered list.
final activeSubscriptionsProvider = Provider<List<Subscription>>((ref) {
  final list = ref.watch(filteredSubscriptionsProvider);
  return list.where((sub) => sub.isActive).toList();
});

/// Inactive (paused) subscriptions subset from filtered list.
final inactiveSubscriptionsProvider = Provider<List<Subscription>>((ref) {
  final list = ref.watch(filteredSubscriptionsProvider);
  return list.where((sub) => !sub.isActive).toList();
});

/// Grouped active subscriptions by category name (preserving order).
final activeGroupedByCategoryProvider =
    Provider<Map<String, List<Subscription>>>((ref) {
  final activeList = ref.watch(activeSubscriptionsProvider);
  final map = <String, List<Subscription>>{};
  for (final sub in activeList) {
    final catName = sub.categoryName ?? 'Lainnya';
    map.putIfAbsent(catName, () => []).add(sub);
  }
  return map;
});

/// Async notifier for performing subscription mutation actions.
class SubscriptionActionController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<Either<Failure, int>> addSubscription(
    Subscription subscription,
  ) async {
    state = const AsyncLoading();
    final repo = ref.read(subscriptionRepositoryProvider);
    final result = await repo.add(subscription);
    if (result.isRight()) {
      final id = result.getOrElse((_) => 0);
      final createdSub = subscription.copyWith(id: id);
      if (createdSub.isActive && createdSub.notifyEnabled) {
        final notifService = ref.read(notificationServiceProvider);
        await notifService.scheduleSubscriptionReminder(createdSub);
      }
    }
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
    return result;
  }

  Future<Either<Failure, void>> updateSubscription(
    Subscription subscription,
  ) async {
    state = const AsyncLoading();
    final repo = ref.read(subscriptionRepositoryProvider);
    final result = await repo.update(subscription);
    if (result.isRight() && subscription.id != null) {
      final notifService = ref.read(notificationServiceProvider);
      if (subscription.isActive && subscription.notifyEnabled) {
        await notifService.scheduleSubscriptionReminder(subscription);
      } else {
        await notifService.cancelReminder(subscription.id!);
      }
    }
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
    return result;
  }

  Future<Either<Failure, void>> toggleActive(
    int id, {
    required bool isActive,
  }) async {
    state = const AsyncLoading();
    final repo = ref.read(subscriptionRepositoryProvider);
    final result = await repo.toggleActive(id, isActive: isActive);
    if (result.isRight()) {
      final notifService = ref.read(notificationServiceProvider);
      if (!isActive) {
        await notifService.cancelReminder(id);
      } else {
        final subResult = await repo.getById(id);
        await subResult.fold(
          (_) async {},
          (subscription) async {
            if (subscription.notifyEnabled) {
              await notifService.scheduleSubscriptionReminder(subscription);
            }
          },
        );
      }
    }
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
    return result;
  }

  Future<Either<Failure, void>> deleteSubscription(int id) async {
    state = const AsyncLoading();
    final repo = ref.read(subscriptionRepositoryProvider);
    final result = await repo.delete(id);
    if (result.isRight()) {
      final notifService = ref.read(notificationServiceProvider);
      await notifService.cancelReminder(id);
    }
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (_) => const AsyncData(null),
    );
    return result;
  }
}

final subscriptionActionControllerProvider =
    AutoDisposeAsyncNotifierProvider<SubscriptionActionController, void>(
  SubscriptionActionController.new,
);
