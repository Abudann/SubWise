import 'dart:convert';
import 'dart:ffi' show DynamicLibrary;
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:share_plus/share_plus.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/open.dart';
import 'package:subwise/app.dart';
import 'package:subwise/core/database/app_database.dart';
import 'package:subwise/core/database/database_provider.dart';
import 'package:subwise/core/errors/failures.dart';
import 'package:subwise/features/currency/domain/repositories/currency_repository.dart';
import 'package:subwise/features/currency/presentation/providers/currency_providers.dart';
import 'package:subwise/features/dashboard/presentation/widgets/category_spend_bar.dart';
import 'package:subwise/features/dashboard/presentation/widgets/hero_burn_card.dart';
import 'package:subwise/features/notification/data/services/notification_service.dart';
import 'package:subwise/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:subwise/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/settings/presentation/screens/settings_screen.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/presentation/screens/subscription_detail_screen.dart';
import 'package:subwise/features/subscription/presentation/screens/subscription_form_screen.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.tempPath);
  final String tempPath;

  @override
  Future<String?> getTemporaryPath() async => tempPath;

  @override
  Future<String?> getApplicationSupportPath() async => tempPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => tempPath;
}

class _FakeSharePlatform extends SharePlatform {
  final List<String> capturedSharedPaths = <String>[];

  @override
  Future<ShareResult> share(ShareParams params) async {
    if (params.files != null) {
      for (final f in params.files!) {
        capturedSharedPaths.add(f.path);
      }
    }
    return const ShareResult('success', ShareResultStatus.success);
  }
}

/// Deterministic in-memory fake for [NotificationService].
class FakeNotificationService implements NotificationService {
  FakeNotificationService({this.permissionGranted = true});

  final List<int> scheduledIds = <int>[];
  final List<int> canceledIds = <int>[];
  bool permissionGranted;
  bool initialized = false;

  @override
  Future<void> initialize({
    required void Function(String route) onRouteSelected,
  }) async {
    initialized = true;
  }

  @override
  Future<String?> getInitialNotificationRoute() async => null;

  @override
  Future<bool> hasPermission() async => permissionGranted;

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> scheduleSubscriptionReminder(Subscription subscription) async {
    if (subscription.id != null) {
      scheduledIds.add(subscription.id!);
    }
  }

  @override
  Future<void> cancelReminder(int subscriptionId) async {
    canceledIds.add(subscriptionId);
  }

  @override
  Future<void> cancelAll() async {
    canceledIds.addAll(scheduledIds);
  }

  @override
  Future<void> rescheduleAll(List<Subscription> subscriptions) async {
    for (final sub in subscriptions) {
      if (sub.isActive && sub.id != null) {
        scheduledIds.add(sub.id!);
      }
    }
  }
}

/// Deterministic offline fake for [CurrencyRepository].
class FakeCurrencyRepository implements CurrencyRepository {
  FakeCurrencyRepository();

