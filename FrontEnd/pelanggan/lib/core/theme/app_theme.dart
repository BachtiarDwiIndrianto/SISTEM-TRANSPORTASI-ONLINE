import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_typography.dart';

class AppTheme {
  const AppTheme._();

  // Light theme only per MVP scope (Dark Mode is excluded in MVP).
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.navyPrimary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.navySoft,
      onPrimaryContainer: AppColors.navyPrimary,
      secondary: AppColors.accent,
      onSecondary: AppColors.onPrimary,
      secondaryContainer: AppColors.accentTint,
      onSecondaryContainer: AppColors.accentOnTint,
      error: AppColors.error,
      onError: AppColors.onPrimary,
      errorContainer: AppColors.errorBg,
      onErrorContainer: AppColors.onErrorBg,
      surface: AppColors.warmSurface,
      onSurface: AppColors.charcoal,
      onSurfaceVariant: AppColors.charcoalMuted,
      outline: AppColors.outline,
      outlineVariant: AppColors.warmBorder,
      surfaceContainerHighest: AppColors.warmWell,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.warmBg,
      canvasColor: AppColors.warmBg,
      dividerColor: AppColors.warmBorder,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.warmSurface,
        foregroundColor: AppColors.charcoal,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.headlineMd,
        surfaceTintColor: Colors.transparent,
      ),
      textTheme: const TextTheme(
        displayMedium: AppTypography.displayMd,
        headlineLarge: AppTypography.headlineLg,
        headlineMedium: AppTypography.headlineMd,
        headlineSmall: AppTypography.headlineSm,
        titleLarge: AppTypography.titleLg,
        titleMedium: AppTypography.titleMd,
        titleSmall: AppTypography.titleSm,
        bodyLarge: AppTypography.bodyLg,
        bodyMedium: AppTypography.bodyMd,
        bodySmall: AppTypography.bodySmall,
        labelLarge: AppTypography.labelLg,
        labelMedium: AppTypography.labelMd,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.warmSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.inputBorder,
          borderSide: const BorderSide(color: AppColors.warmBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorder,
          borderSide: const BorderSide(color: AppColors.warmBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorder,
          borderSide: const BorderSide(color: AppColors.navyPrimary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputBorder,
          borderSide: const BorderSide(color: AppColors.error),
        ),
        hintStyle: AppTypography.bodySmall,
        labelStyle: AppTypography.labelMd,
        floatingLabelStyle: AppTypography.labelMd.copyWith(
          color: AppColors.navyPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.warmSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardBorder,
          side: const BorderSide(color: AppColors.warmBorder, width: 1),
        ),
      ),
    );
  }
}
