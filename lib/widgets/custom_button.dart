import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/design_system/design_tokens.dart';

enum ButtonVariant { primary, secondary, outline, text }

enum ButtonSize { small, medium, large }

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final ButtonSize size;
  final bool isLoading;
  final Widget? icon;
  final bool fullWidth;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.large,
    this.isLoading = false,
    this.icon,
    this.fullWidth = true,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      setState(() => _isPressed = true);
      _animationController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (_isPressed) {
      setState(() => _isPressed = false);
      _animationController.reverse();
    }
  }

  void _handleTapCancel() {
    if (_isPressed) {
      setState(() => _isPressed = false);
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null && !widget.isLoading;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: _handleTapDown,
            onTapUp: _handleTapUp,
            onTapCancel: _handleTapCancel,
            onTap: isEnabled ? widget.onPressed : null,
            child: SizedBox(
              width: widget.fullWidth ? double.infinity : null,
              height: _getHeight(),
              child: Container(
                decoration: BoxDecoration(
                  color: _getBackgroundColor(),
                  borderRadius: BorderRadius.circular(_getBorderRadius()),
                  border: _getBorderSide() != BorderSide.none
                      ? Border.fromBorderSide(_getBorderSide())
                      : null,
                  boxShadow: _get3DShadows(),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_getBorderRadius()),
                  ),
                  padding: _getPadding(),
                  child: widget.isLoading
                      ? Center(
                          child: SizedBox(
                            width: _getLoadingSize(),
                            height: _getLoadingSize(),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _getForegroundColor(),
                              ),
                            ),
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (widget.icon != null) ...[
                              widget.icon!,
                              const SizedBox(width: DesignTokens.space8),
                            ],
                            Text(widget.text, style: _getTextStyle()),
                          ],
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double _getHeight() {
    switch (widget.size) {
      case ButtonSize.small:
        return 36;
      case ButtonSize.medium:
        return 44;
      case ButtonSize.large:
        return 56;
    }
  }

  Color _getBackgroundColor() {
    switch (widget.variant) {
      case ButtonVariant.primary:
        return _isPressed
            ? AppColors.primary.withValues(alpha: 0.9)
            : AppColors.primary;
      case ButtonVariant.secondary:
        return _isPressed
            ? AppColors.backgroundSecondary.withValues(alpha: 0.9)
            : AppColors.backgroundSecondary;
      case ButtonVariant.outline:
        return _isPressed
            ? AppColors.primary.withValues(alpha: 0.1)
            : Colors.transparent;
      case ButtonVariant.text:
        return _isPressed
            ? AppColors.primary.withValues(alpha: 0.1)
            : Colors.transparent;
    }
  }

  Color _getForegroundColor() {
    switch (widget.variant) {
      case ButtonVariant.primary:
        return AppColors.white;
      case ButtonVariant.secondary:
        return AppColors.textPrimary;
      case ButtonVariant.outline:
        return AppColors.primary;
      case ButtonVariant.text:
        return AppColors.primary;
    }
  }

  double _getBorderRadius() {
    switch (widget.size) {
      case ButtonSize.small:
        return DesignTokens.borderRadius8;
      case ButtonSize.medium:
        return DesignTokens.borderRadius12;
      case ButtonSize.large:
        return DesignTokens.borderRadius12;
    }
  }

  BorderSide _getBorderSide() {
    switch (widget.variant) {
      case ButtonVariant.outline:
        return const BorderSide(color: AppColors.primary, width: 1);
      default:
        return BorderSide.none;
    }
  }

  EdgeInsets _getPadding() {
    switch (widget.size) {
      case ButtonSize.small:
        return const EdgeInsets.symmetric(
          horizontal: DesignTokens.space12,
          vertical: DesignTokens.space8,
        );
      case ButtonSize.medium:
        return const EdgeInsets.symmetric(
          horizontal: DesignTokens.space16,
          vertical: DesignTokens.space12,
        );
      case ButtonSize.large:
        return const EdgeInsets.symmetric(
          horizontal: DesignTokens.space20,
          vertical: DesignTokens.space16,
        );
    }
  }

  double _getLoadingSize() {
    switch (widget.size) {
      case ButtonSize.small:
        return 16;
      case ButtonSize.medium:
        return 20;
      case ButtonSize.large:
        return 24;
    }
  }

  TextStyle _getTextStyle() {
    switch (widget.size) {
      case ButtonSize.small:
        return AppTextStyles.labelSmall.copyWith(
          fontWeight: FontWeight.w600,
          color: _getForegroundColor(),
        );
      case ButtonSize.medium:
        return AppTextStyles.labelMedium.copyWith(
          fontWeight: FontWeight.w600,
          color: _getForegroundColor(),
        );
      case ButtonSize.large:
        return AppTextStyles.labelLarge.copyWith(
          fontWeight: FontWeight.w600,
          color: _getForegroundColor(),
        );
    }
  }

  List<BoxShadow> _get3DShadows() {
    if (!_isPressed) {
      switch (widget.variant) {
        case ButtonVariant.primary:
          return [
            // Main depth shadow
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.25),
              blurRadius: 12,
              offset: const Offset(0, 6),
              spreadRadius: 0,
            ),
            // Subtle inner shadow for depth
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.15),
              blurRadius: 6,
              offset: const Offset(0, 3),
              spreadRadius: -2,
            ),
          ];
        case ButtonVariant.secondary:
          return [
            // Soft shadow for secondary buttons
            BoxShadow(
              color: AppColors.grey.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: AppColors.grey.withValues(alpha: 0.08),
              blurRadius: 4,
              offset: const Offset(0, 2),
              spreadRadius: -1,
            ),
          ];
        case ButtonVariant.outline:
          return [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 3),
              spreadRadius: 0,
            ),
          ];
        case ButtonVariant.text:
          return [];
      }
    } else {
      // Pressed state - minimal shadow for pressed effect
      switch (widget.variant) {
        case ButtonVariant.primary:
          return [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
              spreadRadius: -1,
            ),
          ];
        case ButtonVariant.secondary:
          return [
            BoxShadow(
              color: AppColors.grey.withValues(alpha: 0.1),
              blurRadius: 3,
              offset: const Offset(0, 1),
              spreadRadius: -1,
            ),
          ];
        case ButtonVariant.outline:
          return [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
              spreadRadius: 0,
            ),
          ];
        case ButtonVariant.text:
          return [];
      }
    }
  }
}
