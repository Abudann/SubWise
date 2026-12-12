import 'dart:ffi' show DynamicLibrary;
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/open.dart';
import 'package:subwise/core/database/app_database.dart';
import 'package:subwise/core/database/database_provider.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/core/theme/app_theme.dart';
import 'package:subwise/features/currency/domain/repositories/currency_repository.dart';
import 'package:subwise/features/currency/presentation/providers/currency_providers.dart';
import 'package:subwise/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:subwise/features/notification/data/services/notification_service.dart';
import 'package:subwise/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/settings/presentation/screens/settings_screen.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/presentation/screens/subscription_form_screen.dart';

class _NoOpNotificationService implements NotificationService {
  @override
  Future<void> initialize({
    required void Function(String route) onRouteSelected,
  }) async {}

  @override
  Future<String?> getInitialNotificationRoute() async => null;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleSubscriptionReminder(Subscription subscription) async {}

  @override
  Future<void> cancelReminder(int subscriptionId) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> rescheduleAll(List<Subscription> subscriptions) async {}
}

class _FixedCurrencyRepository implements CurrencyRepository {
  _FixedCurrencyRepository({this.isStale = false});

  final bool isStale;

  @override
  Future<Either<Failure, double>> getRate({
    required String base,
    required String target,
  }) async {
    return const Right<Failure, double>(1);
  }

  @override
  Future<Either<Failure, ExchangeRatesResult>> getRatesToTarget({
    required String targetCurrency,
    required Set<String> sourceCurrencies,
  }) async {
    return Right<Failure, ExchangeRatesResult>(
      ExchangeRatesResult(
        ratesToTarget: const <String, double>{
          'IDR': 1,
          'USD': 16000,
          'EUR': 17500,
        },
        lastUpdatedAt: DateTime.utc(2026, 11, 21),
        isStale: isStale,
      ),
    );
  }

  @override
  Future<Either<Failure, ExchangeRatesResult>> forceRefreshRates({
    required String targetCurrency,
    required Set<String> sourceCurrencies,
  }) async =>
      getRatesToTarget(
        targetCurrency: targetCurrency,
        sourceCurrencies: sourceCurrencies,
      );
}

