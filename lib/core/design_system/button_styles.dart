import 'package:flutter/material.dart';
import 'design_tokens.dart';

/// Button Styles based on the design system
class AppButtonStyles {
  
  // ============================================================================
  // PRIMARY BUTTONS (Green variants from design system)
  // ============================================================================
  
  /// Primary Button - Main green button
  static ButtonStyle get primary => ElevatedButton.styleFrom(
    backgroundColor: DesignTokens.kiwi,
    foregroundColor: DesignTokens.airWhite,
    elevation: 0,
    shadowColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(DesignTokens.radiusMedium),
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: DesignTokens.space24,
      vertical: DesignTokens.space16,
    ),
    textStyle: const TextStyle(
      fontSize: 16,
      fontWeight: DesignTokens.semiBold,
      height: 1.2,
    ),
    minimumSize: const Size(120, 48),
  );
  
  /// Primary Button Large
  static ButtonStyle get primaryLarge => primary.copyWith(
    padding: WidgetStateProperty.all(
      const EdgeInsets.symmetric(
        horizontal: DesignTokens.space32,
        vertical: DesignTokens.space20,
      ),
    ),
    textStyle: WidgetStateProperty.all(
      const TextStyle(
        fontSize: 18,
        fontWeight: DesignTokens.semiBold,
        height: 1.2,
      ),
    ),
    minimumSize: WidgetStateProperty.all(const Size(140, 56)),
  );
  
  /// Primary Button Small
  static ButtonStyle get primarySmall => primary.copyWith(
    padding: WidgetStateProperty.all(
      const EdgeInsets.symmetric(
        horizontal: DesignTokens.space16,
        vertical: DesignTokens.space12,
      ),
    ),
    textStyle: WidgetStateProperty.all(
      const TextStyle(
        fontSize: 14,
        fontWeight: DesignTokens.semiBold,
        height: 1.2,
      ),
    ),
    minimumSize: WidgetStateProperty.all(const Size(100, 40)),
  );
  
  // ============================================================================
  // SECONDARY BUTTONS
  // ============================================================================
  
  /// Secondary Button - Outlined style
  static ButtonStyle get secondary => OutlinedButton.styleFrom(
    foregroundColor: DesignTokens.kiwi,
    backgroundColor: Colors.transparent,
    side: const BorderSide(color: DesignTokens.kiwi, width: 1.5),
    elevation: 0,
    shadowColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(DesignTokens.radiusMedium),
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: DesignTokens.space24,
      vertical: DesignTokens.space16,
    ),
    textStyle: const TextStyle(
      fontSize: 16,
      fontWeight: DesignTokens.semiBold,
      height: 1.2,
    ),
    minimumSize: const Size(120, 48),
  );
  
  /// Ghost Button - Text only
  static ButtonStyle get ghost => TextButton.styleFrom(
    foregroundColor: DesignTokens.kiwi,
    backgroundColor: Colors.transparent,
    elevation: 0,
    shadowColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(DesignTokens.radiusMedium),
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: DesignTokens.space20,
      vertical: DesignTokens.space12,
    ),
    textStyle: const TextStyle(
      fontSize: 16,
      fontWeight: DesignTokens.semiBold,
      height: 1.2,
    ),
    minimumSize: const Size(80, 40),
  );
  
  // ============================================================================
  // SPECIALIZED BUTTONS
  // ============================================================================
  
  /// Floating Action Button Style
  static ButtonStyle get fab => ElevatedButton.styleFrom(
    backgroundColor: DesignTokens.kiwi,
    foregroundColor: DesignTokens.airWhite,
    elevation: 6,
    shadowColor: DesignTokens.kiwi.withValues(alpha: 0.3),
    shape: const CircleBorder(),
    padding: const EdgeInsets.all(DesignTokens.space16),
    minimumSize: const Size(56, 56),
  );
  
  /// Icon Button Style
  static ButtonStyle get iconButton => IconButton.styleFrom(
    foregroundColor: DesignTokens.textRegular,
    backgroundColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(DesignTokens.radiusSmall),
    ),
    padding: const EdgeInsets.all(DesignTokens.space8),
    minimumSize: const Size(40, 40),
  );
  
  /// Chip Button Style (for tags/categories)
  static ButtonStyle get chip => ElevatedButton.styleFrom(
    backgroundColor: DesignTokens.kiwiExtraLight,
    foregroundColor: DesignTokens.kiwi,
    elevation: 0,
    shadowColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(DesignTokens.radiusXLarge),
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: DesignTokens.space16,
      vertical: DesignTokens.space8,
    ),
    textStyle: const TextStyle(
      fontSize: 14,
      fontWeight: DesignTokens.medium,
      height: 1.2,
    ),
    minimumSize: const Size(60, 32),
  );
  
  // ============================================================================
  // BUTTON VARIANTS WITH DIFFERENT STATES
  // ============================================================================
  
  /// Disabled Button Style
  static ButtonStyle get disabled => ElevatedButton.styleFrom(
    backgroundColor: DesignTokens.stoneGrey,
    foregroundColor: DesignTokens.textExtraLight,
    elevation: 0,
    shadowColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(DesignTokens.radiusMedium),
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: DesignTokens.space24,
      vertical: DesignTokens.space16,
    ),
    textStyle: const TextStyle(
      fontSize: 16,
      fontWeight: DesignTokens.regular,
      height: 1.2,
    ),
    minimumSize: const Size(120, 48),
  );
  
  /// Success Button Style
  static ButtonStyle get success => primary.copyWith(
    backgroundColor: WidgetStateProperty.all(DesignTokens.success),
  );
  
  /// Warning Button Style
  static ButtonStyle get warning => primary.copyWith(
    backgroundColor: WidgetStateProperty.all(DesignTokens.warning),
  );
  
  /// Error Button Style
  static ButtonStyle get error => primary.copyWith(
    backgroundColor: WidgetStateProperty.all(DesignTokens.error),
  );
}
