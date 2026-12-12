import 'package:flutter/material.dart';

/// Curated "Botanical Expressive" color tokens for SubWise.
///
/// Combines Material 3 Expressive organic tonal surfaces with a complementary
/// Forest Green, Warm Cream, Sage, and Coral editorial color system.
abstract final class AppColors {
  // -- Light Surfaces & Typography (Warm Cream / Linen) --
  static const Color lightCanvas = Color(0xFFF5F0E6);
  static const Color lightCard = Color(0xFFFDFBF7);
  static const Color lightSurfaceSubtle = Color(0xFFEAE2D2);
  static const Color lightBorder = Color(0xFFDCD2BF);
  static const Color lightTextPrimary = Color(0xFF1A261E);
  static const Color lightTextSecondary = Color(0xFF57544A);
  static const Color lightTextMuted = Color(0xFF867F72);

  // -- Dark Surfaces & Typography (Botanical Pine Night) --
  static const Color darkCanvas = Color(0xFF111C16);
  static const Color darkCard = Color(0xFF192920);
  static const Color darkSurfaceElevated = Color(0xFF21352A);
  static const Color darkBorder = Color(0xFF2F4A3A);
  static const Color darkTextPrimary = Color(0xFFF5F0E6);
  static const Color darkTextSecondary = Color(0xFF9BBFA8);
  static const Color darkTextMuted = Color(0xFF6A8E77);

  // -- Brand Primary (Deep Forest & Luminous Sage) --
  static const Color lightPrimary = Color(0xFF2F4A3A);
  static const Color lightOnPrimary = Color(0xFFFDFBF7);
  static const Color lightPrimaryContainer = Color(0xFFD8EBC3);
  static const Color lightOnPrimaryContainer = Color(0xFF1A261E);

  static const Color darkPrimary = Color(0xFFBFE09E);
  static const Color darkOnPrimary = Color(0xFF111C16);
  static const Color darkPrimaryContainer = Color(0xFF2F4A3A);
  static const Color darkOnPrimaryContainer = Color(0xFFEDF4E4);

  // -- Complementary Coral Accent --
  static const Color lightCoral = Color(0xFFE06844);
  static const Color lightCoralSoft = Color(0xFFF28C6B);
  static const Color lightCoralTint = Color(0xFFFDEEE8);
  static const Color lightCoralBadge = Color(0xFFF9D6C8);

  static const Color darkCoral = Color(0xFFF28C6B);
  static const Color darkCoralTint = Color(0xFF3A211A);

  // -- Botanical Hero Card Tokens (Material 3 Expressive) --
  static const Color lightHeroBg = Color(0xFFD8EBC3);
  static const Color lightHeroBgEnd = Color(0xFFCFE6B8);
  static const Color lightHeroFooter = Color(0xFFEDF4E4);
  static const Color lightHeroGlow = Color(0xFFE06844);
  static const Color lightHeroFg = Color(0xFF1A261E);
  static const Color lightHeroBorder = Color(0xFFC6DDA9);

  static const Color darkHeroBg = Color(0xFF2F4A3A);
  static const Color darkHeroBgEnd = Color(0xFF243B2D);
  static const Color darkHeroFooter = Color(0xFF1D3025);
  static const Color darkHeroGlow = Color(0xFFF28C6B);
  static const Color darkHeroFg = Color(0xFFFDFBF7);
  static const Color darkHeroBorder = Color(0xFF3D5E4A);

  // -- Expressive Quick-Action Pastel Surfaces --
  static const Color lightSkyTint = Color(0xFFDFEEF2);
  static const Color lightSkyFg = Color(0xFF2B6270);
  static const Color darkSkyTint = Color(0xFF1B3137);
  static const Color darkSkyFg = Color(0xFF8AC5D4);

  // -- Warm Botanical Shadows --
  static const Color lightCardShadow = Color(0x121B2E22);
  static const Color darkCardShadow = Color(0x45060D09);

  // -- Semantic / Urgency Tokens --
  static const Color lightUrgent = Color(0xFFB04324);
  static const Color lightUrgentTint = Color(0xFFFDEEE8);
  static const Color lightWarning = Color(0xFF96651A);
  static const Color lightWarningTint = Color(0xFFF7ECD3);
  static const Color lightSafe = Color(0xFF376136);
  static const Color lightSafeTint = Color(0xFFEDF4E4);

  static const Color darkUrgent = Color(0xFFF28C6B);
  static const Color darkUrgentTint = Color(0xFF3A211A);
  static const Color darkWarning = Color(0xFFE4B865);
  static const Color darkWarningTint = Color(0xFF332814);
  static const Color darkSafe = Color(0xFFBFE09E);
  static const Color darkSafeTint = Color(0xFF21352A);

  // -- 8 Botanical Category Hues --
  static const Color streaming = Color(0xFF9B4253);
  static const Color streamingTintLight = Color(0xFFF5E4E7);
  static const Color streamingDark = Color(0xFFE092A1);
  static const Color streamingTintDark = Color(0xFF322026);

  static const Color productivity = Color(0xFF395578);
  static const Color productivityTintLight = Color(0xFFE3EAF2);
  static const Color productivityDark = Color(0xFF8FB0D6);
  static const Color productivityTintDark = Color(0xFF1C2736);

  static const Color household = Color(0xFF2A6856);
  static const Color householdTintLight = Color(0xFFDFEFE8);
  static const Color householdDark = Color(0xFF7CC2AC);
  static const Color householdTintDark = Color(0xFF182D26);

  static const Color health = Color(0xFFB04324);
  static const Color healthTintLight = Color(0xFFFDEEE8);
  static const Color healthDark = Color(0xFFF28C6B);
  static const Color healthTintDark = Color(0xFF3A211A);

  static const Color gaming = Color(0xFF5F4B78);
  static const Color gamingTintLight = Color(0xFFECE6F2);
  static const Color gamingDark = Color(0xFFB19CCB);
  static const Color gamingTintDark = Color(0xFF261E31);

  static const Color education = Color(0xFF96651A);
  static const Color educationTintLight = Color(0xFFF7ECD3);
  static const Color educationDark = Color(0xFFE4B865);
  static const Color educationTintDark = Color(0xFF332814);

  static const Color cloud = Color(0xFF2B6270);
  static const Color cloudTintLight = Color(0xFFDFEEF2);
  static const Color cloudDark = Color(0xFF8AC5D4);
  static const Color cloudTintDark = Color(0xFF1B3137);

  static const Color other = Color(0xFF57544A);
  static const Color otherTintLight = Color(0xFFEAE2D2);
  static const Color otherDark = Color(0xFFA7A295);
  static const Color otherTintDark = Color(0xFF262A25);
}
