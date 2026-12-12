import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:subwise/app.dart';
import 'package:subwise/core/constants/app_strings.dart';
import 'package:subwise/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en_US');
    await initializeDateFormatting('id_ID');
  });

  testWidgets(
    'SubWiseApp renders dashboard and navigation in English by default when '
    'onboarding completed',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        onboardingCompletedKey: true,
      });
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const SubWiseApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.appName), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Subscriptions'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    },
  );

  testWidgets(
    'SubWiseApp redirects to onboarding in English first and switches live '
    'between English and Bahasa Indonesia',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        onboardingCompletedKey: false,
      });
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const SubWiseApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Starts in warm, natural English for all first-time users.
      expect(find.text('Your private subscription ledger'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Bahasa Indonesia'), findsOneWidget);

      // Tapping Bahasa Indonesia translates onboarding immediately.
      final idChip = find.text('Bahasa Indonesia');
      await tester.ensureVisible(idChip);
      await tester.tap(idChip);
      await tester.pumpAndSettle();

      expect(find.text('Buku Kas Langganan Pribadi'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);
      expect(find.text('Lanjut'), findsOneWidget);
      expect(prefs.getString(SettingsKeys.appLanguage), 'id');

      // Tapping English switches back immediately.
      final enChip = find.text('English');
      await tester.ensureVisible(enChip);
      await tester.tap(enChip);
      await tester.pumpAndSettle();

      expect(find.text('Your private subscription ledger'), findsOneWidget);
      expect(prefs.getString(SettingsKeys.appLanguage), 'en');
    },
  );
}
