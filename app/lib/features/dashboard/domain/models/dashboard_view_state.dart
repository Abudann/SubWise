import 'package:flutter/foundation.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';

/// Represents a single category slice in the dashboard monthly spend breakdown.
@immutable
class CategorySpendItem {
  /// Creates a [CategorySpendItem].
  const CategorySpendItem({
    required this.categoryId,
    required this.name,
    required this.colorHex,
    required this.monthlyAmount,
    required this.percentage,
    this.iconName,
    this.customIconPath,
    this.subscriptionCount = 0,
    this.isOthersBucket = false,
  });

  /// Identifier of the category (or `'others'` when [isOthersBucket] is true).
  final String categoryId;

  /// Display name of the category.
  final String name;

  /// Hex color string used to render the segment, icon tint, and wave.
  final String colorHex;

  /// Total monthly spend normalized for this category.
  final double monthlyAmount;

  /// Exact share of total monthly burn on a 0–100 scale (e.g. `42.5`).
  final double percentage;

  /// Optional category icon key resolved to a simple Lucide vector icon.
  final String? iconName;

  /// Optional local file path for a user-uploaded custom category icon.
  final String? customIconPath;

  /// Number of active subscriptions belonging to this category.
  final int subscriptionCount;

  /// Whether this item represents the aggregated `'Lainnya'` overflow bucket.
  final bool isOthersBucket;

  /// Returns a copy of this item with the given fields replaced.
  CategorySpendItem copyWith({
    String? categoryId,
    String? name,
    String? colorHex,
    double? monthlyAmount,
    double? percentage,
    String? iconName,
    String? customIconPath,
    int? subscriptionCount,
    bool? isOthersBucket,
  }) {
    return CategorySpendItem(
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      monthlyAmount: monthlyAmount ?? this.monthlyAmount,
      percentage: percentage ?? this.percentage,
      iconName: iconName ?? this.iconName,
      customIconPath: customIconPath ?? this.customIconPath,
      subscriptionCount: subscriptionCount ?? this.subscriptionCount,
      isOthersBucket: isOthersBucket ?? this.isOthersBucket,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CategorySpendItem &&
        other.categoryId == categoryId &&
        other.name == name &&
        other.colorHex == colorHex &&
        other.monthlyAmount == monthlyAmount &&
        other.percentage == percentage &&
        other.iconName == iconName &&
        other.customIconPath == customIconPath &&
        other.subscriptionCount == subscriptionCount &&
        other.isOthersBucket == isOthersBucket;
  }

  @override
  int get hashCode => Object.hash(
        categoryId,
        name,
        colorHex,
        monthlyAmount,
        percentage,
        iconName,
        customIconPath,
        subscriptionCount,
        isOthersBucket,
      );

  @override
  String toString() {
    return 'CategorySpendItem('
        'categoryId: $categoryId, '
        'name: $name, '
        'colorHex: $colorHex, '
        'monthlyAmount: $monthlyAmount, '
        'percentage: $percentage, '
        'iconName: $iconName, '
        'subscriptionCount: $subscriptionCount, '
        'isOthersBucket: $isOthersBucket)';
  }
}

/// Immutable view state rendered by the SubWise dashboard screen.
@immutable
class DashboardViewState {
  /// Creates a [DashboardViewState].
  const DashboardViewState({
    required this.totalMonthlyBurn,
    required this.totalYearlyBurn,
    required this.activeCount,
    required this.categoryBreakdowns,
    required this.upcomingBills,
    this.primaryCurrency = 'IDR',
    this.isStaleRates = false,
    this.ratesLastUpdatedAt,
    this.hasForeignCurrency = false,
    this.hasUnconvertedCurrency = false,
  });

  /// Creates an empty dashboard view state when no active subscriptions exist.
  const DashboardViewState.empty({
    this.primaryCurrency = 'IDR',
    this.isStaleRates = false,
    this.ratesLastUpdatedAt,
    this.hasForeignCurrency = false,
    this.hasUnconvertedCurrency = false,
  })  : totalMonthlyBurn = 0,
        totalYearlyBurn = 0,
        activeCount = 0,
        categoryBreakdowns = const <CategorySpendItem>[],
        upcomingBills = const <Subscription>[];

  /// Accumulated monthly burn across all active subscriptions.
  final double totalMonthlyBurn;

  /// Projected yearly burn computed as `totalMonthlyBurn * 12`.
  final double totalYearlyBurn;

  /// Total number of active subscriptions.
  final int activeCount;

  /// Primary display currency code (defaults to `'IDR'`).
  final String primaryCurrency;

  /// Whether offline cached exchange rates were used during currency
  /// conversion.
  final bool isStaleRates;

  /// Timestamp of the latest exchange rates fetch, if any.
  final DateTime? ratesLastUpdatedAt;

  /// Whether at least one active subscription uses a currency different from
  /// [primaryCurrency].
  final bool hasForeignCurrency;

  /// Whether at least one foreign subscription could not be converted cleanly
  /// because its currency had neither live, cached, nor fallback rates.
  final bool hasUnconvertedCurrency;

  /// Top 5 categories sorted by monthly spend descending, plus an optional
  /// `'Lainnya'` bucket when more than 5 categories are active.
  final List<CategorySpendItem> categoryBreakdowns;

  /// Up to 5 active subscriptions ordered by earliest next billing date.
  final List<Subscription> upcomingBills;

  /// The soonest upcoming subscription bill, or `null` if none exist.
  Subscription? get nextImmediateBill =>
      upcomingBills.isNotEmpty ? upcomingBills.first : null;

  /// Returns `true` when the user has no active subscriptions.
  bool get isEmpty => activeCount == 0;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DashboardViewState &&
        other.totalMonthlyBurn == totalMonthlyBurn &&
        other.totalYearlyBurn == totalYearlyBurn &&
        other.activeCount == activeCount &&
        other.primaryCurrency == primaryCurrency &&
        other.isStaleRates == isStaleRates &&
        other.ratesLastUpdatedAt == ratesLastUpdatedAt &&
        other.hasForeignCurrency == hasForeignCurrency &&
        other.hasUnconvertedCurrency == hasUnconvertedCurrency &&
        listEquals(other.categoryBreakdowns, categoryBreakdowns) &&
        listEquals(other.upcomingBills, upcomingBills);
  }

  @override
  int get hashCode => Object.hash(
        totalMonthlyBurn,
        totalYearlyBurn,
        activeCount,
        primaryCurrency,
        isStaleRates,
        ratesLastUpdatedAt,
        hasForeignCurrency,
        hasUnconvertedCurrency,
        Object.hashAll(categoryBreakdowns),
        Object.hashAll(upcomingBills),
      );

  @override
  String toString() {
    return 'DashboardViewState('
        'totalMonthlyBurn: $totalMonthlyBurn, '
        'totalYearlyBurn: $totalYearlyBurn, '
        'activeCount: $activeCount, '
        'primaryCurrency: $primaryCurrency, '
        'isStaleRates: $isStaleRates, '
        'hasForeignCurrency: $hasForeignCurrency, '
        'hasUnconvertedCurrency: $hasUnconvertedCurrency, '
        'categoryBreakdowns: ${categoryBreakdowns.length}, '
        'upcomingBills: ${upcomingBills.length})';
  }
}
