import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/design_system/design_tokens.dart';
import '../../core/navigation/custom_page_routes.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../services/biometric_service.dart';
import 'universal_otp_verification_screen.dart';
import 'create_account_screen.dart';
import '../main/main_screen.dart';

enum SignInMode { email, phone }

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  SignInMode _signInMode = SignInMode.email;
  bool _showBiometric = false;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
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

    // Show biometric after a delay
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _showBiometric = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _signIn() {
    if (_formKey.currentState?.validate() ?? false) {
      final contactInfo = _signInMode == SignInMode.email
          ? _emailController.text.trim()
          : _phoneController.text.trim();

      // Trigger OTP-only sign-in
      if (_signInMode == SignInMode.email) {
        context.read<AuthBloc>().add(
          SignInWithOtpRequested(email: contactInfo),
        );
      } else {
        context.read<AuthBloc>().add(
          SignInWithPhoneOtpRequested(phoneNumber: contactInfo),
        );
      }
    }
  }

  void _toggleSignInMode() {
    setState(() {
      _signInMode = _signInMode == SignInMode.email
          ? SignInMode.phone
          : SignInMode.email;
    });
  }

  void _handleBiometricAuth() async {
    try {
      final result = await BiometricService.authenticate(
        localizedReason: 'Please authenticate to access your account',
      );

      if (!mounted) return;

      if (result.isSuccess) {
        // Simulate successful biometric login
        // In a real app, you'd validate the user's stored credentials
        SmoothNavigator.fadeToPage(
          context,
          const MainScreen(),
          replace: true,
          duration: const Duration(milliseconds: 600),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Biometric authentication failed'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
          ),
        ),
      );
    }
  }

  void _handleGoogleSignIn() {
    // TODO: Implement Google Sign-In
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Google Sign-In not implemented yet'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false, // Remove back button
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          } else if (state is AuthEmailVerificationPending) {
            // Navigate to email OTP verification
            SmoothNavigator.slideToPage(
              context,
              UniversalOtpVerificationScreen(
                contactInfo: state.email,
                verificationType: OtpVerificationType.email,
                isSignUp: false,
              ),
              direction: SlideDirection.rightToLeft,
            );
          } else if (state is AuthPhoneVerificationPending) {
            // Navigate to phone OTP verification
            SmoothNavigator.slideToPage(
              context,
              UniversalOtpVerificationScreen(
                contactInfo: state.phoneNumber,
                verificationType: OtpVerificationType.phone,
                isSignUp: false,
              ),
              direction: SlideDirection.rightToLeft,
            );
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
          minimum: const EdgeInsets.only(
            top: 8.0,
            bottom: 16.0,
            left: 16.0,
            right: 16.0,
          ),
          child: AnimatedBuilder(
            animation: _fadeAnimation,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DesignTokens.space24,
                      vertical: DesignTokens.space16,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Back button
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                Icons.arrow_back,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),

                          const SizedBox(height: DesignTokens.space16),

                          // Logo
                          Center(
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Center(
                                child: Text(
                                  'Ag',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: DesignTokens.space32),

                          // Title
                          Text(
                            'Sign In',
                            style: AppTextStyles.h3,
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: DesignTokens.space32),

                          // Toggle buttons for Email/Phone
                          _buildToggleButtons(),

                          const SizedBox(height: DesignTokens.space32),

                          // Input field based on mode
                          _buildInputField(),

                          const SizedBox(height: DesignTokens.space32),

                          // Send OTP Button
                          BlocBuilder<AuthBloc, AuthState>(
                            builder: (context, state) {
                              return CustomButton(
                                text: 'Send Verification Code',
                                onPressed: state is AuthLoading
                                    ? null
                                    : _signIn,
                                isLoading: state is AuthLoading,
                              );
                            },
                          ),

                          const SizedBox(height: DesignTokens.space24),

                          // Sign Up Link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Don't have an account? ",
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  SmoothNavigator.slideToPage(
                                    context,
                                    const CreateAccountScreen(),
                                    replace: true,
                                    direction: SlideDirection.rightToLeft,
                                  );
                                },
                                child: Text(
                                  'Create Account',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: DesignTokens.space32),

                          // Social Login Options
                          _buildSocialLoginOptions(),

                          // Biometric Authentication (shown with animation)
                          if (_showBiometric) _buildBiometricAuth(),

                          const SizedBox(height: DesignTokens.space24),
                        ],
                      ),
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

  Widget _buildToggleButtons() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _toggleSignInMode(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  vertical: DesignTokens.space12,
                  horizontal: DesignTokens.space16,
                ),
                decoration: BoxDecoration(
                  color: _signInMode == SignInMode.email
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(
                    DesignTokens.borderRadius12,
                  ),
                ),
                child: Text(
                  'Login with Email',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: _signInMode == SignInMode.email
                        ? AppColors.white
                        : AppColors.textSecondary,
                    fontWeight: _signInMode == SignInMode.email
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _toggleSignInMode(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  vertical: DesignTokens.space12,
                  horizontal: DesignTokens.space16,
                ),
                decoration: BoxDecoration(
                  color: _signInMode == SignInMode.phone
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(
                    DesignTokens.borderRadius12,
                  ),
                ),
                child: Text(
                  'Login with Number',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: _signInMode == SignInMode.phone
                        ? AppColors.white
                        : AppColors.textSecondary,
                    fontWeight: _signInMode == SignInMode.phone
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Field label
        Text(
          _signInMode == SignInMode.email ? 'Email Address' : 'Phone Number',
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: DesignTokens.space8),

        // Input field
        CustomTextField(
          controller: _signInMode == SignInMode.email
              ? _emailController
              : _phoneController,
          hintText: _signInMode == SignInMode.email
              ? 'Enter Email Address'
              : '+1 (555) 123-4567',
          keyboardType: _signInMode == SignInMode.email
              ? TextInputType.emailAddress
              : TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return _signInMode == SignInMode.email
                  ? 'Email is required'
                  : 'Phone number is required';
            }
            if (_signInMode == SignInMode.email && !value.contains('@')) {
              return 'Please enter a valid email';
            }
            if (_signInMode == SignInMode.phone && value.length < 10) {
              return 'Please enter a valid phone number';
            }
            return null;
          },
        ),

        const SizedBox(height: DesignTokens.space16),

        // Info text
        Container(
          padding: const EdgeInsets.all(DesignTokens.space12),
          decoration: BoxDecoration(
            color: AppColors.primaryExtraLight,
            borderRadius: BorderRadius.circular(DesignTokens.borderRadius8),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.primary, size: 16),
              const SizedBox(width: DesignTokens.space8),
              Expanded(
                child: Text(
                  'We\'ll send you a verification code to login',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSocialLoginOptions() {
    return Column(
      children: [
        // Google Sign-In Button
        CustomButton(
          text: 'Login with Google',
          variant: ButtonVariant.outline,
          onPressed: _handleGoogleSignIn,
          icon: const Icon(
            Icons.g_mobiledata,
            color: AppColors.primary,
            size: 24,
          ),
        ),

        const SizedBox(height: DesignTokens.space16),

        // Fingerprint Button
        CustomButton(
          text: 'Login with Fingerprint',
          variant: ButtonVariant.outline,
          onPressed: _handleBiometricAuth,
          icon: const Icon(
            Icons.fingerprint,
            color: AppColors.primary,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildBiometricAuth() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(top: DesignTokens.space24),
      padding: const EdgeInsets.all(DesignTokens.space24),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(DesignTokens.borderRadius16),
        boxShadow: DesignTokens.shadowSmall,
      ),
      child: Column(
        children: [
          // Fingerprint Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.fingerprint,
              size: 40,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: DesignTokens.space16),

          // Title
          Text(
            'Biometric Sign In.',
            style: AppTextStyles.h4.copyWith(color: AppColors.textPrimary),
          ),

          const SizedBox(height: DesignTokens.space8),

          // Subtitle
          Text(
            'Scan fingerprint to login.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
