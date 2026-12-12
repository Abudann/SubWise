import 'package:flutter/material.dart';

import 'package:subwise/core/constants/app_colors.dart';

/// Semantic design tokens attached to [ThemeData] via [ThemeExtension].
///
/// Feature widgets must read surface, border, shadow, and urgency colors from
/// `context.subwiseColors` instead of hardcoding hex literals.
@immutable
class SubWiseColors extends ThemeExtension<SubWiseColors> {
  const SubWiseColors({
    required this.canvas,
    required this.card,
    required this.surfaceSubtle,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.accentCoral,
    required this.accentCoralTint,
    required this.heroBackground,
    required this.heroBackgroundEnd,
    required this.heroFooter,
    required this.heroGlow,
    required this.heroForeground,
    required this.heroBorder,
    required this.cardShadow,
    required this.urgent,
    required this.urgentTint,
    required this.warning,
    required this.warningTint,
    required this.safe,
    required this.safeTint,
  });

  final Color canvas;
  final Color card;
  final Color surfaceSubtle;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color accentCoral;
  final Color accentCoralTint;
  final Color heroBackground;
  final Color heroBackgroundEnd;
  final Color heroFooter;
  final Color heroGlow;
  final Color heroForeground;
  final Color heroBorder;
  final Color cardShadow;
  final Color urgent;
  final Color urgentTint;
  final Color warning;
  final Color warningTint;
  final Color safe;
  final Color safeTint;

  /// Soft warm botanical elevation shadow for cards and sheets.
  List<BoxShadow> get softShadow => <BoxShadow>[
        BoxShadow(
          color: cardShadow,
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

  /// Grounded ambient shadow for the Hero Burn Card.
  List<BoxShadow> get heroShadow => <BoxShadow>[
        BoxShadow(
          color: cardShadow.withValues(alpha: 0.24),
          blurRadius: 26,
          spreadRadius: -2,
          offset: const Offset(0, 10),
        ),
      ];

  static const SubWiseColors light = SubWiseColors(
    canvas: AppColors.lightCanvas,
    card: AppColors.lightCard,
    surfaceSubtle: AppColors.lightSurfaceSubtle,
    border: AppColors.lightBorder,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    primary: AppColors.lightPrimary,
    onPrimary: AppColors.lightOnPrimary,
    primaryContainer: AppColors.lightPrimaryContainer,
    accentCoral: AppColors.lightCoral,
    accentCoralTint: AppColors.lightCoralTint,
    heroBackground: AppColors.lightHeroBg,
    heroBackgroundEnd: AppColors.lightHeroBgEnd,
    heroFooter: AppColors.lightHeroFooter,
    heroGlow: AppColors.lightHeroGlow,
    heroForeground: AppColors.lightHeroFg,
    heroBorder: AppColors.lightHeroBorder,
    cardShadow: AppColors.lightCardShadow,
    urgent: AppColors.lightUrgent,
    urgentTint: AppColors.lightUrgentTint,
    warning: AppColors.lightWarning,
    warningTint: AppColors.lightWarningTint,
    safe: AppColors.lightSafe,
    safeTint: AppColors.lightSafeTint,
  );

  static const SubWiseColors dark = SubWiseColors(
    canvas: AppColors.darkCanvas,
    card: AppColors.darkCard,
    surfaceSubtle: AppColors.darkSurfaceElevated,
    border: AppColors.darkBorder,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    primaryContainer: AppColors.darkPrimaryContainer,
    accentCoral: AppColors.darkCoral,
    accentCoralTint: AppColors.darkCoralTint,
    heroBackground: AppColors.darkHeroBg,
    heroBackgroundEnd: AppColors.darkHeroBgEnd,
    heroFooter: AppColors.darkHeroFooter,
    heroGlow: AppColors.darkHeroGlow,
    heroForeground: AppColors.darkHeroFg,
    heroBorder: AppColors.darkHeroBorder,
    cardShadow: AppColors.darkCardShadow,
    urgent: AppColors.darkUrgent,
    urgentTint: AppColors.darkUrgentTint,
    warning: AppColors.darkWarning,
    warningTint: AppColors.darkWarningTint,
    safe: AppColors.darkSafe,
    safeTint: AppColors.darkSafeTint,
  );

  @override
  SubWiseColors copyWith({
    Color? canvas,
    Color? card,
    Color? surfaceSubtle,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? accentCoral,
    Color? accentCoralTint,
    Color? heroBackground,
    Color? heroBackgroundEnd,
    Color? heroFooter,
    Color? heroGlow,
    Color? heroForeground,
    Color? heroBorder,
    Color? cardShadow,
    Color? urgent,
    Color? urgentTint,
    Color? warning,
    Color? warningTint,
    Color? safe,
    Color? safeTint,
  }) {
    return SubWiseColors(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      accentCoral: accentCoral ?? this.accentCoral,
      accentCoralTint: accentCoralTint ?? this.accentCoralTint,
      heroBackground: heroBackground ?? this.heroBackground,
      heroBackgroundEnd: heroBackgroundEnd ?? this.heroBackgroundEnd,
      heroFooter: heroFooter ?? this.heroFooter,
      heroGlow: heroGlow ?? this.heroGlow,
      heroForeground: heroForeground ?? this.heroForeground,
      heroBorder: heroBorder ?? this.heroBorder,
      cardShadow: cardShadow ?? this.cardShadow,
      urgent: urgent ?? this.urgent,
      urgentTint: urgentTint ?? this.urgentTint,
      warning: warning ?? this.warning,
      warningTint: warningTint ?? this.warningTint,
      safe: safe ?? this.safe,
      safeTint: safeTint ?? this.safeTint,
    );
  }

  @override
  SubWiseColors lerp(covariant ThemeExtension<SubWiseColors>? other, double t) {
    if (other is! SubWiseColors) return this;
    return SubWiseColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      accentCoral: Color.lerp(accentCoral, other.accentCoral, t)!,
      accentCoralTint: Color.lerp(accentCoralTint, other.accentCoralTint, t)!,
      heroBackground: Color.lerp(heroBackground, other.heroBackground, t)!,
      heroBackgroundEnd: Color.lerp(
        heroBackgroundEnd,
        other.heroBackgroundEnd,
        t,
      )!,
      heroFooter: Color.lerp(heroFooter, other.heroFooter, t)!,
      heroGlow: Color.lerp(heroGlow, other.heroGlow, t)!,
      heroForeground: Color.lerp(heroForeground, other.heroForeground, t)!,
      heroBorder: Color.lerp(heroBorder, other.heroBorder, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      urgent: Color.lerp(urgent, other.urgent, t)!,
      urgentTint: Color.lerp(urgentTint, other.urgentTint, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningTint: Color.lerp(warningTint, other.warningTint, t)!,
      safe: Color.lerp(safe, other.safe, t)!,
      safeTint: Color.lerp(safeTint, other.safeTint, t)!,
    );
  }
}
