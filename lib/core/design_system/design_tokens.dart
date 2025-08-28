import 'package:flutter/material.dart';

/// Design System Tokens based on the provided design constraints
/// This file contains all the design tokens including colors, typography, spacing, etc.
class DesignTokens {
  
  // ============================================================================
  // COLORS - Based on Design System Specifications
  // ============================================================================
  
  /// Primary Green Color Palette
  static const Color kiwi = Color(0xFF6BA86F); // Kiwi Green
  static const Color kiwiDark = Color(0xFF5A9A5E); // Kiwi Green (Dark)
  static const Color kiwiMedium = Color(0xFF8BC34A); // Kiwi Green (Medium) 
  static const Color kiwiLight = Color(0xFFB8E6B8); // Kiwi Green (Light)
  static const Color kiwiExtraLight = Color(0xFFE8F5E8); // Kiwi Green (Extra Light)
  
  /// Neutral Color Palette
  static const Color airWhite = Color(0xFFFFFFFF); // Air White
  static const Color background = Color(0xFFF4F4F2); // Background
  static const Color stoneGrey = Color(0xFFE5E5E5); // Stone Grey
  static const Color darkBackground = Color(0xFF343434); // Dark Background
  
  /// Text Colors (Based on DM Sans Typography)
  static const Color textExtraLight = Color(0xFF9E9E9E); // 18px ExtraLight
  static const Color textRegular = Color(0xFF757575); // 18px Regular
  static const Color textBold = Color(0xFF2E2E2E); // 18px Bold
  
  /// Additional Text Colors
  static const Color textExtraLight20 = Color(0xFFBDBDBD); // 20px ExtraLight
  static const Color textRegular20 = Color(0xFF616161); // 20px Regular
  static const Color textBold20 = Color(0xFF212121); // 20px Bold
  
  /// Semantic Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);
  
  // ============================================================================
  // TYPOGRAPHY - DM Sans Font Family with Design System Weights
  // ============================================================================
  
  /// Font Family
  static const String fontFamily = 'DM Sans';
  
  /// Font Weights (Based on Design System)
  static const FontWeight extraLight = FontWeight.w200; // ExtraLight
  static const FontWeight regular = FontWeight.w400; // Regular
  static const FontWeight medium = FontWeight.w500; // Medium
  static const FontWeight semiBold = FontWeight.w600; // SemiBold
  static const FontWeight bold = FontWeight.w700; // Bold
  
  /// Typography Scale (18px variants)
  static const TextStyle text18ExtraLight = TextStyle(
    fontSize: 18,
    fontWeight: extraLight,
    color: textExtraLight,
    height: 1.5,
  );
  
  static const TextStyle text18Regular = TextStyle(
    fontSize: 18,
    fontWeight: regular,
    color: textRegular,
    height: 1.5,
  );
  
  static const TextStyle text18Bold = TextStyle(
    fontSize: 18,
    fontWeight: bold,
    color: textBold,
    height: 1.4,
  );
  
  /// Typography Scale (20px variants)
  static const TextStyle text20ExtraLight = TextStyle(
    fontSize: 20,
    fontWeight: extraLight,
    color: textExtraLight20,
    height: 1.4,
  );
  
  static const TextStyle text20Regular = TextStyle(
    fontSize: 20,
    fontWeight: regular,
    color: textRegular20,
    height: 1.4,
  );
  
  static const TextStyle text20Bold = TextStyle(
    fontSize: 20,
    fontWeight: bold,
    color: textBold20,
    height: 1.3,
  );
  
  // ============================================================================
  // SPACING SYSTEM
  // ============================================================================
  
  /// Spacing Scale
  static const double space4 = 4.0;
  static const double space6 = 6.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space20 = 20.0;
  static const double space24 = 24.0;
  static const double space32 = 32.0;
  static const double space40 = 40.0;
  static const double space48 = 48.0;
  static const double space64 = 64.0;
  
  // ============================================================================
  // BORDER RADIUS
  // ============================================================================

  static const double borderRadius8 = 8.0;
  static const double borderRadius12 = 12.0;
  static const double borderRadius16 = 16.0;
  static const double borderRadius20 = 20.0;

  // Legacy names for backward compatibility
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 20.0;
  
  // ============================================================================
  // SHADOWS
  // ============================================================================
  
  static const List<BoxShadow> shadowSmall = [
    BoxShadow(
      color: Color(0x0A000000), // 4% opacity
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];
  
  static const List<BoxShadow> shadowMedium = [
    BoxShadow(
      color: Color(0x14000000), // 8% opacity
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];
  
  static const List<BoxShadow> shadowLarge = [
    BoxShadow(
      color: Color(0x1F000000), // 12% opacity
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
  ];
}
