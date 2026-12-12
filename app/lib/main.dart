import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:subwise/app.dart';
import 'package:subwise/core/router/app_router.dart';
import 'package:subwise/features/notification/data/services/notification_service.dart';
import 'package:subwise/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:subwise/features/subscription/domain/services/subscription_maintenance_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait<void>(<Future<void>>[
    initializeDateFormatting('en_US'),
    initializeDateFormatting('id_ID'),
  ]);

  final prefs = await SharedPreferences.getInstance();

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
  );

  final router = container.read(appRouterProvider);
  final notificationService = container.read(notificationServiceProvider);

  await notificationService.initialize(
    onRouteSelected: (route) {
      if (route.startsWith('/')) {
        unawaited(container.read(appRouterProvider).push(route));
      }
    },
  );

  try {
    await container
        .read(subscriptionMaintenanceServiceProvider)
        .advanceOverdueSubscriptions();
  } catch (_) {
    // Never block app startup on maintenance errors.
  }

  final initialNotificationRoute =
      await notificationService.getInitialNotificationRoute();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SubWiseApp(),
    ),
  );

  if (initialNotificationRoute != null &&
      initialNotificationRoute.startsWith('/') &&
      container.read(onboardingCompletedProvider)) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(router.push(initialNotificationRoute));
    });
  }
}
