import 'package:flutter_test/flutter_test.dart';
import 'package:subwise/features/category/domain/entities/category.dart';
import 'package:subwise/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';

void main() {
  group('computeDashboardViewState', () {
    const defaultCategories = <Category>[
      Category(
        id: 1,
        name: 'Streaming',
        iconName: 'play',
        colorHex: '#E50914',
      ),
      Category(
        id: 2,
        name: 'Produktivitas',
        iconName: 'work',
        colorHex: '#2563EB',
      ),
      Category(
        id: 3,
        name: 'Cloud & AI',
        iconName: 'cloud',
        colorHex: '#10B981',
      ),
      Category(
        id: 4,
        name: 'Utilitas',
        iconName: 'bolt',
        colorHex: '#F59E0B',
      ),
      Category(
        id: 5,
        name: 'Gaming',
        iconName: 'gamepad',
        colorHex: '#8B5CF6',
      ),
      Category(
        id: 6,
        name: 'Musik',
        iconName: 'music',
        colorHex: '#EC4899',
      ),
    ];

    test('returns empty view state when subscriptions list is empty', () {
      final state = computeDashboardViewState(
        activeSubscriptions: const <Subscription>[],
        categories: defaultCategories,
      );

      expect(state.isEmpty, isTrue);
      expect(state.totalMonthlyBurn, equals(0.0));
      expect(state.totalYearlyBurn, equals(0.0));
      expect(state.activeCount, equals(0));
      expect(state.categoryBreakdowns, isEmpty);
      expect(state.upcomingBills, isEmpty);
      expect(state.nextImmediateBill, isNull);
    });

    test('ignores inactive subscriptions in calculations', () {
      final subscriptions = <Subscription>[
        Subscription(
          id: 1,
          name: 'Netflix',
          amount: 186000,
          billingCycle: BillingCycle.monthly,
          billingAnchor: 15,
          startDate: DateTime(2026),
          nextBillingDate: DateTime(2026, 11, 15),
          categoryId: 1,
          categoryName: 'Streaming',
        ),
        Subscription(
          id: 2,
          name: 'Old Spotify',
          amount: 54990,
          billingCycle: BillingCycle.monthly,
          billingAnchor: 1,
          startDate: DateTime(2025),
          nextBillingDate: DateTime(2026, 10),
          categoryId: 6,
          categoryName: 'Musik',
          isActive: false,
        ),
      ];

      final state = computeDashboardViewState(
        activeSubscriptions: subscriptions,
        categories: defaultCategories,
      );

      expect(state.activeCount, equals(1));
      expect(state.totalMonthlyBurn, equals(186000.0));
      expect(state.totalYearlyBurn, equals(186000.0 * 12));
      expect(state.upcomingBills.length, equals(1));
      expect(state.upcomingBills.first.name, equals('Netflix'));
    });

    test('accurately aggregates monthly and yearly burn for mixed cycles', () {
      final now = DateTime(2026, 11);
      final subscriptions = <Subscription>[
        Subscription(
          id: 1,
          name: 'Monthly Sub',
          amount: 100000,
          billingCycle: BillingCycle.monthly,
          billingAnchor: 1,
          startDate: now,
          nextBillingDate: now.add(const Duration(days: 5)),
          categoryId: 1,
        ),
        Subscription(
          id: 2,
          name: 'Yearly Sub',
          amount: 1200000,
          billingCycle: BillingCycle.yearly,
          billingAnchor: 1,
          startDate: now,
          nextBillingDate: now.add(const Duration(days: 10)),
          categoryId: 2,
        ),
      ];

      final state = computeDashboardViewState(
        activeSubscriptions: subscriptions,
        categories: defaultCategories,
      );

      // 100k + (1.2m / 12) = 200k monthly
      expect(state.totalMonthlyBurn, equals(200000.0));
      expect(state.totalYearlyBurn, equals(2400000.0));
      expect(state.activeCount, equals(2));
    });

    test(
      'groups overflow categories into Lainnya bucket when > 5 categories',
      () {
        final now = DateTime(2026, 11);
        final subscriptions = <Subscription>[
          Subscription(
            id: 1,
            name: 'Cat 1 Sub',
            amount: 60000,
            billingCycle: BillingCycle.monthly,
            billingAnchor: 1,
            startDate: now,
            nextBillingDate: now.add(const Duration(days: 1)),
            categoryId: 1,
          ),
          Subscription(
            id: 2,
            name: 'Cat 2 Sub',
            amount: 50000,
            billingCycle: BillingCycle.monthly,
            billingAnchor: 1,
            startDate: now,
            nextBillingDate: now.add(const Duration(days: 2)),
            categoryId: 2,
          ),
          Subscription(
            id: 3,
            name: 'Cat 3 Sub',
            amount: 40000,
            billingCycle: BillingCycle.monthly,
            billingAnchor: 1,
            startDate: now,
            nextBillingDate: now.add(const Duration(days: 3)),
            categoryId: 3,
          ),
          Subscription(
            id: 4,
            name: 'Cat 4 Sub',
            amount: 30000,
            billingCycle: BillingCycle.monthly,
            billingAnchor: 1,
            startDate: now,
            nextBillingDate: now.add(const Duration(days: 4)),
            categoryId: 4,
          ),
          Subscription(
            id: 5,
            name: 'Cat 5 Sub',
            amount: 20000,
            billingCycle: BillingCycle.monthly,
            billingAnchor: 1,
            startDate: now,
            nextBillingDate: now.add(const Duration(days: 5)),
            categoryId: 5,
          ),
          Subscription(
            id: 6,
            name: 'Cat 6 Sub',
            amount: 10000,
            billingCycle: BillingCycle.monthly,
            billingAnchor: 1,
            startDate: now,
            nextBillingDate: now.add(const Duration(days: 6)),
            categoryId: 6,
          ),
        ];

        final state = computeDashboardViewState(
          activeSubscriptions: subscriptions,
          categories: defaultCategories,
        );

        // 6 categories should result in top 5 + 1 "Lainnya" bucket = 6 items
        expect(state.categoryBreakdowns.length, equals(6));
        final lastItem = state.categoryBreakdowns.last;
        expect(lastItem.isOthersBucket, isTrue);
        expect(lastItem.name, equals('Lainnya'));
        expect(lastItem.monthlyAmount, equals(10000.0));
        // Total burn = 210,000. 10,000 / 210,000 * 100 = ~4.76%
        expect(lastItem.percentage, closeTo(4.76, 0.05));
      },
    );

    test('orders upcoming bills by nextBillingDate ascending up to 5', () {
      final now = DateTime(2026, 11);
      final subscriptions = List.generate(7, (index) {
        return Subscription(
          id: index + 1,
          name: 'Sub ${index + 1}',
          amount: 10000.0 * (index + 1),
          billingCycle: BillingCycle.monthly,
          billingAnchor: 1,
          startDate: now,
          nextBillingDate: now.add(Duration(days: 10 - index)),
        );
      });

      final state = computeDashboardViewState(
        activeSubscriptions: subscriptions,
        categories: defaultCategories,
      );

      expect(state.upcomingBills.length, equals(5));
      // Index 6 had 10 - 6 = 4 days, index 5 had 5 days, etc.
      expect(state.upcomingBills[0].name, equals('Sub 7'));
      expect(state.upcomingBills[1].name, equals('Sub 6'));
      expect(state.upcomingBills[2].name, equals('Sub 5'));
      expect(state.upcomingBills[3].name, equals('Sub 4'));
      expect(state.upcomingBills[4].name, equals('Sub 3'));
      expect(state.nextImmediateBill?.name, equals('Sub 7'));
    });

    test(
      'converts foreign currencies using provided rates and marks '
      'hasForeignCurrency',
      () {
        final now = DateTime(2026, 11);
        final subscriptions = <Subscription>[
          Subscription(
            id: 1,
            name: 'Claude Pro',
            amount: 20,
            currencyCode: 'USD',
            billingCycle: BillingCycle.monthly,
            billingAnchor: 1,
            startDate: now,
            nextBillingDate: now.add(const Duration(days: 5)),
            categoryId: 2,
          ),
          Subscription(
            id: 2,
            name: 'Netflix',
            amount: 100000,
            billingCycle: BillingCycle.monthly,
            billingAnchor: 1,
            startDate: now,
            nextBillingDate: now.add(const Duration(days: 6)),
            categoryId: 1,
          ),
        ];

        final state = computeDashboardViewState(
          activeSubscriptions: subscriptions,
          categories: defaultCategories,
          primaryCurrency: 'IDR',
          rates: const <String, double>{'IDR': 1, 'USD': 16000},
        );

        expect(state.hasForeignCurrency, isTrue);
        expect(state.hasUnconvertedCurrency, isFalse);
        expect(state.totalMonthlyBurn, equals(420000.0));
        expect(state.totalYearlyBurn, equals(5040000.0));
      },
    );

    test(
      'uses fallback EUR reference rates when rates map is empty on first '
      'offline launch instead of adding raw foreign amount',
      () {
        final now = DateTime(2026, 11);
        final subscriptions = <Subscription>[
          Subscription(
            id: 1,
            name: 'US Service',
            amount: 10,
            currencyCode: 'USD',
            billingCycle: BillingCycle.monthly,
            billingAnchor: 1,
            startDate: now,
            nextBillingDate: now.add(const Duration(days: 2)),
            categoryId: 2,
          ),
          Subscription(
            id: 2,
            name: 'Local Service',
            amount: 100000,
            billingCycle: BillingCycle.monthly,
            billingAnchor: 1,
            startDate: now,
            nextBillingDate: now.add(const Duration(days: 4)),
            categoryId: 1,
          ),
        ];

        final state = computeDashboardViewState(
          activeSubscriptions: subscriptions,
          categories: defaultCategories,
          primaryCurrency: 'IDR',
          isStaleRates: true,
        );

        expect(state.hasForeignCurrency, isTrue);
        expect(state.hasUnconvertedCurrency, isFalse);
        expect(state.isStaleRates, isTrue);
        // Must convert USD 10 via fallback (~157k), NOT collapse to 100,010.
        expect(state.totalMonthlyBurn, greaterThan(200000.0));
      },
    );

    test(
      'flags hasUnconvertedCurrency and skips raw mismatched amount for '
      'unknown currency codes',
      () {
        final now = DateTime(2026, 11);
        final subscriptions = <Subscription>[
          Subscription(
            id: 1,
            name: 'Exotic Plan',
            amount: 50,
            currencyCode: 'XYZ',
            billingCycle: BillingCycle.monthly,
            billingAnchor: 1,
            startDate: now,
            nextBillingDate: now.add(const Duration(days: 3)),
            categoryId: 2,
          ),
          Subscription(
            id: 2,
            name: 'Local Plan',
            amount: 100000,
            billingCycle: BillingCycle.monthly,
            billingAnchor: 1,
            startDate: now,
            nextBillingDate: now.add(const Duration(days: 5)),
            categoryId: 1,
          ),
        ];

        final state = computeDashboardViewState(
          activeSubscriptions: subscriptions,
          categories: defaultCategories,
          primaryCurrency: 'IDR',
        );

        expect(state.hasForeignCurrency, isTrue);
        expect(state.hasUnconvertedCurrency, isTrue);
        expect(state.totalMonthlyBurn, equals(100000.0));
        expect(state.categoryBreakdowns.length, equals(1));
      },
    );
  });
}
