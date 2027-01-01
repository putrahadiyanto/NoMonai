import 'package:flutter/material.dart';

/// Shared motion durations from the NoMonai V2 design system.
abstract final class AppMotion {
  static const Duration button = Duration(milliseconds: 100);
  static const Duration balanceMask = Duration(milliseconds: 150);
  static const Duration filtersAndDialogs = Duration(milliseconds: 180);
  static const Duration quickActions = Duration(milliseconds: 200);
  static const Duration ledgerExpansion = Duration(milliseconds: 200);
  static const Duration saveFeedback = Duration(milliseconds: 200);
  static const Duration sheet = Duration(milliseconds: 250);
  static const Duration repaymentProgress = Duration(milliseconds: 300);
  static const Duration chartReveal = Duration(milliseconds: 350);

  static const Curve standardCurve = Curves.easeOutCubic;

  /// Returns zero duration when the platform asks for reduced motion.
  static Duration resolve(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
