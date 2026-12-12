import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:subwise/core/constants/app_strings.dart';
import 'package:subwise/core/router/app_router.dart';
import 'package:subwise/core/theme/app_theme.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/l10n/generated/app_localizations.dart';
import 'package:subwise/shared/widgets/subwise_splash_overlay.dart';

/// Root widget for SubWise.
class SubWiseApp extends ConsumerWidget {
  /// Creates a [SubWiseApp].
  const SubWiseApp({
    super.key,
    this.showSplash = true,
  });

  /// Whether to show the animated launch logo reveal on startup.
  final bool showSplash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      builder: (context, child) => SubWiseSplashOverlay(
        enabled: showSplash,
        child: child ?? const SizedBox.shrink(),
      ),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }
}
