import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:subwise/features/notification/data/services/notification_service.dart';
import 'package:subwise/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:subwise/features/subscription/domain/services/billing_calculator.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';

/// Maintains active subscriptions on startup by rolling overdue
/// `nextBillingDate` values forward to the next valid cycle date and
/// rescheduling their local reminders.
class SubscriptionMaintenanceService {
  const SubscriptionMaintenanceService(
    this._repository,
    this._notificationService,
  );

  final SubscriptionRepository _repository;
  final NotificationService _notificationService;

  /// Advances any active subscriptions whose `nextBillingDate` falls before
  /// [referenceDate] (today by default) to the next valid cycle date.
  ///
  /// Returns the number of subscriptions updated.
  Future<int> advanceOverdueSubscriptions({DateTime? referenceDate}) async {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final activeResult = await _repository.getAllActive();
    return activeResult.fold(
      (_) async => 0,
      (subscriptions) async {
        var updatedCount = 0;

        for (final sub in subscriptions) {
          final currentNext = DateTime(
            sub.nextBillingDate.year,
            sub.nextBillingDate.month,
            sub.nextBillingDate.day,
          );
          if (!currentNext.isBefore(today)) {
            continue;
          }

          final nextDate = BillingCalculator.calculateNextBillingDate(
            startDate: sub.startDate,
            cycle: sub.billingCycle,
            billingAnchor: sub.billingAnchor,
            referenceDate: today,
          );

          if (nextDate == currentNext) {
            continue;
          }

          final updated = sub.copyWith(nextBillingDate: nextDate);
          final updateResult = await _repository.update(updated);
          if (updateResult.isRight()) {
            updatedCount++;
            if (updated.notifyEnabled) {
              await _notificationService.scheduleSubscriptionReminder(updated);
            }
          }
        }

        return updatedCount;
      },
    );
  }
}

/// Provider for [SubscriptionMaintenanceService].
final subscriptionMaintenanceServiceProvider =
    Provider<SubscriptionMaintenanceService>((ref) {
  final repository = ref.watch(subscriptionRepositoryProvider);
  final notificationService = ref.watch(notificationServiceProvider);
  return SubscriptionMaintenanceService(repository, notificationService);
});
