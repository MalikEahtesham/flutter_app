import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/design_system/design_tokens.dart';
import '../../widgets/custom_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.space24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              
              // Logo
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Center(
                    child: Text(
                      'Ag',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: DesignTokens.space32),
              
              // Welcome Text
              Text(
                'Welcome to AgriHealth',
                style: AppTextStyles.h2,
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: DesignTokens.space16),
              
              Text(
                'Your comprehensive healthcare platform for managing medical records, appointments, and wellness.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              
              const Spacer(),
              
              // Sign In Button
              CustomButton(
                text: 'Sign In',
                onPressed: () {
                  Navigator.pushNamed(context, '/sign-in');
                },
              ),
              
              const SizedBox(height: DesignTokens.space16),
              
              // Create Account Button
              CustomButton(
                text: 'Create Account',
                variant: ButtonVariant.outline,
                onPressed: () {
                  Navigator.pushNamed(context, '/sign-up');
                },
              ),

              const SizedBox(height: DesignTokens.space16),

              // Debug OTP Test Button (for development)
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/otp-test');
                },
                child: Text(
                  'Debug: Test OTP',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),

              const SizedBox(height: DesignTokens.space16),
            ],
          ),
        ),
      ),
    );
  }
}
