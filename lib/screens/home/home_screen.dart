import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/design_system/design_tokens.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin, TickerProviderStateMixin {
  // Performance optimization: Cache all data to prevent rebuilds
  String _cachedUserName = "Andrew Smith";
  bool _isUserFullyVerified = false;
  bool _isInitialized = false;

  // Wellbeing messages cache
  List<String> _wellbeingMessages = [];
  bool _isLoadingWellbeing = false;
  Timer? _wellbeingTimer;

  // Animation controllers for smooth transitions
  late AnimationController _headerAnimationController;
  late AnimationController _contentAnimationController;
  late Animation<double> _headerFadeAnimation;
  late Animation<double> _contentFadeAnimation;

  @override
  bool get wantKeepAlive => true; // Keep the widget alive to avoid rebuilds

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeUserData();
    _loadWellbeingMessagesAsync();
  }

  @override
  void dispose() {
    _headerAnimationController.dispose();
    _contentAnimationController.dispose();
    _wellbeingTimer?.cancel();
    super.dispose();
  }

  // Initialize animations for smooth transitions
  void _initializeAnimations() {
    _headerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _contentAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _headerFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _headerAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    _contentFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    // Start animations
    _headerAnimationController.forward();
    _contentAnimationController.forward();
  }

  // Initialize user data asynchronously to prevent blocking UI
  void _initializeUserData() {
    // Use microtask to completely avoid blocking the UI thread
    Future.microtask(() async {
      if (!mounted) return;

      try {
        final authBloc = context.read<AuthBloc>();
        final currentState = authBloc.state;

        if (currentState is AuthAuthenticated) {
          // Process user data in background
          final firstName = currentState.user.firstName;
          final lastName = currentState.user.lastName;
          final isVerified = currentState.user.isFullyVerified;

          // Update UI only after processing is complete
          if (mounted) {
            setState(() {
              _cachedUserName = "$firstName $lastName".trim();
              _isUserFullyVerified = isVerified;
              _isInitialized = true;
            });
          }
        }
      } catch (e) {
        // Fallback to default values if there's an error
        if (mounted) {
          setState(() {
            _cachedUserName = "User";
            _isUserFullyVerified = false;
            _isInitialized = true;
          });
        }
      }
    });
  }

  // Load wellbeing messages in background isolate for maximum performance
  void _loadWellbeingMessagesAsync() {
    if (_isLoadingWellbeing) return;

    _isLoadingWellbeing = true;

    // Use compute to run in background isolate - prevents UI blocking
    compute(_generateWellbeingMessages, null)
        .then((messages) {
          if (mounted) {
            setState(() {
              _wellbeingMessages = messages;
              _isLoadingWellbeing = false;
            });
          }
        })
        .catchError((e) {
          if (mounted) {
            setState(() {
              _isLoadingWellbeing = false;
            });
          }
        });
  }

  // Static function for isolate processing
  static List<String> _generateWellbeingMessages(void _) {
    // This runs in a separate isolate - no UI blocking
    return [
      "Stay hydrated - drink 8 glasses of water daily",
      "Take a 5-minute walk every hour",
      "Practice deep breathing for stress relief",
      "Get 7-8 hours of quality sleep",
      "Eat colorful fruits and vegetables",
      "Stretch your neck and shoulders regularly",
      "Take breaks from screen time",
      "Practice mindful eating",
      "Get some fresh air and sunlight",
      "Listen to calming music",
    ];
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    // CRITICAL: Use RepaintBoundary to prevent unnecessary repaints
    return RepaintBoundary(
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            // Header - Full width without SafeArea interference
            RepaintBoundary(child: _buildOptimizedHeader()),

            // Content - With SafeArea for proper spacing
            Expanded(
              child: SafeArea(
                top: false, // Header handles top padding
                child: RepaintBoundary(child: _buildOptimizedContent()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build modern gradient header with profile avatar - Updated Design
  Widget _buildOptimizedHeader() {
    return FadeTransition(
      opacity: _headerFadeAnimation,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF4A4A4A), // Dark gray matching screenshot
              const Color(0xFF3A3A3A), // Darker gray
              const Color(0xFF2A2A2A), // Very dark gray
            ],
            stops: const [0.0, 0.6, 1.0],
          ),
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(32),
            bottomRight: Radius.circular(32),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row with greeting and notifications
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Profile section with avatar
                Row(
                  children: [
                    // Profile avatar with gradient border
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.8),
                            Colors.white.withValues(alpha: 0.4),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Color(0xFF6B73FF),
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Greeting text
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Healthcare',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _cachedUserName,
                          style: AppTextStyles.h6.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                // Notification bell with badge
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Stack(
                    children: [
                      const Icon(
                        Icons.notifications_outlined,
                        color: Colors.white,
                        size: 22,
                      ),
                      // Notification badge
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B6B),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Build ultra-optimized content with animations and cached data
  Widget _buildOptimizedContent() {
    return FadeTransition(
      opacity: _contentFadeAnimation,
      child: SingleChildScrollView(
        // Use ClampingScrollPhysics for better performance on Android
        physics: const ClampingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.space20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Verification Banner - Only build when needed
              if (!_isUserFullyVerified) _buildVerificationBanner(context),

              // Spacing after banner
              if (!_isUserFullyVerified)
                const SizedBox(height: DesignTokens.space24),

              // Next Appointment Section
              _buildSectionTitle("Next Appointment"),
              const SizedBox(height: DesignTokens.space16),
              _buildAppointmentCard(),

              const SizedBox(height: DesignTokens.space32),

              // Recent Records Section
              _buildSectionTitle("Recent Records"),
              const SizedBox(height: DesignTokens.space16),
              _buildRecentRecordCard(),

              const SizedBox(height: DesignTokens.space32),

              // Wellbeing Section with dynamic content
              _buildSectionTitle("Wellbeing For You"),
              const SizedBox(height: DesignTokens.space16),
              _buildDynamicWellbeingContent(),
              const SizedBox(height: DesignTokens.space20),
            ],
          ),
        ),
      ),
    );
  }

  // Build dynamic wellbeing content with cached messages
  Widget _buildDynamicWellbeingContent() {
    if (_isLoadingWellbeing) {
      return _buildWellbeingCard(
        emoji: '⏳',
        category: 'Loading',
        title: 'Loading wellness tips...',
      );
    }

    if (_wellbeingMessages.isEmpty) {
      return Column(
        children: [
          _buildWellbeingCard(
            emoji: '🥗',
            category: 'Nutrition',
            title: 'Mindful Eating Habits',
          ),
          const SizedBox(height: DesignTokens.space16),
          _buildWellbeingCard(
            emoji: '🧘',
            category: 'Activity',
            title: 'Simple Stretches for Your Day',
          ),
        ],
      );
    }

    // Use cached messages with rotation
    final currentTime = DateTime.now();
    final messageIndex = (currentTime.minute ~/ 10) % _wellbeingMessages.length;
    final message = _wellbeingMessages[messageIndex];

    return Column(
      children: [
        _buildWellbeingCard(
          emoji: '💡',
          category: 'Wellness Tip',
          title: message,
        ),
        const SizedBox(height: DesignTokens.space16),
        _buildWellbeingCard(
          emoji: '🧘',
          category: 'Activity',
          title: 'Simple Stretches for Your Day',
        ),
      ],
    );
  }

  // Helper method for section titles
  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.sectionTitle);
  }

  // Modern verification banner with gradient background
  Widget _buildVerificationBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF4A4A4A), // Dark gray matching header
            const Color(0xFF3A3A3A), // Darker gray
            const Color(0xFF2A2A2A), // Very dark gray
          ],
          stops: const [0.0, 0.6, 1.0],
        ),
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, '/identity-verification'),
          borderRadius: BorderRadius.circular(16.0),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                // Shield icon with white background
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.shield_outlined,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                // Text content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Unlock Your Medical Records',
                        style: AppTextStyles.h6.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Verify your identity and add your Medical Records to book services and get started',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Verify Your Identity button
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'Verify Your Identity',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Arrow icon
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Ultra-lightweight appointment card with RepaintBoundary
  Widget _buildAppointmentCard() {
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.calendar_today,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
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
                  const SizedBox(height: 4),
                  Text(
                    'General Consultation',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tomorrow, 10:00 AM',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Ultra-lightweight recent record card with RepaintBoundary
  Widget _buildRecentRecordCard() {
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            const Icon(
              Icons.folder_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No records yet',
              style: AppTextStyles.h6.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Complete verification to access your records',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Ultra-lightweight wellbeing card with RepaintBoundary
  Widget _buildWellbeingCard({
    required String emoji,
    required String category,
    required String title,
  }) {
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaryExtraLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: AppTextStyles.h6.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
