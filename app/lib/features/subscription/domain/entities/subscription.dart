import 'package:equatable/equatable.dart';

/// Billing cycle frequency for recurring bills.
enum BillingCycle {
  weekly('weekly', 'Mingguan'),
  monthly('monthly', 'Bulanan'),
  yearly('yearly', 'Tahunan');

  const BillingCycle(this.value, this.label);

  final String value;
  final String label;

  /// Parses persisted database value into [BillingCycle].
  static BillingCycle fromString(String value) {
    return BillingCycle.values.firstWhere(
      (e) => e.value == value,
      orElse: () => BillingCycle.monthly,
    );
  }
}

/// Pure domain entity representing a tracked subscription or recurring bill.
class Subscription extends Equatable {
  const Subscription({
    required this.name,
    required this.amount,
    required this.billingCycle,
    required this.billingAnchor,
    required this.startDate,
    required this.nextBillingDate,
    this.id,
    this.brandKey,
    this.currencyCode = 'IDR',
    this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.categoryCustomIconPath,
    this.notifyEnabled = true,
    this.notifyDaysBefore = 3,
    this.isActive = true,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String name;
  final String? brandKey;
  final double amount;
  final String currencyCode;
  final BillingCycle billingCycle;
  final int billingAnchor;
  final DateTime startDate;
  final DateTime nextBillingDate;
  final int? categoryId;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final String? categoryCustomIconPath;
  final bool notifyEnabled;
  final int notifyDaysBefore;
  final bool isActive;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Normalizes any billing cycle into an equivalent monthly cost.
  ///
  /// Uses 52 / 12 instead of 4.33 to prevent annual rounding drift.
  double get monthlyAmount {
    return switch (billingCycle) {
      BillingCycle.weekly => amount * (52 / 12),
      BillingCycle.monthly => amount,
      BillingCycle.yearly => amount / 12,
    };
  }

  /// Normalizes any billing cycle into an equivalent yearly cost.
  double get yearlyAmount {
    return switch (billingCycle) {
      BillingCycle.weekly => amount * 52,
      BillingCycle.monthly => amount * 12,
      BillingCycle.yearly => amount,
    };
  }

  /// Calendar days remaining until [nextBillingDate].
  int get daysUntilDue {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(
      nextBillingDate.year,
      nextBillingDate.month,
      nextBillingDate.day,
    );
    return due.difference(today).inDays;
  }

  /// True when active bill is due within 3 days (inclusive of today).
  bool get isUrgent => isActive && daysUntilDue <= 3 && daysUntilDue >= 0;

  /// Returns a modified copy of this [Subscription].
  Subscription copyWith({
    int? id,
    String? name,
    String? brandKey,
    double? amount,
    String? currencyCode,
    BillingCycle? billingCycle,
    int? billingAnchor,
    DateTime? startDate,
    DateTime? nextBillingDate,
    int? categoryId,
    String? categoryName,
    String? categoryIcon,
    String? categoryColor,
    String? categoryCustomIconPath,
    bool? notifyEnabled,
    int? notifyDaysBefore,
    bool? isActive,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Subscription(
      id: id ?? this.id,
      name: name ?? this.name,
      brandKey: brandKey ?? this.brandKey,
      amount: amount ?? this.amount,
      currencyCode: currencyCode ?? this.currencyCode,
      billingCycle: billingCycle ?? this.billingCycle,
      billingAnchor: billingAnchor ?? this.billingAnchor,
      startDate: startDate ?? this.startDate,
      nextBillingDate: nextBillingDate ?? this.nextBillingDate,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryColor: categoryColor ?? this.categoryColor,
      categoryCustomIconPath:
          categoryCustomIconPath ?? this.categoryCustomIconPath,
      notifyEnabled: notifyEnabled ?? this.notifyEnabled,
      notifyDaysBefore: notifyDaysBefore ?? this.notifyDaysBefore,
      isActive: isActive ?? this.isActive,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        brandKey,
        amount,
        currencyCode,
        billingCycle,
        billingAnchor,
        nextBillingDate,
        categoryId,
        categoryCustomIconPath,
        notifyEnabled,
        notifyDaysBefore,
        isActive,
      ];
}
