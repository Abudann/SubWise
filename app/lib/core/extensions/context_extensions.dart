import 'package:flutter/material.dart';

import 'package:subwise/core/constants/app_spacing.dart';
import 'package:subwise/core/l10n/l10n_helpers.dart';
import 'package:subwise/core/theme/subwise_colors.dart';
import 'package:subwise/l10n/generated/app_localizations.dart';

/// BuildContext convenience getters for Theme, Design Tokens, L10n, and
/// SnackBars.
extension ContextExtensions on BuildContext {
  // -- Theme shortcuts --
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
  SubWiseColors get subwiseColors =>
      theme.extension<SubWiseColors>() ??
      (theme.brightness == Brightness.dark
          ? SubWiseColors.dark
          : SubWiseColors.light);

  // -- Localization shortcuts --
  AppLocalizations get l10n {
    final existing = AppLocalizations.of(this);
    if (existing != null) return existing;
    final locale = Localizations.maybeLocaleOf(this);
    if (locale != null && locale.languageCode == 'id') {
      return lookupAppLocalizations(const Locale('id'));
    }
    return lookupAppLocalizations(const Locale('en'));
  }

  String get dateLocale => L10nHelpers.dateLocale(l10n);

  // -- MediaQuery shortcuts --
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  EdgeInsets get viewPadding => MediaQuery.viewPaddingOf(this);

  // -- Snackbar helper --
  void showSnackBar(
    String message, {
    bool isError = false,
    Duration? duration,
  }) {
    final tokens = subwiseColors;
    final foregroundColor = isError ? colorScheme.onError : tokens.canvas;
    ScaffoldMessenger.of(this)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: TextStyle(color: foregroundColor),
          ),
          duration: duration ?? Duration(milliseconds: isError ? 3200 : 2200),
          dismissDirection: DismissDirection.horizontal,
          backgroundColor: isError ? tokens.urgent : tokens.textPrimary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
        ),
      );
  }
}