  static final ExchangeRatesResult fixedRates = ExchangeRatesResult(
    ratesToTarget: const <String, double>{
      'IDR': 1,
      'USD': 16000,
      'EUR': 17500,
    },
    lastUpdatedAt: DateTime.utc(2026, 11, 21),
    isStale: false,
  );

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
    return Right<Failure, ExchangeRatesResult>(fixedRates);
  }

  @override
  Future<Either<Failure, ExchangeRatesResult>> forceRefreshRates({
    required String targetCurrency,
    required Set<String> sourceCurrencies,
  }) async {
    return Right<Failure, ExchangeRatesResult>(fixedRates);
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

  testWidgets(
    'Complete offline E2E journey: Onboarding -> Empty Dashboard -> '
    'Netflix Preset -> Populated Dashboard -> Pause -> Settings & CSV Export',
    (WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(412, 915)
        ..devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view
          ..resetPhysicalSize()
          ..resetDevicePixelRatio();
      });

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(() async => tester.runAsync(db.close));

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      final fakeNotificationService = FakeNotificationService();
      final fakeCurrencyRepository = FakeCurrencyRepository();

      final tempDir = Directory.systemTemp.createTempSync('subwise_e2e_');
      addTearDown(() {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });

      final fakeShare = _FakeSharePlatform();
      final oldSharePlatform = SharePlatform.instance;
      SharePlatform.instance = fakeShare;

      final oldPathProvider = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);

      addTearDown(() {
        SharePlatform.instance = oldSharePlatform;
        PathProviderPlatform.instance = oldPathProvider;
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(prefs),
            notificationServiceProvider.overrideWithValue(
              fakeNotificationService,
            ),
            currencyRepositoryProvider.overrideWithValue(
              fakeCurrencyRepository,
            ),
            sharePlusProvider.overrideWithValue(
              SharePlus.custom(fakeShare),
            ),
          ],
          child: const SubWiseApp(),
        ),
      );
      await tester.pumpAndSettle();

      // -----------------------------------------------------------------------
      // STEP A: First Launch Onboarding (3 Slides)
      // -----------------------------------------------------------------------
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(prefs.getBool(onboardingCompletedKey) ?? false, isFalse);

      // Slide 1 -> Slide 2 (starts in English by default)
      final nextButton = find.text('Continue');
      expect(nextButton, findsOneWidget);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      // Slide 2 -> Slide 3
      expect(nextButton, findsOneWidget);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      // Slide 3 CTA ('Get Started')
      final finishCta = find.text('Get Started');
      expect(finishCta, findsOneWidget);
      await tester.tap(finishCta);
      await tester.pumpAndSettle();

      expect(prefs.getBool(onboardingCompletedKey), isTrue);
      expect(find.byType(OnboardingScreen), findsNothing);

      // -----------------------------------------------------------------------
      // STEP B: Dashboard Editorial Empty State
      // -----------------------------------------------------------------------
      expect(find.text('Your ledger is empty'), findsOneWidget);
      expect(
        find.textContaining('Add recurring bills like streaming'),
        findsOneWidget,
      );

      final emptyStateAddCta = find.text('Add Subscription');
      expect(emptyStateAddCta, findsOneWidget);

      // -----------------------------------------------------------------------
      // STEP C: Quick-Add Preset Chip (Netflix Rp 186.000)
      // -----------------------------------------------------------------------
      await tester.tap(emptyStateAddCta);
      await tester.pumpAndSettle();

      expect(find.byType(SubscriptionFormScreen), findsOneWidget);

      // Tap Netflix preset chip
      final netflixChip = find.text('Netflix');
      expect(netflixChip, findsOneWidget);
      await tester.ensureVisible(netflixChip);
      await tester.tap(netflixChip);
      await tester.pumpAndSettle();

      // Verify name & nominal populated
      expect(find.widgetWithText(TextFormField, 'Netflix'), findsOneWidget);

      final saveButton = find.text('Save Subscription');
      expect(saveButton, findsOneWidget);
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(
        fakeNotificationService.scheduledIds,
        isNotEmpty,
        reason: 'Saving an active subscription must schedule a reminder.',
      );
      final netflixSubscriptionId = fakeNotificationService.scheduledIds.last;

      // -----------------------------------------------------------------------
      // STEP D: Populated Dashboard Verification
      // -----------------------------------------------------------------------
      expect(find.byType(SubscriptionFormScreen), findsNothing);
      expect(find.byType(HeroBurnCard), findsOneWidget);

      expect(
        find.descendant(
          of: find.byType(HeroBurnCard),
          matching: find.textContaining('186.000'),
        ),
        findsOneWidget,
      );
      expect(find.byType(CategorySpendBar), findsOneWidget);
      expect(find.textContaining('Coming Up'), findsOneWidget);

      final netflixDashboardTile = find.text('Netflix').first;
      await tester.ensureVisible(netflixDashboardTile);
      expect(netflixDashboardTile, findsOneWidget);

      // -----------------------------------------------------------------------
      // STEP E: Detail Screen & Pause Toggle -> Dashboard Returns to 0
      // -----------------------------------------------------------------------
      await tester.tap(netflixDashboardTile);
      await tester.pumpAndSettle();

      expect(find.byType(SubscriptionDetailScreen), findsOneWidget);
      expect(find.text('Netflix'), findsWidgets);
      expect(find.textContaining('186.000'), findsWidgets);

      // Toggle Active Switch -> Pause
      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);
      await tester.ensureVisible(switchFinder);
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(
        fakeNotificationService.canceledIds,
        contains(netflixSubscriptionId),
        reason: 'Pausing a subscription must cancel its scheduled reminder.',
      );

      // Navigate back to Dashboard
      final backButton = find.byType(BackButton);
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.byType(SubscriptionDetailScreen), findsNothing);
      expect(find.text('Your ledger is empty'), findsOneWidget);
      expect(find.byType(HeroBurnCard), findsNothing);

      // -----------------------------------------------------------------------
      // STEP F: Settings Preferences & RFC 4180 CSV Export Verification
      // -----------------------------------------------------------------------
      // Tap NavigationBar destination ('Settings')
      final settingsNav = find.text('Settings');
      expect(settingsNav, findsOneWidget);
      await tester.tap(settingsNav);
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(SettingsScreen)),
      );

      // Change Appearance -> Dark
      final darkChoice = find.text('Dark');
      if (darkChoice.evaluate().isNotEmpty) {
        await tester.tap(darkChoice);
        await tester.pumpAndSettle();
        expect(container.read(themeModeProvider), ThemeMode.dark);
      }

      // Change Default Reminder -> 5d
      final reminderTile = find.text('Default Reminder');
      expect(reminderTile, findsOneWidget);
      await tester.tap(reminderTile);
      await tester.pumpAndSettle();

      final h5Choice = find.text('5d');
      expect(h5Choice, findsOneWidget);
      await tester.tap(h5Choice);
      await tester.pumpAndSettle();
      expect(container.read(defaultReminderDaysProvider), 5);

      // Trigger RFC 4180 CSV Export
      final exportCsvTile = find.text('Export Data (CSV)');
      await tester.scrollUntilVisible(
        exportCsvTile,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(exportCsvTile, findsOneWidget);
      await tester.tap(exportCsvTile);
      await tester.pumpAndSettle();

      // Read exported file from tempDir
      final csvFiles = tempDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.csv'))
          .toList();

      expect(
        csvFiles.isNotEmpty || fakeShare.capturedSharedPaths.isNotEmpty,
        isTrue,
        reason: 'CSV file must be created during export.',
      );

      final exportedFile = csvFiles.isNotEmpty
          ? csvFiles.first
          : File(fakeShare.capturedSharedPaths.last);

      final bytes = exportedFile.readAsBytesSync();

      // Verify UTF-8 BOM (\xEF\xBB\xBF)
      expect(
        bytes.length >= 3 &&
            bytes[0] == 0xEF &&
            bytes[1] == 0xBB &&
            bytes[2] == 0xBF,
        isTrue,
        reason: r'Exported CSV must begin with UTF-8 BOM (\xEF\xBB\xBF).',
      );

      final normalizedCsv = utf8.decode(bytes.sublist(3)).trimRight();
      final lines = normalizedCsv.split(RegExp(r'\r?\n'));
      expect(lines.length, greaterThanOrEqualTo(2));

      // Header row check
      expect(
        lines.first,
        startsWith('ID,Name,Amount,Currency,Billing Cycle,'),
      );

      // Data row check (Netflix)
      final netflixRow = lines.skip(1).firstWhere(
        (String row) => row.contains('Netflix'),
        orElse: () => '',
      );
      expect(
        netflixRow,
        isNotEmpty,
        reason: 'Exported CSV must contain the Netflix subscription row.',
      );
      expect(netflixRow, contains('186000.00'));
      expect(netflixRow, contains('IDR'));
      expect(netflixRow, contains('Paused'));

      // Cleanly unmount ProviderScope and flush Drift stream closure timer
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
    },
  );
}
