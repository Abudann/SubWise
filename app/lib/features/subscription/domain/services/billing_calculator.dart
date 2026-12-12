import 'package:subwise/features/subscription/domain/entities/subscription.dart';

/// Pure domain service calculating billing amounts, normalized costs,
/// and safe future billing dates handling leap years and month-end clamping.
class BillingCalculator {
  const BillingCalculator._();

  /// Converts any [BillingCycle] cost into an equivalent monthly expense.
  ///
  /// Uses `52 / 12` for weekly cycles to prevent fractional annual drift.
  static double toMonthlyAmount(double amount, BillingCycle cycle) {
    return switch (cycle) {
      BillingCycle.weekly => amount * (52 / 12),
      BillingCycle.monthly => amount,
      BillingCycle.yearly => amount / 12,
    };
  }

  /// Converts any [BillingCycle] cost into an equivalent yearly expense.
  static double toYearlyAmount(double amount, BillingCycle cycle) {
    return switch (cycle) {
      BillingCycle.weekly => amount * 52,
      BillingCycle.monthly => amount * 12,
      BillingCycle.yearly => amount,
    };
  }

  /// Calculates the next due billing date that is greater than or equal to
  /// [referenceDate] (defaults to current date at 00:00:00).
  ///
  /// Guarantees safe calendar arithmetic:
  /// - Month-end anchor days (e.g. 31) clamp cleanly to 28/29 in Feb, 30 in Apr.
  /// - Leap year 29 Feb anchors clamp to 28 Feb in non-leap years.
  /// - Bills due today remain on today rather than advancing prematurely.
  static DateTime calculateNextBillingDate({
    required DateTime startDate,
    required BillingCycle cycle,
    required int billingAnchor,
    DateTime? referenceDate,
  }) {
    final ref = referenceDate ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    var next = DateTime(startDate.year, startDate.month, startDate.day);

    if (cycle == BillingCycle.monthly) {
      next = clampedDate(next.year, next.month, billingAnchor);
    } else if (cycle == BillingCycle.yearly) {
      next = clampedDate(next.year, startDate.month, billingAnchor);
    }

    while (next.isBefore(today)) {
      next = switch (cycle) {
        BillingCycle.weekly => next.add(const Duration(days: 7)),
        BillingCycle.monthly => addClampedMonths(next, 1, billingAnchor),
        BillingCycle.yearly =>
          clampedDate(next.year + 1, startDate.month, billingAnchor),
      };
    }

    return next;
  }

  /// Adds [months] to [date] and clamps the result to [anchorDay]
  /// or the last day of the target month.
  static DateTime addClampedMonths(DateTime date, int months, int anchorDay) {
    final totalMonths = date.year * 12 + (date.month - 1) + months;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    return clampedDate(targetYear, targetMonth, anchorDay);
  }

  /// Creates a [DateTime] with clamped day bounded between 1 and the
  /// last day of [month] in [year].
  static DateTime clampedDate(int year, int month, int desiredDay) {
    final lastDayOfMonth = DateTime(year, month + 1, 0).day;
    final clampedDay = desiredDay.clamp(1, lastDayOfMonth);
    return DateTime(year, month, clampedDay);
  }
}
