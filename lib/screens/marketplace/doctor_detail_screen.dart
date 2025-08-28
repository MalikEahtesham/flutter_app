import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/design_system/design_tokens.dart';
import '../../core/navigation/custom_page_routes.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_card.dart';
import 'marketplace_screen.dart';
import '../appointments/book_appointment_screen.dart';

class DoctorDetailScreen extends StatefulWidget {
  final Doctor doctor;

  const DoctorDetailScreen({super.key, required this.doctor});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _fadeController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              // Header with doctor info
              _buildHeader(),

              // Tab bar
              _buildTabBar(),

              // Tab content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(),
                    _buildReviewsTab(),
                    _buildAvailabilityTab(),
                  ],
                ),
              ),

              // Book appointment button
              _buildBookButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(DesignTokens.space24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary.withValues(alpha: 0.1),
            AppColors.background,
          ],
        ),
      ),
      child: Column(
        children: [
          // Back button and favorite
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () {
                  // TODO: Add to favorites
                },
                icon: const Icon(
                  Icons.favorite_border,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),

          const SizedBox(height: DesignTokens.space16),

          // Doctor image
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 3),
              boxShadow: DesignTokens.shadowMedium,
            ),
            child: ClipOval(
              child: Image.asset(
                widget.doctor.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    child: const Icon(
                      Icons.person,
                      size: 60,
                      color: AppColors.primary,
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: DesignTokens.space16),

          // Doctor name and specialty
          Text(
            widget.doctor.name,
            style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: DesignTokens.space8),

          Text(
            widget.doctor.specialty,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: DesignTokens.space16),

          // Rating and experience
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem(
                Icons.star,
                '${widget.doctor.rating}',
                '${widget.doctor.reviewCount} reviews',
              ),
              _buildStatItem(
                Icons.work_outline,
                '${widget.doctor.experienceYears}+',
                'Years Experience',
              ),
              _buildStatItem(
                Icons.attach_money,
                widget.doctor.consultationFee,
                'Consultation',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: DesignTokens.space4),
        Text(
          value,
          style: AppTextStyles.labelLarge.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DesignTokens.space24),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(DesignTokens.borderRadius12),
        ),
        labelColor: AppColors.white,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: AppTextStyles.labelMedium.copyWith(
          fontWeight: FontWeight.w600,
        ),
        tabs: const [
          Tab(text: 'Overview'),
          Tab(text: 'Reviews'),
          Tab(text: 'Availability'),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DesignTokens.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // About section
          _buildSectionTitle('About'),
          const SizedBox(height: DesignTokens.space12),
          CustomCard(
            child: Text(
              widget.doctor.bio,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
          ),

          const SizedBox(height: DesignTokens.space24),

          // Qualifications
          _buildSectionTitle('Qualifications'),
          const SizedBox(height: DesignTokens.space12),
          CustomCard(
            child: Column(
              children: widget.doctor.qualifications.map((qualification) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: DesignTokens.space4,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified,
                        color: AppColors.success,
                        size: 16,
                      ),
                      const SizedBox(width: DesignTokens.space8),
                      Text(
                        qualification,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: DesignTokens.space24),

          // Services
          _buildSectionTitle('Services'),
          const SizedBox(height: DesignTokens.space12),
          CustomCard(
            child: Wrap(
              spacing: DesignTokens.space8,
              runSpacing: DesignTokens.space8,
              children: widget.doctor.services.map((service) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignTokens.space12,
                    vertical: DesignTokens.space6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(
                      DesignTokens.borderRadius8,
                    ),
                  ),
                  child: Text(
                    service,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: DesignTokens.space24),

          // Languages
          _buildSectionTitle('Languages'),
          const SizedBox(height: DesignTokens.space12),
          CustomCard(
            child: Text(
              widget.doctor.languages.join(', '),
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DesignTokens.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overall rating
          CustomCard(
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.doctor.rating}',
                      style: AppTextStyles.h2.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          index < widget.doctor.rating.floor()
                              ? Icons.star
                              : Icons.star_border,
                          color: AppColors.warning,
                          size: 16,
                        );
                      }),
                    ),
                    Text(
                      '${widget.doctor.reviewCount} reviews',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: DesignTokens.space24),

          // Individual reviews
          ...widget.doctor.reviews.map((review) {
            return Padding(
              padding: const EdgeInsets.only(bottom: DesignTokens.space16),
              child: CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          review.patientName,
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: List.generate(5, (index) {
                            return Icon(
                              index < review.rating.floor()
                                  ? Icons.star
                                  : Icons.star_border,
                              color: AppColors.warning,
                              size: 14,
                            );
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: DesignTokens.space8),
                    Text(
                      review.comment,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: DesignTokens.space8),
                    Text(
                      '${review.date.day}/${review.date.month}/${review.date.year}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAvailabilityTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DesignTokens.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Hospital Affiliation'),
          const SizedBox(height: DesignTokens.space12),
          CustomCard(
            child: Row(
              children: [
                const Icon(Icons.local_hospital, color: AppColors.primary),
                const SizedBox(width: DesignTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.doctor.hospitalAffiliation,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        widget.doctor.location,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: DesignTokens.space24),

          _buildSectionTitle('Available Times'),
          const SizedBox(height: DesignTokens.space12),
          CustomCard(
            child: Column(
              children: [
                _buildTimeSlot(
                  'Today',
                  widget.doctor.timeSlot,
                  widget.doctor.isAvailable,
                ),
                const Divider(),
                _buildTimeSlot('Tomorrow', '9:00am - 4:00pm', true),
                const Divider(),
                _buildTimeSlot('Wednesday', '10:00am - 6:00pm', true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlot(String day, String time, bool available) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DesignTokens.space8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                day,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                time,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.space12,
              vertical: DesignTokens.space4,
            ),
            decoration: BoxDecoration(
              color: available
                  ? AppColors.success.withValues(alpha: 0.1)
                  : AppColors.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(DesignTokens.borderRadius8),
            ),
            child: Text(
              available ? 'Available' : 'Busy',
              style: AppTextStyles.bodySmall.copyWith(
                color: available ? AppColors.success : AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.h5.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildBookButton() {
    return Container(
      padding: const EdgeInsets.all(DesignTokens.space24),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: CustomButton(
        text: 'Book Appointment',
        onPressed: () {
          SmoothNavigator.slideToPage(
            context,
            BookAppointmentScreen(doctor: widget.doctor),
            direction: SlideDirection.rightToLeft,
          );
        },
      ),
    );
  }
}
