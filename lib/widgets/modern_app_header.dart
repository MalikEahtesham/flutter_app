import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../core/design_system/design_tokens.dart';
import '../core/navigation/custom_page_routes.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_state.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/profile/profile_screen.dart';

class ModernAppHeader extends StatefulWidget {
  final String title;
  final String? subtitle;
  final bool showNotifications;
  final bool showProfile;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const ModernAppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showNotifications = true,
    this.showProfile = true,
    this.onNotificationTap,
    this.onProfileTap,
  });

  @override
  State<ModernAppHeader> createState() => _ModernAppHeaderState();
}

class _ModernAppHeaderState extends State<ModernAppHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;

        return AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(
                    DesignTokens.space24,
                    DesignTokens.space16,
                    DesignTokens.space24,
                    DesignTokens.space20,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                      colors: [
                        const Color(
                          0xFF4A4A4A,
                        ), // Dark gray matching screenshot
                        const Color(0xFF3A3A3A), // Darker gray
                        const Color.fromARGB(
                          255,
                          133,
                          132,
                          132,
                        ), // Very dark gray
                      ],
                      stops: const [0.0, 0.6, 1.0],
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Status bar spacing
                      SizedBox(height: MediaQuery.of(context).padding.top),

                      // Header content
                      Row(
                        children: [
                          // User profile section
                          if (widget.showProfile) _buildProfileSection(user),

                          const Spacer(),

                          // Notification and actions
                          if (widget.showNotifications)
                            _buildNotificationButton(),
                        ],
                      ),

                      const SizedBox(height: DesignTokens.space20),

                      // Title section
                      _buildTitleSection(),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProfileSection(dynamic user) {
    return GestureDetector(
      onTap:
          widget.onProfileTap ??
          () {
            SmoothNavigator.slideToPage(
              context,
              const ProfileScreen(),
              direction: SlideDirection.rightToLeft,
            );
          },
      child: Row(
        children: [
          // Profile avatar
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipOval(
              child: user?.profileImageUrl != null
                  ? Image.network(
                      user!.profileImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildDefaultAvatar();
                      },
                    )
                  : _buildDefaultAvatar(),
            ),
          ),

          const SizedBox(width: DesignTokens.space12),

          // User info
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Healthcare',
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
              Text(
                user?.name ?? 'Andrew Smith',
                style: AppTextStyles.labelLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.9),
            Colors.white.withValues(alpha: 0.7),
          ],
        ),
      ),
      child: const Icon(Icons.person, color: Color(0xFF4A4A4A), size: 24),
    );
  }

  Widget _buildNotificationButton() {
    return GestureDetector(
      onTap:
          widget.onNotificationTap ??
          () {
            SmoothNavigator.slideToPage(
              context,
              const NotificationsScreen(),
              direction: SlideDirection.rightToLeft,
            );
          },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            const Center(
              child: Icon(
                Icons.notifications_outlined,
                color: Colors.white,
                size: 22,
              ),
            ),

            // Notification badge
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleSection() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: AppTextStyles.h4.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (widget.subtitle != null) ...[
                const SizedBox(height: DesignTokens.space4),
                Text(
                  widget.subtitle!,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class ModernAppHeaderDelegate extends SliverPersistentHeaderDelegate {
  final ModernAppHeader header;
  final double expandedHeight;
  final double collapsedHeight;

  ModernAppHeaderDelegate({
    required this.header,
    this.expandedHeight = 160.0,
    this.collapsedHeight = 100.0,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final progress = shrinkOffset / (expandedHeight - collapsedHeight);
    final clampedProgress = progress.clamp(0.0, 1.0);

    return Transform.scale(
      scale: 1.0 - (clampedProgress * 0.1),
      child: Opacity(opacity: 1.0 - (clampedProgress * 0.3), child: header),
    );
  }

  @override
  double get maxExtent => expandedHeight;

  @override
  double get minExtent => collapsedHeight;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return oldDelegate != this;
  }
}
