import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/design_system/design_tokens.dart';
import '../../core/navigation/custom_page_routes.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';
import '../../widgets/custom_button.dart';
import '../main/main_screen.dart';
import 'phone_verification_screen.dart';

enum OtpVerificationType { email, phone }

class UniversalOtpVerificationScreen extends StatefulWidget {
  final String contactInfo; // Email or phone number
  final OtpVerificationType verificationType;
  final bool isSignUp; // true for sign up flow, false for sign in flow

  const UniversalOtpVerificationScreen({
    super.key,
    required this.contactInfo,
    required this.verificationType,
    this.isSignUp = false,
  });

  @override
  State<UniversalOtpVerificationScreen> createState() =>
      _UniversalOtpVerificationScreenState();
}

class _UniversalOtpVerificationScreenState
    extends State<UniversalOtpVerificationScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  // State guards to prevent authentication loops
  bool _isNavigating = false;
  bool _hasHandledKycPending = false;

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _otpCode {
    return _otpControllers.map((controller) => controller.text).join();
  }

  void _verifyOtp() {
    print(
      'DEBUG: _verifyOtp called with OTP: $_otpCode (length: ${_otpCode.length})',
    );
    if (_otpCode.length == 6) {
      if (widget.verificationType == OtpVerificationType.email) {
        print('DEBUG: Sending VerifyEmailRequested event with OTP: $_otpCode');
        context.read<AuthBloc>().add(VerifyEmailRequested(otp: _otpCode));
      } else {
        print(
          'DEBUG: Sending VerifyPhoneOtpRequested event with OTP: $_otpCode',
        );
        context.read<AuthBloc>().add(VerifyPhoneOtpRequested(otp: _otpCode));
      }
    } else {
      print(
        'DEBUG: OTP length is ${_otpCode.length}, expected 6. Not sending verification request.',
      );
    }
  }

  void _resendOtp() {
    print('DEBUG: _resendOtp called for ${widget.verificationType}');
    if (widget.verificationType == OtpVerificationType.email) {
      print('DEBUG: Sending ResendEmailOtpRequested event');
      context.read<AuthBloc>().add(const ResendEmailOtpRequested());
    } else {
      print('DEBUG: Sending ResendPhoneOtpRequested event');
      context.read<AuthBloc>().add(const ResendPhoneOtpRequested());
    }
  }

  String get _screenTitle {
    return widget.verificationType == OtpVerificationType.email
        ? 'Verify Email'
        : 'Verify Phone';
  }

  String get _instructionText {
    return 'Enter the 6-digit code sent to';
  }

  String get _buttonText {
    return widget.isSignUp ? 'Verify & Continue' : 'Verify & Login';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: false,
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
          print('DEBUG: BlocListener received state: ${state.runtimeType}');
          if (state is AuthError) {
            print('DEBUG: AuthError received: ${state.message}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          } else if (state is AuthSuccess) {
            print('DEBUG: AuthSuccess received: ${state.message}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
              ),
            );
          } else if (state is AuthKycPending) {
            // CRITICAL: Prevent authentication state loop
            if (_hasHandledKycPending || _isNavigating) {
              print(
                'DEBUG: Ignoring duplicate AuthKycPending state to prevent loop',
              );
              return;
            }

            _hasHandledKycPending = true;
            _isNavigating = true;

            print(
              'DEBUG: AuthKycPending received for user: ${state.user.email}',
            );

            // Use post-frame callback to prevent immediate state changes
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;

              // For sign up flow, go to phone number input if email was verified
              if (widget.isSignUp &&
                  widget.verificationType == OtpVerificationType.email) {
                // Navigate to phone number input screen first
                SmoothNavigator.slideToPage(
                  context,
                  const PhoneVerificationScreen(),
                  replace: true,
                  direction: SlideDirection.rightToLeft,
                );
              } else {
                // For sign in flow or phone verification, go to main app
                SmoothNavigator.fadeToPage(
                  context,
                  const MainScreen(),
                  replace: true,
                  duration: const Duration(milliseconds: 500),
                );
              }
            });
          } else if (state is AuthAuthenticated) {
            SmoothNavigator.fadeToPage(
              context,
              const MainScreen(),
              replace: true,
              duration: const Duration(milliseconds: 500),
            );
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(DesignTokens.space24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: DesignTokens.space32),

                // Title
                Text(
                  _screenTitle,
                  style: AppTextStyles.h3.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: DesignTokens.space16),

                // Subtitle
                Column(
                  children: [
                    Text(
                      _instructionText,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: DesignTokens.space4),
                    Text(
                      widget.contactInfo,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),

                const SizedBox(height: DesignTokens.space40),

                // OTP Input Fields (6 digits) - Modern Design
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.space16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (index) {
                      return Container(
                        width: 45,
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            DesignTokens.borderRadius8,
                          ),
                          border: Border.all(
                            color: _otpControllers[index].text.isNotEmpty
                                ? AppColors.primary
                                : AppColors.border,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.grey.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _otpControllers[index],
                          focusNode: _focusNodes[index],
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          maxLength: 1,
                          style: AppTextStyles.h5.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: const InputDecoration(
                            counterText: '',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (value) {
                            setState(() {}); // Update border color

                            if (value.isNotEmpty && index < 5) {
                              _focusNodes[index + 1].requestFocus();
                            } else if (value.isEmpty && index > 0) {
                              _focusNodes[index - 1].requestFocus();
                            }

                            if (_otpCode.length == 6) {
                              _verifyOtp();
                            }
                          },
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: DesignTokens.space24),

                // Testing hint
                Container(
                  padding: const EdgeInsets.all(DesignTokens.space12),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(
                      DesignTokens.borderRadius8,
                    ),
                    border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.success,
                        size: 20,
                      ),
                      const SizedBox(width: DesignTokens.space8),
                      Expanded(
                        child: Text(
                          'For testing: Use OTP "123456" or check console for generated OTP',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.success,
                          ),
                        ),
                      ),
                      const SizedBox(width: DesignTokens.space8),
                      TextButton(
                        onPressed: _fillTestOtp,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignTokens.space8,
                            vertical: DesignTokens.space4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Fill',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: DesignTokens.space32),

                // Didn't receive code section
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
                      onPressed: _resendOtp,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Resend',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: DesignTokens.space32),

                // Verify Button
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return CustomButton(
                      text: _buttonText,
                      onPressed: state is AuthLoading ? null : _verifyOtp,
                      isLoading: state is AuthLoading,
                      variant: ButtonVariant.primary,
                    );
                  },
                ),

                const SizedBox(height: DesignTokens.space32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _fillTestOtp() {
    const testOtp = '123456';
    for (int i = 0; i < 6; i++) {
      _otpControllers[i].text = testOtp[i];
    }
    setState(() {});
    // Auto-verify after filling
    _verifyOtp();
  }
}
