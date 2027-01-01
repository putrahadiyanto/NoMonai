import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Bundled Inter typography for the light V2 theme.
abstract final class AppTypography {
  static const String fontFamily = 'Inter';

  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const TextStyle screenTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.25,
    color: AppColors.ink,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: AppColors.ink,
  );

  static const TextStyle control = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.25,
    color: AppColors.ink,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.ink,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.ink,
  );

  static const TextStyle metadata = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: AppColors.slate,
  );

  static const TextStyle micro = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: 0.4,
    color: AppColors.slate,
  );

  static const TextStyle balance = TextStyle(
    fontFamily: fontFamily,
    fontSize: 36,
    fontWeight: FontWeight.w600,
    height: 1.15,
    color: AppColors.ink,
    fontFeatures: tabularFigures,
  );

  static const TextTheme textTheme = TextTheme(
    displayLarge: balance,
    displayMedium: balance,
    displaySmall: screenTitle,
    headlineLarge: screenTitle,
    headlineMedium: screenTitle,
    headlineSmall: sectionTitle,
    titleLarge: sectionTitle,
    titleMedium: control,
    titleSmall: bodyStrong,
    bodyLarge: body,
    bodyMedium: body,
    bodySmall: metadata,
    labelLarge: control,
    labelMedium: micro,
    labelSmall: micro,
  );
}