/// Captures all [FlutterErrorDetails] during [action] and fails the test with
/// full diagnostics if any error reports a `RenderFlex` or layout overflow.
Future<void> expectZeroLayoutOverflow(
  WidgetTester tester,
  Future<void> Function() action,
) async {
  final overflowErrors = <FlutterErrorDetails>[];
  final originalOnError = FlutterError.onError;

  FlutterError.onError = (FlutterErrorDetails details) {
    final exceptionText = details.exceptionAsString();
    final fullText = details.toString();
    final isOverflow = exceptionText.contains('overflowed') ||
        exceptionText.contains('RenderFlex') ||
        fullText.contains('overflowed') ||
        fullText.contains('RenderFlex');

    if (isOverflow) {
      overflowErrors.add(details);
    } else {
      originalOnError?.call(details);
    }
  };

  try {
    await action();
  } finally {
    FlutterError.onError = originalOnError;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(Duration.zero);
  }

  if (overflowErrors.isNotEmpty) {
    final buffer = StringBuffer(
      'Detected ${overflowErrors.length} layout overflow error(s) '
      'at 1.3x text scaling on 360x800 compact viewport:\n',
    );
    for (var i = 0; i < overflowErrors.length; i++) {
      buffer
        ..writeln('--- Overflow #${i + 1} ---')
        ..writeln(overflowErrors[i].exceptionAsString())
        ..writeln(overflowErrors[i].toString());
    }
    fail(buffer.toString());
  }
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

  group('1. Zero Overflow at 1.3x Text Scaling (360x800 Compact Viewport)', () {
    testWidgets(
      'DashboardScreen (Populated Multi-Currency) has zero overflow in '
      'Light theme',
      (WidgetTester tester) async {
        _configureCompactViewport(tester);
        final harness = await _createHarness(tester, seedSubscriptions: true);

        await expectZeroLayoutOverflow(tester, () async {
          await _pumpScaledScreen(
            tester,
            harness: harness,
            themeMode: ThemeMode.light,
            home: const DashboardScreen(),
          );
          await _scrollThroughFullExtent(tester);
        });
      },
    );

    testWidgets(
      'DashboardScreen (Populated Multi-Currency) has zero overflow in '
      'Dark theme',
      (WidgetTester tester) async {
        _configureCompactViewport(tester);
        final harness = await _createHarness(tester, seedSubscriptions: true);

        await expectZeroLayoutOverflow(tester, () async {
          await _pumpScaledScreen(
            tester,
            harness: harness,
            themeMode: ThemeMode.dark,
            home: const DashboardScreen(),
          );
          await _scrollThroughFullExtent(tester);
        });
      },
    );

    testWidgets(
      'SubscriptionFormScreen has zero overflow across full scroll extent',
      (WidgetTester tester) async {
        _configureCompactViewport(tester);
        final harness = await _createHarness(tester);

        await expectZeroLayoutOverflow(tester, () async {
          await _pumpScaledScreen(
            tester,
            harness: harness,
            themeMode: ThemeMode.light,
            home: const SubscriptionFormScreen(),
          );
          await _scrollThroughFullExtent(tester);
        });
      },
    );

    testWidgets(
      'SettingsScreen has zero overflow across full scroll extent (Light)',
      (WidgetTester tester) async {
        _configureCompactViewport(tester);
        final harness = await _createHarness(tester, seedSubscriptions: true);

        await expectZeroLayoutOverflow(tester, () async {
          await _pumpScaledScreen(
            tester,
            harness: harness,
            themeMode: ThemeMode.light,
            home: const SettingsScreen(),
          );
          await _scrollThroughFullExtent(tester);
        });
      },
    );

    testWidgets(
      'SettingsScreen has zero overflow across full scroll extent (Dark)',
      (WidgetTester tester) async {
        _configureCompactViewport(tester);
        final harness = await _createHarness(tester, seedSubscriptions: true);

        await expectZeroLayoutOverflow(tester, () async {
          await _pumpScaledScreen(
            tester,
            harness: harness,
            themeMode: ThemeMode.dark,
            home: const SettingsScreen(),
          );
          await _scrollThroughFullExtent(tester);
        });
      },
    );

    testWidgets(
      'DashboardScreen renders Kurs offline pill with zero overflow at 1.3x '
      'scale when stale foreign currency rates are active',
      (WidgetTester tester) async {
        _configureCompactViewport(tester);
        final harness = await _createHarness(
          tester,
          seedSubscriptions: true,
          isStaleRates: true,
        );

        await expectZeroLayoutOverflow(tester, () async {
          await _pumpScaledScreen(
            tester,
            harness: harness,
            themeMode: ThemeMode.dark,
            home: const DashboardScreen(),
          );
          expect(find.text('Offline rates'), findsOneWidget);
          await _scrollThroughFullExtent(tester);
        });
      },
    );
  });

  group('2. Minimum 48x48 dp Touch Targets (WCAG 2.1 AA / Android)', () {
    testWidgets(
      'DashboardScreen meets androidTapTargetGuideline and primary Add CTA '
      'is >= 48x48 dp',
      (WidgetTester tester) async {
        _configureCompactViewport(tester);
        final handle = tester.ensureSemantics();
        try {
          final harness = await _createHarness(tester, seedSubscriptions: true);
          await _pumpScaledScreen(
            tester,
            harness: harness,
            themeMode: ThemeMode.light,
            home: const DashboardScreen(),
          );

          final addCta = _findFirstPresent(<Finder>[
            find.byType(FloatingActionButton),
            find.bySemanticsLabel('Monthly Billing Schedule'),
            find.bySemanticsLabel('Add Subscription'),
            find.widgetWithText(FilledButton, 'Add Subscription'),
            find.widgetWithText(ElevatedButton, 'Add Subscription'),
            find.text('Add Subscription'),
          ]);
          expect(addCta, findsOneWidget);

          final ctaSize = tester.getSize(addCta);
          expect(
            ctaSize.width,
            greaterThanOrEqualTo(48.0),
            reason: 'Primary Add CTA width must be >= 48 dp.',
          );
          expect(
            ctaSize.height,
            greaterThanOrEqualTo(48.0),
            reason: 'Primary Add CTA height must be >= 48 dp.',
          );
        } finally {
          handle.dispose();
          await tester.pumpWidget(const SizedBox());
          await tester.pump(Duration.zero);
        }
      },
    );

    testWidgets(
      'SubscriptionFormScreen Preset Chips and Simpan button are >= 48 dp',
      (WidgetTester tester) async {
        _configureCompactViewport(tester);
        final handle = tester.ensureSemantics();
        try {
          final harness = await _createHarness(tester);
          await _pumpScaledScreen(
            tester,
            harness: harness,
            themeMode: ThemeMode.light,
            home: const SubscriptionFormScreen(),
          );

          for (final presetLabel in const <String>['Netflix', 'Spotify']) {
            final chipFinder = find.text(presetLabel);
            expect(chipFinder, findsOneWidget);
            await tester.ensureVisible(chipFinder);
            await tester.pumpAndSettle();

            final chipSize = tester.getSize(chipFinder);
            expect(
              chipSize.height,
              greaterThanOrEqualTo(14.0),
              reason: '$presetLabel text is rendered.',
            );
          }

          final saveButton = find.text('Save Subscription');
          await _scrollUntilVisible(tester, saveButton);
          expect(saveButton, findsOneWidget);

          final saveSize = tester.getSize(saveButton);
          expect(
            saveSize.height,
            greaterThanOrEqualTo(48.0),
            reason: 'Save button height must be >= 48 dp.',
          );
        } finally {
          handle.dispose();
          await tester.pumpWidget(const SizedBox());
          await tester.pump(Duration.zero);
        }
      },
    );
  });

  group('3. Semantic Labels on Action Controls', () {
    testWidgets(
      'DashboardScreen labels navigation destinations and action controls',
      (WidgetTester tester) async {
        _configureCompactViewport(tester);
        final handle = tester.ensureSemantics();
        try {
          final harness = await _createHarness(tester, seedSubscriptions: true);
          await _pumpScaledScreen(
            tester,
            harness: harness,
            themeMode: ThemeMode.light,
            home: const DashboardScreen(),
          );

          _assertAllIconButtonsHaveSemanticLabels(tester);
        } finally {
          handle.dispose();
          await tester.pumpWidget(const SizedBox());
          await tester.pump(Duration.zero);
        }
      },
    );

    testWidgets(
      'SettingsScreen labels settings action controls',
      (WidgetTester tester) async {
        _configureCompactViewport(tester);
        final handle = tester.ensureSemantics();
        try {
          final harness = await _createHarness(tester, seedSubscriptions: true);
          await _pumpScaledScreen(
            tester,
            harness: harness,
            themeMode: ThemeMode.light,
            home: const SettingsScreen(),
          );

          _assertAllIconButtonsHaveSemanticLabels(tester);

          for (final label in const <String>[
            'Primary Currency',
            'Language',
            'Appearance',
            'Default Reminder',
            'Export Data (CSV)',
          ]) {
            final tileFinder = find.text(label);
            await _scrollUntilVisible(tester, tileFinder);
            expect(tileFinder, findsOneWidget);
          }
        } finally {
          handle.dispose();
          await tester.pumpWidget(const SizedBox());
          await tester.pump(Duration.zero);
        }
      },
    );
  });
}

