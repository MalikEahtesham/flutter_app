// ignore_for_file: dead_code

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/design_system/design_tokens.dart';
import '../../core/navigation/custom_page_routes.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../auth/identity_verification_screen.dart';

class MyGpScreen extends StatelessWidget {
  const MyGpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        // Check if user is verified
        final isVerified =
            state is AuthAuthenticated &&
            state.user.isEmailVerified &&
            state.user.isPhoneVerified;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              'My GP',
              style: AppTextStyles.h5.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: !isVerified
                ? _buildVerificationRequired(context)
                : _buildGpContent(context),
          ),
        );
      },
    );
  }

  Widget _buildGpContent(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DesignTokens.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Current GP Card
          CustomCard(
            padding: const EdgeInsets.all(DesignTokens.space20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: const Icon(
                        Icons.local_hospital,
                        color: AppColors.primary,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: DesignTokens.space16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dr. Sarah Johnson',
                            style: AppTextStyles.h6.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space4),
                          Text(
                            'General Practitioner',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space4),
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 16,
                              ),
                              const SizedBox(width: DesignTokens.space4),
                              Text(
                                '4.8 (124 reviews)',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: DesignTokens.space20),

                // Contact Information
                _buildInfoRow(
                  Icons.location_on,
                  'Auckland Medical Centre, 123 Queen St',
                ),
                const SizedBox(height: DesignTokens.space12),
                _buildInfoRow(Icons.phone, '+64 9 123 4567'),
                const SizedBox(height: DesignTokens.space12),
                _buildInfoRow(Icons.access_time, 'Mon-Fri: 8:00 AM - 6:00 PM'),

                const SizedBox(height: DesignTokens.space20),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Book Appointment',
                        onPressed: () {
                          // Navigate to booking
                        },
                        variant: ButtonVariant.primary,
                      ),
                    ),
                    const SizedBox(width: DesignTokens.space12),
                    Expanded(
                      child: CustomButton(
                        text: 'Call Now',
                        onPressed: () {
                          // Make phone call
                        },
                        variant: ButtonVariant.secondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: DesignTokens.space24),

          // Recent Appointments
          Text(
            'Recent Appointments',
            style: AppTextStyles.h6.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: DesignTokens.space16),

          _buildAppointmentCard(
            'General Checkup',
            'Dec 15, 2024 at 2:00 PM',
            'Completed',
            AppColors.success,
          ),

          const SizedBox(height: DesignTokens.space12),

          _buildAppointmentCard(
            'Follow-up Consultation',
            'Jan 8, 2025 at 10:30 AM',
            'Upcoming',
            AppColors.primary,
          ),

          const SizedBox(height: DesignTokens.space24),

          // Quick Actions
          Text(
            'Quick Actions',
            style: AppTextStyles.h6.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: DesignTokens.space16),

          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  Icons.receipt_long,
                  'Request Prescription',
                  () {
                    // Handle prescription request
                  },
                ),
              ),
              const SizedBox(width: DesignTokens.space12),
              Expanded(
                child: _buildQuickActionCard(
                  Icons.description,
                  'Medical Certificate',
                  () {
                    // Handle medical certificate
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: DesignTokens.space12),

          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(Icons.chat, 'Send Message', () {
                  // Handle messaging
                }),
              ),
              const SizedBox(width: DesignTokens.space12),
              Expanded(
                child: _buildQuickActionCard(Icons.swap_horiz, 'Change GP', () {
                  // Handle GP change
                }),
              ),
            ],
          ),
        ],
      ),
    );
    // );
  }

  Widget _buildVerificationRequired(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(DesignTokens.space24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Lock Icon
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_outline,
              size: 60,
              color: AppColors.error,
            ),
          ),

          const SizedBox(height: DesignTokens.space32),

          // Title
          Text(
            'Identity Verification Required',
            style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: DesignTokens.space16),

          // Description
          Text(
            'To access GP services, you need to complete your identity verification. This ensures secure access to your medical information.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: DesignTokens.space48),

          // Verify Identity Button
          CustomButton(
            text: 'Verify Identity',
            onPressed: () {
              SmoothNavigator.slideToPage(
                context,
                const IdentityVerificationScreen(),
                direction: SlideDirection.rightToLeft,
              );
            },
          ),

          const SizedBox(height: DesignTokens.space16),

          // Info Card
          Container(
            padding: const EdgeInsets.all(DesignTokens.space16),
            decoration: BoxDecoration(
              color: AppColors.primaryExtraLight,
              borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                const SizedBox(width: DesignTokens.space12),
                Expanded(
                  child: Text(
                    'Identity verification is required for all medical services to ensure patient safety and privacy.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 16),
        const SizedBox(width: DesignTokens.space8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppointmentCard(
    String title,
    String dateTime,
    String status,
    Color statusColor,
  ) {
    return CustomCard(
      padding: const EdgeInsets.all(DesignTokens.space16),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: DesignTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: DesignTokens.space4),
                Text(
                  dateTime,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.space8,
              vertical: DesignTokens.space4,
            ),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(DesignTokens.borderRadius8),
            ),
            child: Text(
              status,
              style: AppTextStyles.bodySmall.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: CustomCard(
        padding: const EdgeInsets.all(DesignTokens.space16),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(icon, color: AppColors.primary, size: 24),
            ),
            const SizedBox(height: DesignTokens.space8),
            Text(
              title,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
