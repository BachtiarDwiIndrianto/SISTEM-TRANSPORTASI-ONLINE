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
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w700,
    color: AppColors.charcoal,
  );

  static const TextStyle headlineLg = TextStyle(
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w700,
    color: AppColors.charcoal,
  );

  static const TextStyle headlineMd = TextStyle(
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
  );

  static const TextStyle headlineSm = TextStyle(
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
  );

  static const TextStyle titleLg = TextStyle(
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
  );

  static const TextStyle titleMd = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
  );

  static const TextStyle titleSm = TextStyle(
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
  );

  static const TextStyle bodyLg = TextStyle(
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
    color: AppColors.charcoal,
  );

  static const TextStyle bodyMd = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.charcoal,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    color: AppColors.charcoalMuted,
  );

  static const TextStyle labelLg = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    color: AppColors.charcoal,
  );

  static const TextStyle labelMd = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    color: AppColors.charcoalMuted,
  );

  static const TextStyle monoTabular = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    color: AppColors.charcoal,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
