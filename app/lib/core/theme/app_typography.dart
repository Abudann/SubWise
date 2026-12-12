import 'package:flutter/material.dart';

/// Typography scale for SubWise ("Warm Editorial Ledger").
///
/// Uses locally bundled Variable Fonts (`Plus Jakarta Sans` for warm editorial
/// Indonesian prose and headings, `JetBrains Mono` for compact currency and
/// countdown badges) with mandatory tabular figures (`tnum`) on monetary and
/// numeric figures so columns stay perfectly aligned without network fetching.
abstract final class AppTypography {
  /// Primary font family for editorial copy, titles, and amounts.
  static const String editorialFontFamily = 'Plus Jakarta Sans';

  /// Monospace font family for compact currency badges and countdowns.
  static const String monoFontFamily = 'JetBrains Mono';

  /// Standard font features enforcing fixed-width tabular figures (`tnum`).
  static const List<FontFeature> tabularFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static TextStyle _editorial({
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    double? letterSpacing,
    List<FontFeature>? fontFeatures,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: editorialFontFamily,
      fontSize: fontSize,
      height: height,
      fontWeight: fontWeight,
      fontVariations: <FontVariation>[
        FontVariation.weight(fontWeight.value.toDouble()),
      ],
      letterSpacing: letterSpacing,
      fontFeatures: fontFeatures,
      color: color,
    );
  }

  static TextStyle _mono({
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    double? letterSpacing,
    List<FontFeature>? fontFeatures,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: monoFontFamily,
      fontSize: fontSize,
      height: height,
      fontWeight: fontWeight,
      fontVariations: <FontVariation>[
        FontVariation.weight(fontWeight.value.toDouble()),
      ],
      letterSpacing: letterSpacing,
      fontFeatures: fontFeatures,
      color: color,
    );
  }

  /// Hero amount style with tabular figures.
  static TextStyle get heroAmount => _editorial(
        fontSize: 34,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        fontFeatures: tabularFeatures,
      );

  /// Screen title style.
  static TextStyle get screenTitle => _editorial(
        fontSize: 22,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      );

  /// Section header style.
  static TextStyle get sectionTitle => _editorial(
        fontSize: 15,
        height: 1.30,
        fontWeight: FontWeight.w600,
      );

  /// Card title style.
  static TextStyle get cardTitle => _editorial(
        fontSize: 15,
        height: 1.30,
        fontWeight: FontWeight.w600,
      );

  /// Amount row tabular figures style.
  static TextStyle get amountRow => _editorial(
        fontSize: 15,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        fontFeatures: tabularFeatures,
      );

  /// Body text style.
  static TextStyle get body => _editorial(
        fontSize: 14,
        height: 1.45,
        fontWeight: FontWeight.w400,
      );

  /// Caption text style.
  static TextStyle get caption => _editorial(
        fontSize: 12,
        height: 1.35,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        fontFeatures: tabularFeatures,
      );

  /// Monospace badge style.
  static TextStyle get monoBadge => _mono(
        fontSize: 11,
        height: 1.20,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        fontFeatures: tabularFeatures,
      );

  /// Builds a complete [TextTheme] backed by local variable fonts.
  static TextTheme buildTextTheme(TextTheme base, {required Color textColor}) {
    return base
        .apply(
          fontFamily: editorialFontFamily,
          bodyColor: textColor,
          displayColor: textColor,
        )
        .copyWith(
          displaySmall: _editorial(
            fontSize: 34,
            height: 1.15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            fontFeatures: tabularFeatures,
            color: textColor,
          ),
          titleLarge: _editorial(
            fontSize: 22,
            height: 1.25,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: textColor,
          ),
          titleMedium: _editorial(
            fontSize: 15,
            height: 1.30,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
          bodyMedium: _editorial(
            fontSize: 14,
            height: 1.45,
            fontWeight: FontWeight.w400,
            color: textColor,
          ),
          bodySmall: _editorial(
            fontSize: 12,
            height: 1.35,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.1,
            fontFeatures: tabularFeatures,
            color: textColor,
          ),
        );
  }

  /// Helper to enforce tabular numerals on any derived [TextStyle].
  static TextStyle tabular(TextStyle style) {
    return style.copyWith(fontFeatures: tabularFeatures);
  }
}
