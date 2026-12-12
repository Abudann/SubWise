import 'dart:io';
import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/l10n/generated/app_localizations.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    String Function()? languageCodeReader,
  })  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _languageCodeReader = languageCodeReader;

  static const String channelId = 'subwise_reminders';
  static const String channelName = 'Bill Reminders';
  static const String channelDescription =
      'Automatic reminders before subscription renewal dates';

  final FlutterLocalNotificationsPlugin _plugin;
  final String Function()? _languageCodeReader;
  bool _initialized = false;

  AppLocalizations _currentL10n() {
    final code = _languageCodeReader?.call() ?? 'en';
    return lookupAppLocalizations(Locale(code == 'id' ? 'id' : 'en'));
  }

  Future<void> initialize({
    required void Function(String route) onRouteSelected,
  }) async {
    if (_initialized) {
      return;
    }

    tz.initializeTimeZones();
    await _configureLocalTimezone();

    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_stat_subwise',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'Open notification',
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
      linux: linuxSettings,
    );

    await _plugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final payload = response.payload;
        if (payload != null && payload.trim().isNotEmpty) {
          onRouteSelected(payload.trim());
        }
      },
    );

    if (Platform.isAndroid) {
      const channel = AndroidNotificationChannel(
        channelId,
        channelName,
        description: channelDescription,
        importance: Importance.high,
      );
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }

    _initialized = true;
  }

  Future<void> _configureLocalTimezone() async {
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      final tzName = tzInfo.identifier.trim();
      if (tzName.isNotEmpty) {
        tz.setLocalLocation(tz.getLocation(tzName));
        return;
      }
    } catch (_) {
      // Fallback safely to UTC when platform timezone lookup fails.
    }
    tz.setLocalLocation(tz.getLocation('UTC'));
  }

  Future<String?> getInitialNotificationRoute() async {
    try {
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails == null || !launchDetails.didNotificationLaunchApp) {
        return null;
      }
      final payload = launchDetails.notificationResponse?.payload?.trim();
      if (payload == null || payload.isEmpty) {
        return null;
      }
      return payload;
    } catch (_) {
      return null;
    }
  }

  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidPlugin?.requestNotificationsPermission();
      return granted ?? false;
    }

    if (Platform.isIOS) {
      final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final granted = await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    if (Platform.isMacOS) {
      final macPlugin = _plugin.resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>();
      final granted = await macPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return true;
  }

  Future<bool> hasPermission() async {
    if (Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return (await androidPlugin?.areNotificationsEnabled()) ?? false;
    }

    if (Platform.isIOS) {
      final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final status = await iosPlugin?.checkPermissions();
      return status?.isEnabled ?? false;
    }

    if (Platform.isMacOS) {
      final macPlugin = _plugin.resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>();
      final status = await macPlugin?.checkPermissions();
      return status?.isEnabled ?? false;
    }

    return true;
  }

  Future<void> scheduleSubscriptionReminder(Subscription subscription) async {
    if (!subscription.isActive || subscription.notifyDaysBefore < 0) {
      return;
    }

    final billing = subscription.nextBillingDate;
    final reminderCalendarDate = DateTime(
      billing.year,
      billing.month,
      billing.day - subscription.notifyDaysBefore,
    );
    final scheduledTime = tz.TZDateTime(
      tz.local,
      reminderCalendarDate.year,
      reminderCalendarDate.month,
      reminderCalendarDate.day,
      9,
    );

    final now = tz.TZDateTime.now(tz.local);
    if (!scheduledTime.isAfter(now)) {
      return;
    }

    final notificationId = subscription.id;
    if (notificationId == null) {
      return;
    }

    final formattedAmount = _formatCurrencyAmount(
      amount: subscription.amount,
      currencyCode: subscription.currencyCode,
    );

    final l10n = _currentL10n();
    final title = l10n.notifBillTitle(subscription.name);
    final body = subscription.notifyDaysBefore == 0
        ? l10n.notifBillBodyToday(formattedAmount)
        : l10n.notifBillBodyInDays(
            formattedAmount,
            subscription.notifyDaysBefore,
          );
    final payload = '/subscription/detail/$notificationId';

    final notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        l10n.notifChannelName,
        channelDescription: l10n.notifChannelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
      macOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    var scheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
    if (Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      try {
        final canExact =
            (await androidPlugin?.canScheduleExactNotifications()) ?? false;
        if (canExact) {
          scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;
        }
      } catch (_) {
        scheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
      }
    }

    try {
      await _plugin.zonedSchedule(
        notificationId,
        title,
        body,
        scheduledTime,
        notificationDetails,
        androidScheduleMode: scheduleMode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
    } catch (_) {
      if (scheduleMode == AndroidScheduleMode.exactAllowWhileIdle) {
        try {
          await _plugin.zonedSchedule(
            notificationId,
            title,
            body,
            scheduledTime,
            notificationDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            payload: payload,
          );
        } catch (_) {
          // Safely ignore if OS restricts scheduling while app runs.
        }
      }
    }
  }

  Future<void> cancelReminder(int subscriptionId) async {
    await _plugin.cancel(subscriptionId);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  Future<void> rescheduleAll(List<Subscription> subscriptions) async {
    await cancelAll();
    for (final subscription in subscriptions) {
      if (subscription.isActive) {
        await scheduleSubscriptionReminder(subscription);
      }
    }
  }

  String _formatCurrencyAmount({
    required double amount,
    required String currencyCode,
  }) {
    final code = currencyCode.trim().toUpperCase();
    const zeroDecimalCurrencies = <String>{'IDR', 'JPY'};
    const symbols = <String, String>{
      'IDR': 'Rp ',
      'USD': r'$',
      'EUR': 'EUR ',
      'SGD': r'S$',
      'GBP': '£',
      'JPY': '¥',
      'AUD': r'A$',
      'MYR': 'RM ',
    };

    final decimalDigits = zeroDecimalCurrencies.contains(code) ? 0 : 2;
    final symbol = symbols[code] ?? '$code ';
    final locale = code == 'IDR' ? 'id_ID' : 'en_US';

    try {
      final formatter = NumberFormat.currency(
        locale: locale,
        symbol: symbol,
        decimalDigits: decimalDigits,
      );
      return formatter.format(amount);
    } catch (_) {
      return '$symbol${amount.toStringAsFixed(decimalDigits)}';
    }
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(
    languageCodeReader: () => ref.read(appLanguageProvider),
  );
});
