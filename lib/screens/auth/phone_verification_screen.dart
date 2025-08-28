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
import 'universal_otp_verification_screen.dart';

class PhoneVerificationScreen extends StatefulWidget {
  const PhoneVerificationScreen({super.key});

  @override
  State<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  String _selectedCountryCode = 'NZ';

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (_formKey.currentState?.validate() ?? false) {
      final fullPhoneNumber = '+64${_phoneController.text}'; // NZ country code
      context.read<AuthBloc>().add(
        VerifyPhoneRequested(phoneNumber: fullPhoneNumber),
      );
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
              ),
            );
          } else if (state is AuthPhoneVerificationPending) {
            // Navigate to phone OTP verification using UniversalOtpVerificationScreen
            SmoothNavigator.slideToPage(
              context,
              UniversalOtpVerificationScreen(
                contactInfo: state.phoneNumber,
                verificationType: OtpVerificationType.phone,
                isSignUp: true,
              ),
              replace: true,
              direction: SlideDirection.rightToLeft,
            );
          }
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.space24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: DesignTokens.space32),

                  // Title
                  Text(
                    'Secure Your Account',
                    style: AppTextStyles.h3,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: DesignTokens.space16),

                  // Subtitle
                  Text(
                    'Please enter your mobile number. We\'ll send\nyou a code to make sure it\'s you',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: DesignTokens.space48),

                  // Phone Number Label
                  Text(
                    'Phone Number',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: DesignTokens.space8),

                  // Phone Number Input with Country Code
                  Row(
                    children: [
                      // Country Code Dropdown
                      Container(
                        height: 56, // Match CustomTextField height
                        padding: const EdgeInsets.symmetric(
                          horizontal: DesignTokens.space12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(
                            DesignTokens.borderRadius12,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedCountryCode,
                            items: const [
                              DropdownMenuItem(value: 'NZ', child: Text('NZ')),
                              DropdownMenuItem(value: 'AU', child: Text('AU')),
                              DropdownMenuItem(value: 'US', child: Text('US')),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedCountryCode = value!;
                              });
                            },
                          ),
                        ),
                      ),

                      const SizedBox(width: DesignTokens.space12),

                      // Phone Number Field
                      Expanded(
                        child: CustomTextField(
                          controller: _phoneController,
                          hintText: '21 123 4567',
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Phone number is required';
                            }
                            if (value.length < 8) {
                              return 'Please enter a valid phone number';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: DesignTokens.space48),

                  // Send Code Button
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      return CustomButton(
                        text: 'Send Code',
                        onPressed: state is AuthLoading ? null : _sendCode,
                        isLoading: state is AuthLoading,
                      );
                    },
                  ),

                  const Spacer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
