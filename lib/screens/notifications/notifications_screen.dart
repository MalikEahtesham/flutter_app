import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/design_system/design_tokens.dart';
import '../../widgets/custom_card.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Notifications',
          style: AppTextStyles.h5.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              // Mark all as read
            },
            child: Text(
              'Mark all read',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(DesignTokens.space16),
        children: [
          // Today Section
          _buildSectionHeader('Today'),
          const SizedBox(height: DesignTokens.space12),
          
          _buildNotificationItem(
            icon: Icons.local_hospital,
            iconColor: AppColors.primary,
            title: 'Appointment Reminder',
            message: 'Your appointment with Dr. Sarah Johnson is tomorrow at 2:00 PM',
            time: '2 hours ago',
            isUnread: true,
          ),
          
          const SizedBox(height: DesignTokens.space12),
          
          _buildNotificationItem(
            icon: Icons.receipt_long,
            iconColor: AppColors.success,
            title: 'Prescription Ready',
            message: 'Your prescription for blood pressure medication is ready for pickup',
            time: '4 hours ago',
            isUnread: true,
          ),
          
          const SizedBox(height: DesignTokens.space24),
          
          // Yesterday Section
          _buildSectionHeader('Yesterday'),
          const SizedBox(height: DesignTokens.space12),
          
          _buildNotificationItem(
            icon: Icons.verified_user,
            iconColor: AppColors.success,
            title: 'Identity Verified',
            message: 'Your identity verification has been completed successfully',
            time: '1 day ago',
            isUnread: false,
          ),
          
          const SizedBox(height: DesignTokens.space12),
          
          _buildNotificationItem(
            icon: Icons.calendar_today,
            iconColor: AppColors.primary,
            title: 'Appointment Confirmed',
            message: 'Your appointment with Dr. Sarah Johnson has been confirmed',
            time: '1 day ago',
            isUnread: false,
          ),
          
          const SizedBox(height: DesignTokens.space24),
          
          // This Week Section
          _buildSectionHeader('This Week'),
          const SizedBox(height: DesignTokens.space12),
          
          _buildNotificationItem(
            icon: Icons.health_and_safety,
            iconColor: AppColors.warning,
            title: 'Health Reminder',
            message: 'Don\'t forget to take your daily medication',
            time: '3 days ago',
            isUnread: false,
          ),
          
          const SizedBox(height: DesignTokens.space12),
          
          _buildNotificationItem(
            icon: Icons.update,
            iconColor: AppColors.textSecondary,
            title: 'App Update Available',
            message: 'A new version of the app is available with improved features',
            time: '5 days ago',
            isUnread: false,
          ),
          
          const SizedBox(height: DesignTokens.space12),
          
          _buildNotificationItem(
            icon: Icons.security,
            iconColor: AppColors.primary,
            title: 'Security Alert',
            message: 'Your account was accessed from a new device',
            time: '6 days ago',
            isUnread: false,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTextStyles.h6.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required String time,
    required bool isUnread,
  }) {
    return CustomCard(
      padding: const EdgeInsets.all(DesignTokens.space16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 20,
            ),
          ),
          
          const SizedBox(width: DesignTokens.space12),
          
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: isUnread ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (isUnread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                
                const SizedBox(height: DesignTokens.space4),
                
                Text(
                  message,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                
                const SizedBox(height: DesignTokens.space8),
                
                Text(
                  time,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
