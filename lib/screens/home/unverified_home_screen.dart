import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/design_system/design_tokens.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/modern_app_header.dart';
import '../../services/wellbeing_service.dart';

class UnverifiedHomeScreen extends StatefulWidget {
  const UnverifiedHomeScreen({super.key});

  @override
  State<UnverifiedHomeScreen> createState() => _UnverifiedHomeScreenState();
}

class _UnverifiedHomeScreenState extends State<UnverifiedHomeScreen> {
  final WellbeingService _wellbeingService = WellbeingService();
  List<WellbeingMessage> _messages = [];
  bool _isLoadingMessages = true;

  @override
  void initState() {
    super.initState();
    _loadWellbeingMessages();
  }

  Future<void> _loadWellbeingMessages() async {
    try {
      final messages = await _wellbeingService.getWellbeingMessages();
      setState(() {
        _messages = messages;
        _isLoadingMessages = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMessages = false;
      });
    }
  }

  void _startIdentityVerification() {
    Navigator.pushNamed(context, '/identity-verification');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Modern Header
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              String userName = 'User';
              if (state is AuthAuthenticated) {
                userName = state.user.firstName;
              }

              return ModernAppHeader(
                title: 'Hello, $userName! 👋',
                subtitle: 'Welcome to your health dashboard',
              );
            },
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(DesignTokens.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Identity Verification Card
                  CustomCard(
                    padding: const EdgeInsets.all(DesignTokens.space20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.verified_user,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: DesignTokens.space12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Unlock Your Medical Records',
                                    style: AppTextStyles.h6.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: DesignTokens.space4),
                                  Text(
                                    'Verify your identity and add your Medical Records to book services and get started',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: DesignTokens.space16),

                        CustomButton(
                          text: 'Verify Your Identity',
                          onPressed: _startIdentityVerification,
                          variant: ButtonVariant.primary,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: DesignTokens.space24),

                  // Recent Records Section (Empty state)
                  Text(
                    'Recent Records',
                    style: AppTextStyles.h6.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: DesignTokens.space16),

                  // Empty state for records
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(DesignTokens.space32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        DesignTokens.borderRadius12,
                      ),
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: AppColors.textSecondary.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Icon(
                            Icons.folder_outlined,
                            color: AppColors.textSecondary.withValues(
                              alpha: 0.5,
                            ),
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space16),
                        Text(
                          'No records yet',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space8),
                        Text(
                          'Complete verification to access your medical records',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: DesignTokens.space24),

                  // Wellbeing Messages
                  if (_messages.isNotEmpty) ...[
                    Text(
                      'Wellbeing Tips',
                      style: AppTextStyles.h6.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: DesignTokens.space16),

                    ..._messages.map(
                      (message) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: DesignTokens.space12,
                        ),
                        child: CustomCard(
                          padding: const EdgeInsets.all(DesignTokens.space16),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: _getMessageColor(message.type),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: DesignTokens.space12),
                              Expanded(
                                child: Text(
                                  message.content,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],

                  if (_isLoadingMessages)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(DesignTokens.space24),
                        child: CircularProgressIndicator(),
                      ),
                    ),

                  const SizedBox(height: DesignTokens.space32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getMessageColor(WellbeingMessageType type) {
    switch (type) {
      case WellbeingMessageType.health:
        return AppColors.primary;
      case WellbeingMessageType.reminder:
        return AppColors.warning;
      case WellbeingMessageType.tip:
        return AppColors.success;
      case WellbeingMessageType.alert:
        return AppColors.error;
    }
  }
}
