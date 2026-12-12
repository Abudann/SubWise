import 'package:flutter_test/flutter_test.dart';

import 'package:subwise/features/subscription/domain/entities/subscription.dart';

void main() {
  group('Subscription entity calculations', () {
    Subscription buildSub({
      required double amount,
      required BillingCycle cycle,
      required DateTime nextBillingDate,
      bool isActive = true,
    }) {
      return Subscription(
        id: 1,
        name: 'Test Service',
        amount: amount,
        billingCycle: cycle,
        billingAnchor: nextBillingDate.day,
        startDate: DateTime(2026),
        nextBillingDate: nextBillingDate,
        isActive: isActive,
      );
    }

    test('should normalize weekly amount to monthly using 52/12', () {
      // Arrange
      final sub = buildSub(
        amount: 12000,
        cycle: BillingCycle.weekly,
        nextBillingDate: DateTime.now().add(const Duration(days: 5)),
      );

      // Act & Assert
      expect(sub.monthlyAmount, closeTo(52000, 0.01));
      expect(sub.yearlyAmount, closeTo(624000, 0.01));
    });

    test('should keep monthly amount and multiply by 12 for yearly', () {
      // Arrange
      final sub = buildSub(
        amount: 186000,
        cycle: BillingCycle.monthly,
        nextBillingDate: DateTime.now().add(const Duration(days: 2)),
      );

      // Act & Assert
      expect(sub.monthlyAmount, 186000);
      expect(sub.yearlyAmount, 2232000);
    });

    test('should divide yearly amount by 12 for monthly equivalent', () {
      // Arrange
      final sub = buildSub(
        amount: 1200000,
        cycle: BillingCycle.yearly,
        nextBillingDate: DateTime.now().add(const Duration(days: 30)),
      );

      // Act & Assert
      expect(sub.monthlyAmount, 100000);
      expect(sub.yearlyAmount, 1200000);
    });

    test('should mark active subscription due within 3 days as urgent', () {
      // Arrange
      final now = DateTime.now();
      final dueSoon = buildSub(
        amount: 54990,
        cycle: BillingCycle.monthly,
        nextBillingDate: DateTime(now.year, now.month, now.day).add(
          const Duration(days: 2),
        ),
      );
      final paused = dueSoon.copyWith(isActive: false);

      // Act & Assert
      expect(dueSoon.isUrgent, isTrue);
      expect(paused.isUrgent, isFalse);
    });
  });
}
