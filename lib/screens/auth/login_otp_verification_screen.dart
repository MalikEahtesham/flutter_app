import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/design_system/design_tokens.dart';
import '../../core/navigation/custom_page_routes.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';
import '../../widgets/otp_input_field.dart';
import '../../widgets/custom_button.dart';
import '../main/main_screen.dart';

class LoginOtpVerificationScreen extends StatefulWidget {
  final String contactInfo;
  final bool isEmail;

  const LoginOtpVerificationScreen({
    super.key,
    required this.contactInfo,
    required this.isEmail,
  });

  @override
  State<LoginOtpVerificationScreen> createState() =>
      _LoginOtpVerificationScreenState();
}

class _LoginOtpVerificationScreenState extends State<LoginOtpVerificationScreen>
    with TickerProviderStateMixin {
  String _otpCode = '';
  bool _isResending = false;
  int _resendCountdown = 0;
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startResendCountdown();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    // Start animations
    _fadeController.forward();
    _slideController.forward();
  }

  void _startResendCountdown() {
    setState(() {
      _resendCountdown = 60;
    });

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() {
          _resendCountdown--;
        });
        return _resendCountdown > 0;
      }
      return false;
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocusNode.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _verifyOtp() {
    if (_otpCode.length == 6) {
      if (widget.isEmail) {
        context.read<AuthBloc>().add(VerifyEmailRequested(otp: _otpCode));
      } else {
        context.read<AuthBloc>().add(VerifyPhoneOtpRequested(otp: _otpCode));
      }
    }
  }

  void _resendOtp() async {
    if (_resendCountdown > 0) return;

    setState(() {
      _isResending = true;
    });

    try {
      // Simulate resend OTP
      await Future.delayed(const Duration(seconds: 2));
      _startResendCountdown();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'OTP sent to ${widget.contactInfo}',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isResending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    DesignTokens.borderRadius12,
                  ),
                ),
              ),
            );
          } else if (state is AuthAuthenticated) {
            SmoothNavigator.fadeToPage(
              context,
              const MainScreen(),
              replace: true,
              duration: const Duration(milliseconds: 600),
            );
          }
        },
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _fadeAnimation,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(DesignTokens.space24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: DesignTokens.space32),

                        // Header
                        Text(
                          'Verify ${widget.isEmail ? 'Email' : 'Phone'}',
                          style: AppTextStyles.h2,
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: DesignTokens.space16),

                        Text(
                          'Enter the 6-digit code sent to\n${widget.contactInfo}',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: DesignTokens.space48),

                        // OTP Input
                        OtpInputField(
                          controller: _otpController,
                          focusNode: _otpFocusNode,
                          onChanged: (value) {
                            setState(() {
                              _otpCode = value;
                            });
                          },
                          onCompleted: (value) {
                            setState(() {
                              _otpCode = value;
                            });
                            _verifyOtp();
                          },
                        ),

                        const SizedBox(height: DesignTokens.space32),

                        // Verify Button
                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {
                            return CustomButton(
                              text: 'Verify & Login',
                              onPressed:
                                  _otpCode.length == 6 && state is! AuthLoading
                                  ? _verifyOtp
                                  : null,
                              isLoading: state is AuthLoading,
                            );
                          },
                        ),

                        const SizedBox(height: DesignTokens.space24),

                        // Resend OTP
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Didn't receive the code? ",
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            TextButton(
                              onPressed: _resendCountdown == 0 && !_isResending
                                  ? _resendOtp
                                  : null,
                              child: _isResending
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              AppColors.primary,
                                            ),
                                      ),
                                    )
                                  : Text(
                                      _resendCountdown > 0
                                          ? 'Resend in ${_resendCountdown}s'
                                          : 'Resend',
                                      style: AppTextStyles.labelMedium.copyWith(
                                        color: _resendCountdown == 0
                                            ? AppColors.primary
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                            ),
                          ],
                        ),

                        const Spacer(),

                        // Help text
                        Container(
                          padding: const EdgeInsets.all(DesignTokens.space16),
                          decoration: BoxDecoration(
                            color: AppColors.primaryExtraLight,
                            borderRadius: BorderRadius.circular(
                              DesignTokens.borderRadius12,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: AppColors.primary,
                                size: 20,
                              ),
                              const SizedBox(width: DesignTokens.space12),
                              Expanded(
                                child: Text(
                                  'For testing, you can use 123456 as the OTP code',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: DesignTokens.space24),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
