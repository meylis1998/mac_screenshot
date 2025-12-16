import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

abstract class AppTheme {
  static MacosThemeData get lightTheme {
    return MacosThemeData.light().copyWith(
      primaryColor: const Color(0xFF007AFF),
      canvasColor: const Color(0xFFF5F5F5),
    );
  }

  static MacosThemeData get darkTheme {
    return MacosThemeData.dark().copyWith(
      primaryColor: const Color(0xFF0A84FF),
    );
  }
}

abstract class AppColors {
  // Primary colors
  static const Color primary = Color(0xFF007AFF);
  static const Color primaryDark = Color(0xFF0A84FF);

  // Status colors
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9500);
  static const Color error = Color(0xFFFF3B30);

  // Neutral colors
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color backgroundDark = Color(0xFF1E1E1E);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF2D2D2D);

  // Text colors
  static const Color textPrimaryLight = Color(0xFF000000);
  static const Color textSecondaryLight = Color(0xFF6E6E73);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFF98989F);
}

abstract class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}
