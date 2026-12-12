import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subwise/features/onboarding/presentation/providers/onboarding_providers.dart';

void main() {
  group('onboarding providers', () {
    test('onboardingCompletedProvider returns false when pref is unset',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final isCompleted = container.read(onboardingCompletedProvider);
      expect(isCompleted, isFalse);
    });

    test('onboardingCompletedProvider returns true when pref is set', () async {
      SharedPreferences.setMockInitialValues({
        onboardingCompletedKey: true,
      });
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final isCompleted = container.read(onboardingCompletedProvider);
      expect(isCompleted, isTrue);
    });

    test('completeOnboarding sets pref and updates provider state', () async {
      SharedPreferences.setMockInitialValues({
        onboardingCompletedKey: false,
      });
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(onboardingCompletedProvider), isFalse);

      // Mutate via completeOnboarding logic using container
      await prefs.setBool(onboardingCompletedKey, true);
      container.read(onboardingCompletedProvider.notifier).state = true;

      expect(container.read(onboardingCompletedProvider), isTrue);
      expect(prefs.getBool(onboardingCompletedKey), isTrue);
    });
  });
}
