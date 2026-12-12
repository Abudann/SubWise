import 'package:flutter/material.dart';

import 'package:subwise/core/constants/app_colors.dart';
import 'package:subwise/core/constants/app_spacing.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';

/// Material 3 Light and Dark themes for SubWise ("Botanical Expressive").
///
/// Built with explicit Forest, Cream, Sage, and Coral tonal color schemes,
/// soft organic surfaces, and mandatory tabular numerals.
abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.lightPrimary,
      onPrimary: AppColors.lightOnPrimary,
      primaryContainer: AppColors.lightPrimaryContainer,
      onPrimaryContainer: AppColors.lightOnPrimaryContainer,
      secondary: AppColors.household,
      onSecondary: AppColors.lightCard,
      secondaryContainer: AppColors.householdTintLight,
      onSecondaryContainer: AppColors.lightTextPrimary,
      tertiary: AppColors.lightCoral,
      onTertiary: AppColors.lightCard,
      tertiaryContainer: AppColors.lightCoralTint,
      onTertiaryContainer: AppColors.lightUrgent,
      error: AppColors.lightUrgent,
      onError: AppColors.lightCard,
      errorContainer: AppColors.lightUrgentTint,
      onErrorContainer: AppColors.lightUrgent,
      surface: AppColors.lightCanvas,
      onSurface: AppColors.lightTextPrimary,
      surfaceContainerHighest: AppColors.lightSurfaceSubtle,
      onSurfaceVariant: AppColors.lightTextSecondary,
      outline: AppColors.lightBorder,
      outlineVariant: AppColors.lightBorder,
    );

    final textTheme = AppTypography.buildTextTheme(
      ThemeData.light().textTheme,
      textColor: AppColors.lightTextPrimary,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      tokens: SubWiseColors.light,
      textTheme: textTheme,
    );
  }

  static ThemeData get dark {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkOnPrimary,
      primaryContainer: AppColors.darkPrimaryContainer,
      onPrimaryContainer: AppColors.darkOnPrimaryContainer,
      secondary: AppColors.householdDark,
      onSecondary: AppColors.darkOnPrimary,
      secondaryContainer: AppColors.householdTintDark,
      onSecondaryContainer: AppColors.darkTextPrimary,
      tertiary: AppColors.darkCoral,
      onTertiary: AppColors.darkCanvas,
      tertiaryContainer: AppColors.darkCoralTint,
      onTertiaryContainer: AppColors.darkCoral,
      error: AppColors.darkUrgent,
      onError: AppColors.darkCanvas,
      errorContainer: AppColors.darkUrgentTint,
      onErrorContainer: AppColors.darkUrgent,
      surface: AppColors.darkCanvas,
      onSurface: AppColors.darkTextPrimary,
      surfaceContainerHighest: AppColors.darkSurfaceElevated,
      onSurfaceVariant: AppColors.darkTextSecondary,
      outline: AppColors.darkBorder,
      outlineVariant: AppColors.darkBorder,
    );

    final textTheme = AppTypography.buildTextTheme(
      ThemeData.dark().textTheme,
      textColor: AppColors.darkTextPrimary,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      tokens: SubWiseColors.dark,
      textTheme: textTheme,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required SubWiseColors tokens,
    required TextTheme textTheme,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: colorScheme.brightness,
      scaffoldBackgroundColor: tokens.canvas,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[tokens],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: tokens.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: tokens.textPrimary,
        ),
        iconTheme: IconThemeData(color: tokens.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: tokens.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: tokens.border.withValues(alpha: 0.85)),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(
        color: tokens.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.card,
        hintStyle: textTheme.bodyMedium?.copyWith(color: tokens.textMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: tokens.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: tokens.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: tokens.urgent),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: textTheme.titleMedium?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        elevation: 0,
        backgroundColor: tokens.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.primaryContainer,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.bodySmall?.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? colorScheme.primary : tokens.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? colorScheme.primary : tokens.textSecondary,
          );
        }),
      ),
    );
  }
}
