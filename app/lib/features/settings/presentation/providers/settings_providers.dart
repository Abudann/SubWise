import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:subwise/features/onboarding/presentation/providers/onboarding_providers.dart';

/// Provider for [SharePlus] abstraction.
final sharePlusProvider = Provider<SharePlus>((ref) {
  return SharePlus.instance;
});

abstract final class SettingsKeys {
  static const String appLanguage = 'subwise_app_language';
  static const String themeMode = 'subwise_theme_mode';
  static const String primaryCurrency = 'subwise_primary_currency';
  static const String defaultReminderDays = 'subwise_default_reminder_days';
  static const String notificationRationaleShown =
      'subwise_notification_rationale_shown';
}

class AppLanguageNotifier extends Notifier<String> {
  static const String defaultLanguage = 'en';
  static const List<String> supportedLanguages = <String>['en', 'id'];

  @override
  String build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(SettingsKeys.appLanguage)?.trim().toLowerCase();
    if (raw != null && supportedLanguages.contains(raw)) {
      return raw;
    }
    return defaultLanguage;
  }

  Future<void> setLanguage(String languageCode) async {
    final normalized = languageCode.trim().toLowerCase();
    if (!supportedLanguages.contains(normalized) || normalized == state) {
      return;
    }
    state = normalized;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(SettingsKeys.appLanguage, normalized);
  }
}

final appLanguageProvider = NotifierProvider<AppLanguageNotifier, String>(
  AppLanguageNotifier.new,
);

final appLocaleProvider = Provider<Locale>((ref) {
  return Locale(ref.watch(appLanguageProvider));
});

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(SettingsKeys.themeMode);
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    final serialized = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(SettingsKeys.themeMode, serialized);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class PrimaryCurrencyNotifier extends Notifier<String> {
  static const String defaultCurrency = 'IDR';

  @override
  String build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(SettingsKeys.primaryCurrency);
    final normalized = raw?.trim().toUpperCase();
    if (normalized == null || normalized.isEmpty) {
      return defaultCurrency;
    }
    return normalized;
  }

  Future<void> setCurrency(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty || normalized == state) {
      return;
    }
    state = normalized;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(SettingsKeys.primaryCurrency, normalized);
  }
}

final primaryCurrencyProvider =
    NotifierProvider<PrimaryCurrencyNotifier, String>(
  PrimaryCurrencyNotifier.new,
);

class DefaultReminderDaysNotifier extends Notifier<int> {
  static const int defaultDays = 3;
  static const List<int> allowedDays = <int>[0, 1, 2, 3, 5, 7];

  @override
  int build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getInt(SettingsKeys.defaultReminderDays);
    if (raw != null && allowedDays.contains(raw)) {
      return raw;
    }
    return defaultDays;
  }

  Future<void> setDays(int days) async {
    if (!allowedDays.contains(days) || days == state) {
      return;
    }
    state = days;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(SettingsKeys.defaultReminderDays, days);
  }
}

final defaultReminderDaysProvider =
    NotifierProvider<DefaultReminderDaysNotifier, int>(
  DefaultReminderDaysNotifier.new,
);

class NotificationRationaleShownNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(SettingsKeys.notificationRationaleShown) ?? false;
  }

  Future<void> markShown() async {
    if (state) {
      return;
    }
    state = true;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(SettingsKeys.notificationRationaleShown, true);
  }
}

final notificationRationaleShownProvider =
    NotifierProvider<NotificationRationaleShownNotifier, bool>(
  NotificationRationaleShownNotifier.new,
);
