import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/design_system/design_tokens.dart';
import '../../core/navigation/custom_page_routes.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import 'doctor_detail_screen.dart';

class Doctor {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final String nextAvailable;
  final String imageUrl;
  final String location;
  final String timeSlot;
  final String bio;
  final List<String> qualifications;
  final int experienceYears;
  final String consultationFee;
  final List<String> languages;
  final List<String> services;
  final String hospitalAffiliation;
  final List<DoctorReview> reviews;

  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.reviewCount,
    required this.isAvailable,
    required this.nextAvailable,
    required this.imageUrl,
    required this.location,
    required this.timeSlot,
    required this.bio,
    required this.qualifications,
    required this.experienceYears,
    required this.consultationFee,
    required this.languages,
    required this.services,
    required this.hospitalAffiliation,
    required this.reviews,
  });
}

class DoctorReview {
  final String patientName;
  final double rating;
  final String comment;
  final DateTime date;

  const DoctorReview({
    required this.patientName,
    required this.rating,
    required this.comment,
    required this.date,
  });
}

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final TextEditingController _searchController = TextEditingController();

  // User data cache
  String _cachedUserName = 'User';
  bool _isInitialized = false;

  final List<Doctor> _topDoctors = [
    Doctor(
      id: '1',
      name: 'Dr Robert Finn',
      specialty: 'General Practice',
      rating: 4.8,
      reviewCount: 127,
      isAvailable: true,
      nextAvailable: '10:30am - 5:30pm',
      imageUrl: 'assets/images/doctor_placeholder.png',
      location: 'Auckland Central',
      timeSlot: '10:30am - 5:30pm',
      bio:
          'Dr. Robert Finn is a highly experienced General Practitioner with over 15 years of experience in family medicine. He specializes in preventive care, chronic disease management, and patient education.',
      qualifications: ['MBBS', 'MD Family Medicine', 'Board Certified'],
      experienceYears: 15,
      consultationFee: '\$120',
      languages: ['English', 'Spanish'],
      services: [
        'General Consultation',
        'Health Checkups',
        'Chronic Disease Management',
        'Preventive Care',
      ],
      hospitalAffiliation: 'Auckland Central Medical Center',
      reviews: [
        DoctorReview(
          patientName: 'Sarah M.',
          rating: 5.0,
          comment: 'Excellent doctor! Very thorough and caring.',
          date: DateTime.now().subtract(const Duration(days: 5)),
        ),
        DoctorReview(
          patientName: 'John D.',
          rating: 4.5,
          comment: 'Great experience, highly recommend.',
          date: DateTime.now().subtract(const Duration(days: 12)),
        ),
      ],
    ),
    Doctor(
      id: '2',
      name: 'Dr Sarah Johnson',
      specialty: 'Cardiology',
      rating: 4.9,
      reviewCount: 89,
      isAvailable: false,
      nextAvailable: 'Tomorrow 9:00am',
      imageUrl: 'assets/images/doctor_placeholder.png',
      location: 'Wellington Hospital',
      timeSlot: '9:00am - 4:00pm',
      bio:
          'Dr. Sarah Johnson is a board-certified cardiologist with over 12 years of experience in cardiovascular medicine. She specializes in heart disease prevention and treatment.',
      qualifications: ['MBBS', 'MD Cardiology', 'FACC'],
      experienceYears: 12,
      consultationFee: '\$150',
      languages: ['English', 'French'],
      services: [
        'Cardiac Consultation',
        'ECG',
        'Stress Testing',
        'Heart Disease Management',
      ],
      hospitalAffiliation: 'Wellington Hospital',
      reviews: [
        DoctorReview(
          patientName: 'Mike R.',
          rating: 5.0,
          comment: 'Very knowledgeable and professional.',
          date: DateTime.now().subtract(const Duration(days: 3)),
        ),
      ],
    ),
    Doctor(
      id: '3',
      name: 'Dr Michael Chen',
      specialty: 'Dermatology',
      rating: 4.7,
      reviewCount: 156,
      isAvailable: true,
      nextAvailable: '2:00pm - 6:00pm',
      imageUrl: 'assets/images/doctor_placeholder.png',
      location: 'Christchurch Clinic',
      timeSlot: '2:00pm - 6:00pm',
      bio:
          'Dr. Michael Chen is a dermatologist with 10 years of experience in skin care and cosmetic procedures. He specializes in acne treatment and skin cancer screening.',
      qualifications: ['MBBS', 'MD Dermatology', 'FAAD'],
      experienceYears: 10,
      consultationFee: '\$100',
      languages: ['English', 'Mandarin'],
      services: [
        'Skin Consultation',
        'Acne Treatment',
        'Skin Cancer Screening',
        'Cosmetic Procedures',
      ],
      hospitalAffiliation: 'Christchurch Clinic',
      reviews: [
        DoctorReview(
          patientName: 'Lisa K.',
          rating: 4.5,
          comment: 'Great results with my skin treatment.',
          date: DateTime.now().subtract(const Duration(days: 7)),
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    // Load user data in the next frame to avoid build conflicts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      try {
        final authBloc = context.read<AuthBloc>();
        final currentState = authBloc.state;

        if (currentState is AuthAuthenticated) {
          final firstName = currentState.user.firstName;
          final lastName = currentState.user.lastName;

          if (mounted) {
            setState(() {
              _cachedUserName = "$firstName $lastName".trim();
              _isInitialized = true;
            });
          }
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _cachedUserName = "User";
            _isInitialized = true;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Clean Modern Header - White Background
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: const BoxDecoration(color: Colors.white),
              child: Column(
                children: [
                  // Top Row with Profile and Notification
                  Row(
                    children: [
                      // Profile Avatar with Yellow Background
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFFFC107,
                          ), // Yellow color from screenshot
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),

                      const SizedBox(width: 12),

                      // User greeting
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello,',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              _cachedUserName,
                              style: AppTextStyles.labelLarge.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Notification Bell - Clean Design
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.notifications_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: DesignTokens.space20),

                  // Title and Subtitle
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Marketplace',
                              style: AppTextStyles.h4.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Find care and book appointments',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: DesignTokens.space20),

                  // Modern Search Bar
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search doctors, services...',
                        hintStyle: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: DesignTokens.space16,
                          vertical: DesignTokens.space12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: DesignTokens.space16),

                    // Top Doctors Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Top Doctors',
                            style: AppTextStyles.h6.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'See all',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: DesignTokens.space16),

                    // Featured Doctor Card (Modern Design)
                    if (_topDoctors.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildModernDoctorCard(_topDoctors.first),
                      ),

                    const SizedBox(height: DesignTokens.space24),

                    // Find Doctors Section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Find Doctors',
                            style: AppTextStyles.h6.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'See all',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: DesignTokens.space16),

                    // Modern Doctor List Item
                    if (_topDoctors.length > 1)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildModernDoctorListItem(_topDoctors[1]),
                      ),

                    const SizedBox(height: DesignTokens.space32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Modern Doctor Card Design (Matching Screenshot)
  Widget _buildModernDoctorCard(Doctor doctor) {
    return GestureDetector(
      onTap: () {
        SmoothNavigator.slideToPage(
          context,
          DoctorDetailScreen(doctor: doctor),
          direction: SlideDirection.rightToLeft,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top section with doctor info and image
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF4CAF50), // Green matching screenshot
                    const Color(0xFF66BB6A),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  // Doctor Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.name,
                          style: AppTextStyles.h6.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          doctor.specialty,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Doctor Image
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: const Icon(
                        Icons.person,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom section with time slots and rating
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Time slots row
                  Row(
                    children: [
                      _buildTimeSlotChip('10:30am', false),
                      const SizedBox(width: 8),
                      _buildTimeSlotChip('11:00am', false),
                      const SizedBox(width: 8),
                      _buildTimeSlotChip('2:30pm', false),
                      const SizedBox(width: 8),
                      _buildTimeSlotChip('+3', true),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Book Appointment Button
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        // Handle booking
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Book Appointment',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

  // Time slot chip for modern design
  Widget _buildTimeSlotChip(String time, bool isMore) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isMore
            ? Colors.grey.withValues(alpha: 0.1)
            : Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.3), width: 1),
      ),
      child: Text(
        time,
        style: AppTextStyles.labelSmall.copyWith(
          color: isMore ? AppColors.textSecondary : AppColors.textPrimary,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),
    );
  }

  // Modern Doctor List Item (Matching Screenshot)
  Widget _buildModernDoctorListItem(Doctor doctor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row with avatar, info, and heart
          Row(
            children: [
              // Doctor Avatar
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Icon(
                  Icons.person,
                  size: 24,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(width: 12),

              // Doctor Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.name,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${doctor.specialty} • ${doctor.location}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Heart Icon
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.favorite_border,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Rating and time row
          Row(
            children: [
              const Icon(Icons.star, size: 14, color: Colors.amber),
              const SizedBox(width: 4),
              Text(
                '${doctor.rating}',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 16),
              const Icon(
                Icons.access_time,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                doctor.timeSlot,
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Book Appointment Button
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: () {
                // Handle booking
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Book Appointment',
                style: AppTextStyles.labelMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