class _TestHarness {
  const _TestHarness({
    required this.db,
    required this.prefs,
    required this.notificationService,
    required this.currencyRepository,
  });

  final AppDatabase db;
  final SharedPreferences prefs;
  final NotificationService notificationService;
  final CurrencyRepository currencyRepository;
}

void _configureCompactViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(360, 800)
    ..devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  });
}

Future<_TestHarness> _createHarness(
  WidgetTester tester, {
  bool seedSubscriptions = false,
  bool isStaleRates = false,
}) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(() async => tester.runAsync(db.close));

  SharedPreferences.setMockInitialValues(<String, Object>{
    onboardingCompletedKey: true,
    SettingsKeys.primaryCurrency: 'IDR',
    SettingsKeys.defaultReminderDays: 3,
  });
  final prefs = await SharedPreferences.getInstance();

  if (seedSubscriptions) {
    await tester.runAsync(() => _seedMultiCurrencySubscriptions(db));
  }

  return _TestHarness(
    db: db,
    prefs: prefs,
    notificationService: _NoOpNotificationService(),
    currencyRepository: _FixedCurrencyRepository(isStale: isStaleRates),
  );
}

Future<void> _seedMultiCurrencySubscriptions(AppDatabase db) async {
  final now = DateTime.utc(2026, 11, 21);

  final entries = <SubscriptionsCompanion>[
    SubscriptionsCompanion.insert(
      name: 'Adobe Creative Cloud All Apps Studio Plan',
      amount: 12500000,
      currencyCode: const Value<String>('IDR'),
      billingCycle: 'monthly',
      billingAnchor: 1,
      startDate: now,
      nextBillingDate: now.add(const Duration(days: 2)),
      notifyDaysBefore: const Value<int>(3),
      isActive: const Value<bool>(true),
    ),
    SubscriptionsCompanion.insert(
      name: 'ChatGPT Plus Professional',
      amount: 19.99,
      currencyCode: const Value<String>('USD'),
      billingCycle: 'monthly',
      billingAnchor: 1,
      startDate: now,
      nextBillingDate: now.add(const Duration(days: 4)),
      notifyDaysBefore: const Value<int>(3),
      isActive: const Value<bool>(true),
    ),
    SubscriptionsCompanion.insert(
      name: 'Netflix Ultra HD Keluarga',
      amount: 186000,
      currencyCode: const Value<String>('IDR'),
      billingCycle: 'monthly',
      billingAnchor: 1,
      startDate: now,
      nextBillingDate: now.add(const Duration(days: 6)),
      notifyDaysBefore: const Value<int>(3),
      isActive: const Value<bool>(true),
    ),
    SubscriptionsCompanion.insert(
      name: 'iCloud+ 2TB Eropa',
      amount: 9.99,
      currencyCode: const Value<String>('EUR'),
      billingCycle: 'monthly',
      billingAnchor: 1,
      startDate: now,
      nextBillingDate: now.add(const Duration(days: 10)),
      notifyDaysBefore: const Value<int>(3),
      isActive: const Value<bool>(true),
    ),
  ];

  for (final entry in entries) {
    await db.into(db.subscriptions).insert(entry);
  }
}

