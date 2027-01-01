import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTypography {
  const AppTypography._();

  // Font families follow Urban Prestige blueprint (Outfit / Plus Jakarta Sans / JetBrains Mono).
  // Local font asset files are not yet bundled in Phase 0; platform sans/mono fallbacks apply.
  static const String displayFamily = 'Outfit';
  static const String bodyFamily = 'Plus Jakarta Sans';
  static const String monoFamily = 'JetBrains Mono';

  static const TextStyle displayMd = TextStyle(
    fontFamily: displayFamily,
    fontFamilyFallback: ['Roboto'],
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w700,
    color: AppColors.charcoal,
  );

  static const TextStyle headlineLg = TextStyle(
    fontFamily: displayFamily,
    fontFamilyFallback: ['Roboto'],
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w700,
    color: AppColors.charcoal,
  );

  static const TextStyle headlineMd = TextStyle(
    fontFamily: displayFamily,
    fontFamilyFallback: ['Roboto'],
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
  );

  static const TextStyle headlineSm = TextStyle(
    fontFamily: displayFamily,
    fontFamilyFallback: ['Roboto'],
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
  );

  static const TextStyle titleLg = TextStyle(
    fontFamily: bodyFamily,
    fontFamilyFallback: ['Roboto'],
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
  );

  static const TextStyle titleMd = TextStyle(
    fontFamily: bodyFamily,
    fontFamilyFallback: ['Roboto'],
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
  );

  static const TextStyle titleSm = TextStyle(
    fontFamily: bodyFamily,
    fontFamilyFallback: ['Roboto'],
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
  );

  static const TextStyle bodyLg = TextStyle(
    fontFamily: bodyFamily,
    fontFamilyFallback: ['Roboto'],
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
    color: AppColors.charcoal,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: bodyFamily,
    fontFamilyFallback: ['Roboto'],
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.charcoal,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: bodyFamily,
    fontFamilyFallback: ['Roboto'],
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    color: AppColors.charcoalMuted,
  );

  static const TextStyle labelLg = TextStyle(
    fontFamily: bodyFamily,
    fontFamilyFallback: ['Roboto'],
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
  );

  static const TextStyle labelMd = TextStyle(
    fontFamily: bodyFamily,
    fontFamilyFallback: ['Roboto'],
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    color: AppColors.charcoalMuted,
  );

  static const TextStyle monoTabular = TextStyle(
    fontFamily: monoFamily,
    fontFamilyFallback: ['monospace'],
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    color: AppColors.charcoal,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
