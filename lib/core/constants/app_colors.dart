import 'package:flutter/material.dart';
import '../design_system/design_tokens.dart';

class AppColors {
  // Primary Green Colors (from design system)
  static const Color primary = Color.fromARGB(255, 94, 212, 98); // User's preferred green
  static const Color primaryDark = DesignTokens.kiwiDark;
  static const Color primaryMedium = DesignTokens.kiwiMedium;
  static const Color primaryLight = DesignTokens.kiwiLight;
  static const Color primaryExtraLight = DesignTokens.kiwiExtraLight;

  static const MaterialColor primarySwatch = Colors.green;

  // Background Colors (from design system)
  static const Color background = DesignTokens.background;
  static const Color backgroundSecondary = DesignTokens.stoneGrey;
  static const Color cardBackground = DesignTokens.airWhite;
  static const Color white = DesignTokens.airWhite;

  // Neutral Colors (from design system)
  static const Color airWhite = DesignTokens.airWhite;
  static const Color backgroundGrey = DesignTokens.background;
  static const Color stoneGrey = DesignTokens.stoneGrey;
  static const Color darkBackground = DesignTokens.darkBackground;

  // Text Colors (from design system)
  static const Color textPrimary = DesignTokens.textBold;
  static const Color textSecondary = DesignTokens.textRegular;
  static const Color textLight = DesignTokens.textExtraLight;

  // Additional Colors
  static const Color grey = DesignTokens.textRegular;
  static const Color lightGrey = DesignTokens.stoneGrey;
  static const Color border = DesignTokens.stoneGrey;
  static const Color black12 = Colors.black12;
  static const Color red = Colors.red;
  static const Color success = DesignTokens.success;
  static const Color warning = DesignTokens.warning;
  static const Color error = DesignTokens.error;
  static const Color info = DesignTokens.info;
}