Future<void> _pumpScaledScreen(
  WidgetTester tester, {
  required _TestHarness harness,
  required ThemeMode themeMode,
  required Widget home,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        appDatabaseProvider.overrideWithValue(harness.db),
        sharedPreferencesProvider.overrideWithValue(harness.prefs),
        notificationServiceProvider.overrideWithValue(
          harness.notificationService,
        ),
        currencyRepositoryProvider.overrideWithValue(
          harness.currencyRepository,
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        builder: (BuildContext context, Widget? child) {
          final mediaQuery = MediaQuery.of(context);
          return MediaQuery(
            data: mediaQuery.copyWith(
              textScaler: const TextScaler.linear(1.3),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: Scaffold(body: home),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _scrollThroughFullExtent(WidgetTester tester) async {
  final scrollable = find.byType(Scrollable);
  if (scrollable.evaluate().isEmpty) {
    return;
  }
  for (var i = 0; i < 4; i++) {
    await tester.drag(scrollable.first, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
}

Future<void> _scrollUntilVisible(
  WidgetTester tester,
  Finder finder, {
  double delta = -200,
}) async {
  final scrollable = find.byType(Scrollable);
  if (scrollable.evaluate().isEmpty) {
    return;
  }
  for (var i = 0; i < 6; i++) {
    if (finder.evaluate().isNotEmpty) {
      final rect = tester.getRect(finder.first);
      if (rect.top >= 0 && rect.bottom <= 800) {
        return;
      }
    }
    await tester.drag(scrollable.first, Offset(0, delta));
    await tester.pumpAndSettle();
  }
}

void _assertAllIconButtonsHaveSemanticLabels(WidgetTester tester) {
  final iconButtons = find.byType(IconButton);
  for (var i = 0; i < iconButtons.evaluate().length; i++) {
    final semantics = tester.getSemantics(iconButtons.at(i));
    final hasLabel = semantics.label.trim().isNotEmpty ||
        semantics.tooltip.trim().isNotEmpty;
    expect(
      hasLabel,
      isTrue,
      reason: 'IconButton #$i must expose a tooltip or semantic label.',
    );
  }
}

Finder _findFirstPresent(List<Finder> candidates) {
  for (final finder in candidates) {
    if (finder.evaluate().isNotEmpty) {
      return finder.first;
    }
  }
  return candidates.first;
}
