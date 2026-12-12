import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:subwise/features/category/domain/entities/category.dart';
import 'package:subwise/features/category/presentation/providers/category_providers.dart';
import 'package:subwise/features/currency/presentation/providers/currency_providers.dart';
import 'package:subwise/features/dashboard/domain/models/dashboard_view_state.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';

const int _maxVisibleCategories = 5;
const int _maxUpcomingBills = 5;
const String _defaultCurrency = 'IDR';
const String _othersBucketId = 'others';
const String _othersBucketName = 'Lainnya';
const String _othersBucketColorHex = '#57544A';
const String _fallbackCategoryColorHex = '#57544A';

/// Reactive provider combining subscriptions, categories, and currency rates
/// into a [DashboardViewState].
final dashboardViewStateProvider =
    Provider<AsyncValue<DashboardViewState>>((ref) {
  final subscriptionsAsync = ref.watch(subscriptionsStreamProvider);
  final categoriesAsync = ref.watch(categoriesStreamProvider);
  final primaryCurrency = ref.watch(primaryCurrencyProvider);
  final rates = ref.watch(exchangeRatesMapProvider);
  final ratesAsync = ref.watch(exchangeRatesResultProvider);
  final ratesResult = ratesAsync.valueOrNull;

  return subscriptionsAsync.when(
    data: (subscriptions) {
      return categoriesAsync.when(
        data: (categories) {
          final activeSubscriptions = subscriptions
              .where((subscription) => subscription.isActive)
              .toList(growable: false);

          return AsyncValue<DashboardViewState>.data(
            computeDashboardViewState(
              activeSubscriptions: activeSubscriptions,
              categories: categories,
              primaryCurrency: primaryCurrency,
              rates: rates,
              isStaleRates:
                  (ratesResult?.isStale ?? false) || ratesAsync.hasError,
              ratesLastUpdatedAt: ratesResult?.lastUpdatedAt,
            ),
          );
        },
        loading: () => const AsyncValue<DashboardViewState>.loading(),
        error: AsyncValue<DashboardViewState>.error,
      );
    },
    loading: () => const AsyncValue<DashboardViewState>.loading(),
    error: AsyncValue<DashboardViewState>.error,
  );
});

/// Pure calculation helper producing a [DashboardViewState] from active
/// subscriptions and available categories with optional multi-currency
/// conversion.
DashboardViewState computeDashboardViewState({
  required List<Subscription> activeSubscriptions,
  required List<Category> categories,
  String? primaryCurrency,
  Map<String, double> rates = const <String, double>{},
  bool isStaleRates = false,
  DateTime? ratesLastUpdatedAt,
}) {
  final active = activeSubscriptions
      .where((subscription) => subscription.isActive)
      .toList(growable: false);

  final resolvedPrimaryCurrency =
      (primaryCurrency ?? _resolvePrimaryCurrency(active)).trim().toUpperCase();

  if (active.isEmpty) {
    return DashboardViewState.empty(
      primaryCurrency: resolvedPrimaryCurrency,
      isStaleRates: isStaleRates,
      ratesLastUpdatedAt: ratesLastUpdatedAt,
    );
  }

  final fallbackRates = buildFallbackRatesToTarget(resolvedPrimaryCurrency);
  final hasForeignCurrency = active.any(
    (sub) => sub.currencyCode.trim().toUpperCase() != resolvedPrimaryCurrency,
  );

  var totalMonthlyBurn = 0.0;
  var hasUnconvertedCurrency = false;
  for (final subscription in active) {
    final convertedMonthly = _convertWithFallback(
      amount: subscription.monthlyAmount,
      fromCurrency: subscription.currencyCode,
      toCurrency: resolvedPrimaryCurrency,
      rates: rates,
      fallbackRates: fallbackRates,
    );

    if (convertedMonthly == null) {
      hasUnconvertedCurrency = true;
      continue;
    }

    totalMonthlyBurn += convertedMonthly;
  }
  final totalYearlyBurn = totalMonthlyBurn * 12;

  final categoryBreakdowns = _buildCategoryBreakdowns(
    activeSubscriptions: active,
    categories: categories,
    totalMonthlyBurn: totalMonthlyBurn,
    primaryCurrency: resolvedPrimaryCurrency,
    rates: rates,
    fallbackRates: fallbackRates,
  );
  final upcomingBills = _buildUpcomingBills(active);

  return DashboardViewState(
    totalMonthlyBurn: totalMonthlyBurn,
    totalYearlyBurn: totalYearlyBurn,
    activeCount: active.length,
    primaryCurrency: resolvedPrimaryCurrency,
    categoryBreakdowns: categoryBreakdowns,
    upcomingBills: upcomingBills,
    isStaleRates: isStaleRates,
    ratesLastUpdatedAt: ratesLastUpdatedAt,
    hasForeignCurrency: hasForeignCurrency,
    hasUnconvertedCurrency: hasUnconvertedCurrency,
  );
}

double? _convertWithFallback({
  required double amount,
  required String fromCurrency,
  required String toCurrency,
  required Map<String, double> rates,
  required Map<String, double> fallbackRates,
}) {
  return convertCurrency(
        amount: amount,
        fromCurrency: fromCurrency,
        toCurrency: toCurrency,
        ratesToTarget: rates,
      ) ??
      convertCurrency(
        amount: amount,
        fromCurrency: fromCurrency,
        toCurrency: toCurrency,
        ratesToTarget: fallbackRates,
      );
}

