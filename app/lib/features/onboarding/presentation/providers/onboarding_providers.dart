import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences key storing whether the user has completed onboarding.
const String onboardingCompletedKey = 'onboarding_completed';

/// Provides the initialized [SharedPreferences] instance.
///
/// Must be overridden inside the root `ProviderScope` in `main.dart`.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope.',
  );
});

/// Tracks whether the editorial onboarding flow has been completed.
final onboardingCompletedProvider = StateProvider<bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getBool(onboardingCompletedKey) ?? false;
});

/// Persists onboarding completion in [SharedPreferences] and updates
/// [onboardingCompletedProvider].
Future<void> completeOnboarding(WidgetRef ref) async {
  final prefs = ref.read(sharedPreferencesProvider);
  await prefs.setBool(onboardingCompletedKey, true);
  ref.read(onboardingCompletedProvider.notifier).state = true;
}
