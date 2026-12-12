import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:subwise/core/theme/app_theme.dart';
import 'package:subwise/features/dashboard/domain/models/dashboard_view_state.dart';
import 'package:subwise/features/dashboard/presentation/widgets/hero_burn_card.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en_US');
    await initializeDateFormatting('id_ID');
  });

  DashboardViewState buildSampleState({bool isStaleRates = false}) {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day).add(
      const Duration(days: 1),
    );
    return DashboardViewState(
      totalMonthlyBurn: 250000,
      totalYearlyBurn: 3000000,
      activeCount: 3,
      isStaleRates: isStaleRates,
      hasForeignCurrency: isStaleRates,
      categoryBreakdowns: const <CategorySpendItem>[],
      upcomingBills: <Subscription>[
        Subscription(
          id: 1,
          name: 'Netflix Premium',
          amount: 186000,
          billingCycle: BillingCycle.monthly,
          billingAnchor: tomorrow.day,
          startDate: DateTime(2026),
          nextBillingDate: tomorrow,
        ),
      ],
    );
  }

  Future<void> pumpHeroCard(
    WidgetTester tester, {
    required ThemeMode themeMode,
    required DashboardViewState state,
    double textScale = 1.0,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        builder: (BuildContext context, Widget? child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(textScaler: TextScaler.linear(textScale)),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: HeroBurnCard(state: state),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('HeroBurnCard interactive period toggle', () {
    testWidgets(
      'displays monthly total by default and switches smoothly between Bln '
      'and Thn',
      (WidgetTester tester) async {
        final state = buildSampleState();
        await pumpHeroCard(
          tester,
          themeMode: ThemeMode.light,
          state: state,
        );

        // Default monthly mode
        expect(find.text("This Month's Spend"), findsOneWidget);
        expect(find.textContaining('250.000'), findsOneWidget);
        expect(find.text('Est. Rp 3.000.000/yr'), findsOneWidget);
        expect(find.text('3 active subscriptions'), findsOneWidget);

        // Switch to yearly ('Yr')
        await tester.tap(find.text('Yr'));
        await tester.pumpAndSettle();

        expect(find.text('Yearly Estimate'), findsOneWidget);
        expect(find.text('Rp 3.000.000'), findsOneWidget);
        expect(find.text('Avg Rp 250.000/mo'), findsOneWidget);

        // Switch back to monthly ('Mo')
        await tester.tap(find.text('Mo'));
        await tester.pumpAndSettle();

        expect(find.text("This Month's Spend"), findsOneWidget);
        expect(find.text('Est. Rp 3.000.000/yr'), findsOneWidget);
      },
    );

    for (final mode in const <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        'renders cleanly with zero overflow on 360x800 @ 1.3x text scaling '
        '(${mode.name} mode, stale offline pill, Thn active)',
        (WidgetTester tester) async {
          tester.view
            ..physicalSize = const Size(360, 800)
            ..devicePixelRatio = 1.0;
          addTearDown(() {
            tester.view
              ..resetPhysicalSize()
              ..resetDevicePixelRatio();
          });

          final overflows = <FlutterErrorDetails>[];
          final prevOnError = FlutterError.onError;
          FlutterError.onError = (FlutterErrorDetails details) {
            if (details.toString().contains('overflowed') ||
                details.toString().contains('RenderFlex')) {
              overflows.add(details);
            } else {
              prevOnError?.call(details);
            }
          };
          addTearDown(() => FlutterError.onError = prevOnError);

          await pumpHeroCard(
            tester,
            themeMode: mode,
            state: buildSampleState(isStaleRates: true),
            textScale: 1.3,
          );

          expect(find.text('Offline rates'), findsOneWidget);
          await tester.tap(find.text('Yr'));
          await tester.pumpAndSettle();

          expect(find.text('Yearly Estimate'), findsOneWidget);
          expect(overflows, isEmpty);
        },
      );
    }
  });
}