String _resolvePrimaryCurrency(List<Subscription> activeSubscriptions) {
  final frequency = <String, int>{};
  for (final subscription in activeSubscriptions) {
    final code = subscription.currencyCode.trim();
    if (code.isNotEmpty) {
      frequency[code] = (frequency[code] ?? 0) + 1;
    }
  }

  if (frequency.isEmpty) {
    return _defaultCurrency;
  }

  var selectedCurrency = _defaultCurrency;
  var maxCount = -1;
  frequency.forEach((code, count) {
    if (count > maxCount) {
      maxCount = count;
      selectedCurrency = code;
    }
  });
  return selectedCurrency;
}

List<CategorySpendItem> _buildCategoryBreakdowns({
  required List<Subscription> activeSubscriptions,
  required List<Category> categories,
  required double totalMonthlyBurn,
  required String primaryCurrency,
  required Map<String, double> rates,
  required Map<String, double> fallbackRates,
}) {
  final categoryById = <String, Category>{
    for (final category in categories)
      if (category.id != null) category.id.toString(): category,
  };

  final spendByCategory = <String, double>{};
  final countByCategory = <String, int>{};
  final fallbackNameByCategory = <String, String>{};
  final fallbackIconByCategory = <String, String?>{};

  for (final subscription in activeSubscriptions) {
    final categoryId = _resolveCategoryId(subscription.categoryId);
    final convertedMonthly = _convertWithFallback(
      amount: subscription.monthlyAmount,
      fromCurrency: subscription.currencyCode,
      toCurrency: primaryCurrency,
      rates: rates,
      fallbackRates: fallbackRates,
    );

    if (convertedMonthly == null) {
      continue;
    }

    spendByCategory[categoryId] =
        (spendByCategory[categoryId] ?? 0.0) + convertedMonthly;
    countByCategory[categoryId] = (countByCategory[categoryId] ?? 0) + 1;

    fallbackNameByCategory.putIfAbsent(
      categoryId,
      () => _resolveFallbackCategoryName(subscription.categoryName),
    );
    fallbackIconByCategory.putIfAbsent(
      categoryId,
      () => subscription.categoryIcon,
    );
  }

  final rawItems = spendByCategory.entries.map((entry) {
    final category = categoryById[entry.key];
    final amount = entry.value;
    final percentage =
        totalMonthlyBurn > 0 ? (amount / totalMonthlyBurn) * 100.0 : 0.0;

    return CategorySpendItem(
      categoryId: entry.key,
      name: category?.name ??
          fallbackNameByCategory[entry.key] ??
          _othersBucketName,
      colorHex: category?.colorHex ?? _fallbackCategoryColorHex,
      iconName: category?.iconName ?? fallbackIconByCategory[entry.key],
      customIconPath: category?.customIconPath,
      subscriptionCount: countByCategory[entry.key] ?? 0,
      monthlyAmount: amount,
      percentage: percentage,
    );
  }).toList()
    ..sort((a, b) {
      final amountComparison = b.monthlyAmount.compareTo(a.monthlyAmount);
      if (amountComparison != 0) {
        return amountComparison;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

  if (rawItems.length <= _maxVisibleCategories) {
    return List<CategorySpendItem>.unmodifiable(rawItems);
  }

  final topCategories = rawItems.sublist(0, _maxVisibleCategories);
  final remainingCategories = rawItems.sublist(_maxVisibleCategories);

  var othersMonthlyAmount = 0.0;
  var othersCount = 0;
  for (final item in remainingCategories) {
    othersMonthlyAmount += item.monthlyAmount;
    othersCount += item.subscriptionCount;
  }
  final othersPercentage = totalMonthlyBurn > 0
      ? (othersMonthlyAmount / totalMonthlyBurn) * 100.0
      : 0.0;

  return List<CategorySpendItem>.unmodifiable(<CategorySpendItem>[
    ...topCategories,
    CategorySpendItem(
      categoryId: _othersBucketId,
      name: _othersBucketName,
      colorHex: _othersBucketColorHex,
      iconName: 'more_horiz',
      subscriptionCount: othersCount,
      monthlyAmount: othersMonthlyAmount,
      percentage: othersPercentage,
      isOthersBucket: true,
    ),
  ]);
}

List<Subscription> _buildUpcomingBills(List<Subscription> activeSubscriptions) {
  final sorted = List<Subscription>.of(activeSubscriptions)
    ..sort((a, b) {
      final dateComparison = a.nextBillingDate.compareTo(b.nextBillingDate);
      if (dateComparison != 0) {
        return dateComparison;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

  return List<Subscription>.unmodifiable(sorted.take(_maxUpcomingBills));
}

String _resolveCategoryId(int? categoryId) {
  if (categoryId != null) {
    return categoryId.toString();
  }
  return 'uncategorized';
}

String _resolveFallbackCategoryName(String? categoryName) {
  if (categoryName != null && categoryName.isNotEmpty) {
    return categoryName;
  }
  return _othersBucketName;
}
