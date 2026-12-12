import 'package:flutter_test/flutter_test.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/domain/services/billing_calculator.dart';

void main() {
  group('BillingCalculator.toMonthlyAmount', () {
    test('weekly converts using (52 / 12) factor', () {
      final monthly =
          BillingCalculator.toMonthlyAmount(120, BillingCycle.weekly);
      expect(monthly, closeTo(520, 0.001));
    });

    test('monthly returns unchanged amount', () {
      final monthly =
          BillingCalculator.toMonthlyAmount(150000, BillingCycle.monthly);
      expect(monthly, 150000);
    });

    test('yearly divides by 12', () {
      final monthly =
          BillingCalculator.toMonthlyAmount(1200000, BillingCycle.yearly);
      expect(monthly, 100000);
    });
  });

  group('BillingCalculator.toYearlyAmount', () {
    test('weekly multiplies by 52', () {
      final yearly = BillingCalculator.toYearlyAmount(100, BillingCycle.weekly);
      expect(yearly, 5200);
    });

    test('monthly multiplies by 12', () {
      final yearly =
          BillingCalculator.toYearlyAmount(150000, BillingCycle.monthly);
      expect(yearly, 1800000);
    });

    test('yearly returns unchanged amount', () {
      final yearly =
          BillingCalculator.toYearlyAmount(500000, BillingCycle.yearly);
      expect(yearly, 500000);
    });
  });

  group('BillingCalculator.calculateNextBillingDate', () {
    test('future start date remains on start date', () {
      final start = DateTime(2026, 12);
      final ref = DateTime(2026, 11, 21);
      final next = BillingCalculator.calculateNextBillingDate(
        startDate: start,
        cycle: BillingCycle.monthly,
        billingAnchor: 1,
        referenceDate: ref,
      );
      expect(next, DateTime(2026, 12));
    });

    test('same-day bill is due today and not advanced to next cycle', () {
      final start = DateTime(2026, 10, 15);
      final ref = DateTime(2026, 11, 15);
      final next = BillingCalculator.calculateNextBillingDate(
        startDate: start,
        cycle: BillingCycle.monthly,
        billingAnchor: 15,
        referenceDate: ref,
      );
      expect(next, DateTime(2026, 11, 15));
    });

    test('weekly cycle advances by 7 days until on or after reference', () {
      final start = DateTime(2026, 11);
      final ref = DateTime(2026, 11, 10);
      final next = BillingCalculator.calculateNextBillingDate(
        startDate: start,
        cycle: BillingCycle.weekly,
        billingAnchor: 1,
        referenceDate: ref,
      );
      // Nov 1 -> Nov 8 -> Nov 15
      expect(next, DateTime(2026, 11, 15));
    });

    test(
      'monthly with 31st anchor clamps safely to Feb 28 in non-leap year',
      () {
      final start = DateTime(2025, 1, 31);
      final ref = DateTime(2025, 2);
      final next = BillingCalculator.calculateNextBillingDate(
        startDate: start,
        cycle: BillingCycle.monthly,
        billingAnchor: 31,
        referenceDate: ref,
      );
      expect(next, DateTime(2025, 2, 28));
    });

    test('monthly with 31st anchor clamps safely to Feb 29 in leap year', () {
      final start = DateTime(2024, 1, 31);
      final ref = DateTime(2024, 2);
      final next = BillingCalculator.calculateNextBillingDate(
        startDate: start,
        cycle: BillingCycle.monthly,
        billingAnchor: 31,
        referenceDate: ref,
      );
      expect(next, DateTime(2024, 2, 29));
    });

    test('monthly with 31st anchor restores 31st in March', () {
      final start = DateTime(2026, 1, 31);
      final ref = DateTime(2026, 3);
      final next = BillingCalculator.calculateNextBillingDate(
        startDate: start,
        cycle: BillingCycle.monthly,
        billingAnchor: 31,
        referenceDate: ref,
      );
      expect(next, DateTime(2026, 3, 31));
    });

    test('yearly cycle advances year-by-year with clamped date', () {
      final start = DateTime(2024, 2, 29); // leap day
      final ref = DateTime(2024, 3);
      final next = BillingCalculator.calculateNextBillingDate(
        startDate: start,
        cycle: BillingCycle.yearly,
        billingAnchor: 29,
        referenceDate: ref,
      );
      // 2025 is not a leap year, so Feb 29 clamps to Feb 28
      expect(next, DateTime(2025, 2, 28));
    });
  });
}
