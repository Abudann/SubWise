import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subwise/core/theme/app_theme.dart';
import 'package:subwise/features/category/domain/entities/category.dart';
import 'package:subwise/features/category/presentation/providers/category_providers.dart';
import 'package:subwise/features/currency/presentation/providers/currency_providers.dart';
import 'package:subwise/features/dashboard/domain/models/dashboard_view_state.dart';
import 'package:subwise/features/dashboard/presentation/widgets/billing_calendar_sheet.dart';
import 'package:subwise/features/dashboard/presentation/widgets/category_spend_bar.dart';
import 'package:subwise/features/dashboard/presentation/widgets/export_csv_sheet.dart';
import 'package:subwise/features/dashboard/presentation/widgets/reminder_overview_sheet.dart';
import 'package:subwise/features/dashboard/presentation/widgets/savings_simulator_sheet.dart';
import 'package:subwise/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';
import 'package:subwise/features/subscription/presentation/screens/subscription_list_screen.dart';
import 'package:subwise/shared/widgets/expressive_shapes.dart';
import 'package:subwise/shared/widgets/wavy_progress_bar.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en_US');
    await initializeDateFormatting('id_ID');
  });
  testWidgets(
    'WavyProgressBar renders across boundary values and reduced motion',
    (tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: <Widget>[
                    WavyProgressBar(value: -0.2, color: Color(0xFF2F4A3A)),
                    WavyProgressBar(value: 0, color: Color(0xFF2F4A3A)),
                    WavyProgressBar(value: 0.62, color: Color(0xFFA14A58)),
                    WavyProgressBar(value: 1, color: Color(0xFF3C5A78)),
                    WavyProgressBar(value: 1.5, color: Color(0xFFE06844)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(WavyProgressBar), findsNWidgets(5));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ExpressiveShapeBadge renders all four organic silhouettes cleanly',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                ExpressiveShapeBadge(
                  shape: ExpressiveShapeKind.squircle,
                  backgroundColor: Color(0xFF2F4A3A),
                  child: Icon(LucideIcons.plus),
                ),
                ExpressiveShapeBadge(
                  shape: ExpressiveShapeKind.circle,
                  backgroundColor: Color(0xFFD8EBC3),
                  child: Icon(LucideIcons.tag),
                ),
                ExpressiveShapeBadge(
                  shape: ExpressiveShapeKind.leaf,
                  backgroundColor: Color(0xFFDCEBF0),
                  child: Icon(LucideIcons.refreshCw),
                ),
                ExpressiveShapeBadge(
                  shape: ExpressiveShapeKind.scallop,
                  backgroundColor: Color(0xFFFDEEE8),
                  child: Icon(LucideIcons.download),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(ExpressiveShapeBadge), findsNWidgets(4));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'SubscriptionListScreen displays Lucide category icon filter chips '
    'and filters subscriptions on tap',
    (tester) async {
      const streamingCat = Category(
        id: 1,
        name: 'Streaming',
        iconName: 'play_circle',
        colorHex: '#A14A58',
      );
      const workCat = Category(
        id: 2,
        name: 'Produktivitas',
        iconName: 'work',
        colorHex: '#3C5A78',
      );

      final now = DateTime.now();
      final subs = <Subscription>[
        Subscription(
          id: 10,
          name: 'Netflix Standard',
          brandKey: 'netflix',
          amount: 120000,
          billingCycle: BillingCycle.monthly,
          billingAnchor: 10,
          startDate: now,
          nextBillingDate: now.add(const Duration(days: 5)),
          categoryId: 1,
          categoryName: 'Streaming',
          categoryIcon: 'play_circle',
          categoryColor: '#A14A58',
        ),
        Subscription(
          id: 11,
          name: 'GitHub Pro',
          brandKey: 'github',
          amount: 10,
          currencyCode: 'USD',
          billingCycle: BillingCycle.monthly,
          billingAnchor: 12,
          startDate: now,
          nextBillingDate: now.add(const Duration(days: 7)),
          categoryId: 2,
          categoryName: 'Produktivitas',
          categoryIcon: 'work',
          categoryColor: '#3C5A78',
        ),
      ];

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            sharedPreferencesProvider.overrideWithValue(prefs),
            subscriptionsStreamProvider.overrideWith(
              (ref) => Stream<List<Subscription>>.value(subs),
            ),
            categoriesStreamProvider.overrideWith(
              (ref) => Stream<List<Category>>.value(
                const <Category>[streamingCat, workCat],
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const SubscriptionListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Filter chips use crisp Lucide icons per category (not plain dots).
      expect(find.byIcon(LucideIcons.play), findsOneWidget);
      expect(find.byIcon(LucideIcons.briefcase), findsOneWidget);
      expect(find.text('Netflix Standard'), findsOneWidget);
      expect(find.text('GitHub Pro'), findsOneWidget);

      // Tap Streaming filter chip -> only Netflix remains visible.
      await tester.tap(find.text('Streaming'));
      await tester.pumpAndSettle();

      expect(find.text('Netflix Standard'), findsOneWidget);
      expect(find.text('GitHub Pro'), findsNothing);

      // Tap All chip -> both return.
      await tester.tap(find.text('All (2)'));
      await tester.pumpAndSettle();

      expect(find.text('Netflix Standard'), findsOneWidget);
      expect(find.text('GitHub Pro'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('billingScheduleForMonth computes monthly, weekly, and yearly bills',
      () {
    final subs = <Subscription>[
      Subscription(
        id: 1,
        name: 'Netflix',
        amount: 186000,
        billingCycle: BillingCycle.monthly,
        billingAnchor: 31,
        startDate: DateTime(2026, 1, 31),
        nextBillingDate: DateTime(2026, 2, 28),
      ),
      Subscription(
        id: 2,
        name: 'Domain Tahunan',
        amount: 240000,
        billingCycle: BillingCycle.yearly,
        billingAnchor: 15,
        startDate: DateTime(2026, 2, 15),
        nextBillingDate: DateTime(2026, 2, 15),
      ),
      Subscription(
        id: 3,
        name: 'Paused Item',
        amount: 50000,
        billingCycle: BillingCycle.monthly,
        billingAnchor: 10,
        startDate: DateTime(2026, 1, 10),
        nextBillingDate: DateTime(2026, 2, 10),
        isActive: false,
      ),
    ];

    final febSchedule = billingScheduleForMonth(subs, year: 2026, month: 2);
    // Anchor 31 clamps cleanly to Feb 28 in non-leap year 2026.
    expect(febSchedule[28]?.map((s) => s.name), <String>['Netflix']);
    expect(febSchedule[15]?.map((s) => s.name), <String>['Domain Tahunan']);
    // Inactive subscriptions are excluded.
    expect(febSchedule[10], isNull);
  });

  testWidgets(
    'BillingCalendarSheet, SavingsSimulatorSheet, and ReminderOverviewSheet '
    'render cleanly without overflow',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final subs = <Subscription>[
        Subscription(
          id: 1,
          name: 'Netflix',
          brandKey: 'netflix',
          amount: 186000,
          billingCycle: BillingCycle.monthly,
          billingAnchor: now.day,
          startDate: now,
          nextBillingDate: now,
        ),
        Subscription(
          id: 2,
          name: 'Google Pro',
          amount: 77000,
          billingCycle: BillingCycle.monthly,
          billingAnchor: now.day,
          startDate: now,
          nextBillingDate: now,
        ),
      ];

      final overrides = <Override>[
        sharedPreferencesProvider.overrideWithValue(prefs),
        exchangeRatesMapProvider.overrideWithValue(
          const <String, double>{'IDR': 1.0, 'USD': 16000.0},
        ),
        subscriptionsStreamProvider.overrideWith(
          (ref) => Stream<List<Subscription>>.value(subs),
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: BillingCalendarSheet()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Billing Schedule'), findsOneWidget);
      expect(find.text('Netflix'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: SavingsSimulatorSheet()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Savings Simulator'), findsOneWidget);
      await tester.tap(find.text('Netflix'));
      await tester.pumpAndSettle();
      expect(find.text('Pause 1 Subscription'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: ReminderOverviewSheet()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bill Reminders'), findsOneWidget);
      expect(find.text('3d'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: ExportCsvSheet()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Share CSV File'), findsOneWidget);
      expect(find.text('Save to Device'), findsOneWidget);
      expect(find.text('Copy CSV Text'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'WavyProgressBar flows continuously without error when animateWave enabled',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: WavyProgressBar(
                  value: 0.8,
                  color: Color(0xFF2F4A3A),
                  forceAnimateInTests: true,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 950));
      expect(find.byType(WavyProgressBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'CategorySpendBar renders interactive Botanical Donut with slice % pills '
    'and toggles focus on tap',
    (tester) async {
      const items = <CategorySpendItem>[
        CategorySpendItem(
          categoryId: '1',
          name: 'Streaming',
          colorHex: '#A14A58',
          monthlyAmount: 186000,
          percentage: 71,
          iconName: 'play_circle',
          subscriptionCount: 1,
        ),
        CategorySpendItem(
          categoryId: '2',
          name: 'Produktivitas',
          colorHex: '#3C5A78',
          monthlyAmount: 77000,
          percentage: 29,
          iconName: 'work',
          subscriptionCount: 1,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: CategorySpendBar(items: items),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Both percentages appear on the chart pills and legend rows.
      expect(find.text('71%'), findsNWidgets(2));
      expect(find.text('29%'), findsNWidgets(2));
      expect(find.text('2 categories'), findsOneWidget);
      expect(
        find.text('Tap a slice or category to focus'),
        findsOneWidget,
      );

      // Tap Productivity -> focuses slice and swaps center readout.
      await tester.tap(find.text('Productivity'));
      await tester.pumpAndSettle();
      expect(
        find.text('Tap again to view overall total'),
        findsOneWidget,
      );

      // Tap again -> returns to overall view.
      await tester.tap(find.text('Productivity').last);
      await tester.pumpAndSettle();
      expect(find.text('2 categories'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
