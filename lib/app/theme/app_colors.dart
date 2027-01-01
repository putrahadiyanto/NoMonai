import 'package:flutter/material.dart';

/// The single NoMonai V2 colour token set.
///
/// Widgets must read these tokens or the active [ColorScheme] instead of
/// declaring colours locally.
abstract final class AppColors {
  static const Color forest = Color(0xFF123B2C);
  static const Color income = Color(0xFF196C40);
  static const Color mint = Color(0xFFC2F2CD);
  static const Color sage = Color(0xFFE1EEE4);
  static const Color expense = Color(0xFFBA1A1A);
  static const Color blush = Color(0xFFFAECEC);
  static const Color ink = Color(0xFF14251E);
  static const Color slate = Color(0xFF59665F);
  static const Color canvas = Color(0xFFF7F8F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color mist = Color(0xFFEBEFE9);
  static const Color switchTrack = Color(0xFFCCD4CE);
  static const Color scrim = Color(0x7314251E);

  static const ColorScheme lightColorScheme = ColorScheme.light(
    primary: forest,
    onPrimary: surface,
    primaryContainer: forest,
    onPrimaryContainer: surface,
    secondary: income,
    onSecondary: surface,
    secondaryContainer: sage,
    onSecondaryContainer: forest,
    tertiary: income,
    onTertiary: surface,
    tertiaryContainer: sage,
    onTertiaryContainer: forest,
    error: expense,
    onError: surface,
    errorContainer: blush,
    onErrorContainer: expense,
    surface: surface,
    onSurface: ink,
    onSurfaceVariant: slate,
    surfaceContainerLowest: surface,
    surfaceContainerLow: canvas,
    surfaceContainer: mist,
    surfaceContainerHigh: mist,
    surfaceContainerHighest: switchTrack,
    outline: switchTrack,
    outlineVariant: mist,
    shadow: ink,
    scrim: scrim,
    inverseSurface: ink,
    onInverseSurface: surface,
    inversePrimary: mint,
  );
}
