import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subwise/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';

void main() {
  group('settings providers', () {
    test('appLanguageProvider defaults to en and persists changes', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(appLanguageProvider), 'en');
      expect(container.read(appLocaleProvider), const Locale('en'));

      await container.read(appLanguageProvider.notifier).setLanguage('id');
      expect(container.read(appLanguageProvider), 'id');
      expect(container.read(appLocaleProvider), const Locale('id'));
      expect(prefs.getString(SettingsKeys.appLanguage), 'id');
    });

    test('themeModeProvider defaults to system and updates state', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(themeModeProvider), ThemeMode.system);

      await container
          .read(themeModeProvider.notifier)
          .setThemeMode(ThemeMode.dark);
      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(prefs.getString(SettingsKeys.themeMode), 'dark');
    });

    test('primaryCurrencyProvider defaults to IDR and persists change',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(primaryCurrencyProvider), 'IDR');

      await container
          .read(primaryCurrencyProvider.notifier)
          .setCurrency('USD');
      expect(container.read(primaryCurrencyProvider), 'USD');
      expect(prefs.getString(SettingsKeys.primaryCurrency), 'USD');
    });

    test('defaultReminderDaysProvider defaults to 3 and updates state',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(defaultReminderDaysProvider), 3);

      await container.read(defaultReminderDaysProvider.notifier).setDays(7);
      expect(container.read(defaultReminderDaysProvider), 7);
      expect(prefs.getInt(SettingsKeys.defaultReminderDays), 7);
    });

    test('notificationRationaleShownProvider marks shown correctly', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(notificationRationaleShownProvider), isFalse);

      await container
          .read(notificationRationaleShownProvider.notifier)
          .markShown();
      expect(container.read(notificationRationaleShownProvider), isTrue);
      expect(prefs.getBool(SettingsKeys.notificationRationaleShown), isTrue);
    });
  });
}
