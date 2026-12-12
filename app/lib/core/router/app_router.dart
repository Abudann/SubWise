import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:subwise/features/category/presentation/screens/category_manager_screen.dart';
import 'package:subwise/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:subwise/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:subwise/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:subwise/features/settings/presentation/screens/settings_screen.dart';
import 'package:subwise/features/subscription/presentation/screens/subscription_detail_screen.dart';
import 'package:subwise/features/subscription/presentation/screens/subscription_form_screen.dart';
import 'package:subwise/features/subscription/presentation/screens/subscription_list_screen.dart';
import 'package:subwise/shared/widgets/app_shell.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Provider for a stable [GoRouter] instance responding to onboarding changes
/// via `refreshListenable` without recreating navigator state.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen<bool>(
    onboardingCompletedProvider,
    (_, __) => refreshNotifier.refresh(),
  );

  final router = GoRouter(
    initialLocation:
        ref.read(onboardingCompletedProvider) ? '/' : '/onboarding',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final onboardingCompleted = ref.read(onboardingCompletedProvider);
      final isOnboarding = state.matchedLocation == '/onboarding';
      if (!onboardingCompleted && !isOnboarding) {
        return '/onboarding';
      }
      if (onboardingCompleted && isOnboarding) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/subscriptions',
            name: 'subscriptions',
            builder: (context, state) => const SubscriptionListScreen(),
          ),
          GoRoute(
            path: '/categories',
            name: 'categories',
            builder: (context, state) => const CategoryManagerScreen(),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/settings/categories',
        name: 'manageCategories',
        redirect: (context, state) => '/categories',
      ),
      GoRoute(
        path: '/subscription/add',
        name: 'addSubscription',
        builder: (context, state) => const SubscriptionFormScreen(),
      ),
      GoRoute(
        path: '/subscription/edit/:id',
        name: 'editSubscription',
        redirect: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          return id == null ? '/' : null;
        },
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return SubscriptionFormScreen(subscriptionId: id);
        },
      ),
      GoRoute(
        path: '/subscription/detail/:id',
        name: 'subscriptionDetail',
        redirect: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          return id == null ? '/' : null;
        },
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return SubscriptionDetailScreen(subscriptionId: id);
        },
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });

  return router;
});
