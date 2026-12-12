import 'dart:ffi' show DynamicLibrary;
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/open.dart';
import 'package:subwise/core/database/app_database.dart';
import 'package:subwise/core/database/database_provider.dart';
import 'package:subwise/core/theme/app_theme.dart';
import 'package:subwise/features/notification/data/services/notification_service.dart';
import 'package:subwise/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/presentation/screens/subscription_form_screen.dart';

class _TrackingNotificationService implements NotificationService {
  _TrackingNotificationService({required this.permissionInitiallyGranted});

  final bool permissionInitiallyGranted;
  int requestPermissionCalls = 0;
  final List<Subscription> scheduled = <Subscription>[];

  @override
  Future<void> initialize({
    required void Function(String route) onRouteSelected,
  }) async {}

  @override
  Future<String?> getInitialNotificationRoute() async => null;

  @override
  Future<bool> hasPermission() async => permissionInitiallyGranted;

  @override
  Future<bool> requestPermission() async {
    requestPermissionCalls++;
    return true;
  }

  @override
  Future<void> scheduleSubscriptionReminder(Subscription subscription) async {
    scheduled.add(subscription);
  }

  @override
  Future<void> cancelReminder(int subscriptionId) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> rescheduleAll(List<Subscription> subscriptions) async {}
}

void main() {
  setUpAll(() async {
    if (Platform.isLinux) {
      open.overrideFor(
        OperatingSystem.linux,
        () => DynamicLibrary.open('libsqlite3.so.0'),
      );
    }
    await initializeDateFormatting('en_US');
    await initializeDateFormatting('id_ID');
  });

  testWidgets(
    'Create mode inherits preferred currency and default reminder days from '
    'Settings and renders all unified reminder chips without overflow',
    (WidgetTester tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => tester.runAsync(db.close));

      SharedPreferences.setMockInitialValues(<String, Object>{
        SettingsKeys.primaryCurrency: 'USD',
        SettingsKeys.defaultReminderDays: 5,
      });
      final prefs = await SharedPreferences.getInstance();
      final notif = _TrackingNotificationService(
        permissionInitiallyGranted: true,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(prefs),
            notificationServiceProvider.overrideWithValue(notif),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const SubscriptionFormScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Primary currency from Settings should be selected by default
      expect(find.text('USD'), findsOneWidget);

      // Scroll vertical Form ListView to reminder chips
      final h5Finder = find.widgetWithText(ChoiceChip, '5d');
      await tester.scrollUntilVisible(
        h5Finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      for (final label in const <String>[
        'Same day',
        '1d',
        '2d',
        '3d',
        '5d',
        '7d',
      ]) {
        expect(find.widgetWithText(ChoiceChip, label), findsOneWidget);
      }

      final h5Chip = tester.widget<ChoiceChip>(h5Finder);
      expect(h5Chip.selected, isTrue);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    },
  );

  testWidgets(
    'Saving first active subscription with reminder prompts '
    'NotificationRationaleSheet when permission missing and marks shown',
    (WidgetTester tester) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => tester.runAsync(db.close));

      SharedPreferences.setMockInitialValues(<String, Object>{
        SettingsKeys.primaryCurrency: 'IDR',
        SettingsKeys.defaultReminderDays: 3,
      });
      final prefs = await SharedPreferences.getInstance();
      final notif = _TrackingNotificationService(
        permissionInitiallyGranted: false,
      );

      final router = GoRouter(
        initialLocation: '/',
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => context.push('/add'),
                  child: const Text('Buka Form'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/add',
            builder: (context, state) => const SubscriptionFormScreen(),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(prefs),
            notificationServiceProvider.overrideWithValue(notif),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buka Form'));
      await tester.pumpAndSettle();

      // Select Netflix preset to populate valid name, nominal, and category
      final netflixChip = find.text('Netflix');
      await tester.ensureVisible(netflixChip);
      await tester.tap(netflixChip);
      await tester.pumpAndSettle();

      final saveButton = find.text('Save Subscription');
      await tester.scrollUntilVisible(
        saveButton,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // NotificationRationaleSheet must be displayed
      expect(find.text('Never Miss a Renewal'), findsOneWidget);
      final allowCta = find.text('Allow Reminders');
      expect(allowCta, findsOneWidget);

      await tester.tap(allowCta);
      await tester.pumpAndSettle();

      expect(notif.requestPermissionCalls, equals(1));
      expect(
        prefs.getBool(SettingsKeys.notificationRationaleShown),
        isTrue,
      );
      expect(notif.scheduled, isNotEmpty);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    },
  );
}
