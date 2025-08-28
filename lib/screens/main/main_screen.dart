import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/patient/patient_bloc.dart';
import '../../blocs/patient/patient_event.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';
import '../../core/constants/app_colors.dart';
import '../home/home_screen.dart';
import '../home/unverified_home_screen.dart';
import '../my_records/my_records_screen.dart';
import '../gp/my_gp_screen.dart';
import '../marketplace/marketplace_screen.dart';
import '../profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 2; // Default to Home tab (center position)

  // Cache screens to avoid rebuilding
  late final List<Widget> _verifiedScreens;
  late final List<Widget> _unverifiedScreens;
  bool _isUserVerified = false;

  @override
  void initState() {
    super.initState();

    // Pre-build screens to avoid rebuilding on each tab switch
    _verifiedScreens = [
      const MyRecordsScreen(), // My Records
      const MyGpScreen(), // My GP
      const HomeScreen(), // Home (center)
      const MarketplaceScreen(), // Providers (Marketplace)
      const ProfileScreen(), // Accounts (Profile)
    ];

    _unverifiedScreens = [
      const MyRecordsScreen(), // My Records
      const UnverifiedHomeScreen(), // My GP (placeholder for unverified)
      const UnverifiedHomeScreen(), // Home (center)
      const MarketplaceScreen(), // Providers (Marketplace)
      const ProfileScreen(), // Accounts (Profile)
    ];

    // Check auth status without loading heavy data
    _checkAuthStatus();
  }

  List<Widget> _getScreens(bool isVerified) {
    return isVerified ? _verifiedScreens : _unverifiedScreens;
  }

  void _checkAuthStatus() {
    // Lightweight auth status check without heavy data loading
    context.read<AuthBloc>().add(const CheckAuthStatus());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Cache verification status to avoid repeated checks
        if (state is AuthAuthenticated) {
          _isUserVerified = state.user.isFullyVerified;
        }
      },
      child: PopScope(
        canPop: false, // Prevent going back to auth screens
        child: Scaffold(
          body: SafeArea(
            bottom: false, // Let bottom navigation handle its own safe area
            child: IndexedStack(
              index: _currentIndex,
              children: _getScreens(_isUserVerified),
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false, // Only apply safe area to bottom
            child: _buildBottomNavigation(_isUserVerified),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation(bool isVerified) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.grey,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: [
          BottomNavigationBarItem(
            icon: Icon(
              Icons.folder_outlined,
              color: isVerified ? null : Colors.grey.withValues(alpha: 0.5),
            ),
            activeIcon: Icon(
              Icons.folder,
              color: isVerified ? null : Colors.grey.withValues(alpha: 0.5),
            ),
            label: 'My Records',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              isVerified ? Icons.local_hospital_outlined : Icons.lock_outlined,
              color: isVerified ? null : Colors.grey.withValues(alpha: 0.5),
            ),
            activeIcon: Icon(
              isVerified ? Icons.local_hospital : Icons.lock,
              color: isVerified ? null : Colors.grey.withValues(alpha: 0.5),
            ),
            label: 'My GP',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.store_outlined),
            activeIcon: Icon(Icons.store),
            label: 'Providers',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Accounts',
          ),
        ],
      ),
    );
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return; // Don't change if same tab

    // Disable My Records (index 0) and My GP (index 1) for unverified users
    if (!_isUserVerified && (index == 0 || index == 1)) {
      // Show a snackbar or dialog to inform user they need to verify
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            index == 0
                ? 'Please complete identity verification to access your medical records'
                : 'Please complete identity verification to access GP services',
          ),
          backgroundColor: AppColors.warning,
          duration: const Duration(seconds: 3),
        ),
      );
      return; // Don't change tab
    }

    setState(() {
      _currentIndex = index;
    });

    // Load patients only when user navigates to My Records tab (index 0)
    // This is done lazily to improve performance
    // Use a microtask to avoid blocking the UI thread completely
    if (index == 0) {
      Future.microtask(() {
        if (mounted) {
          context.read<PatientBloc>().add(const LoadPatients());
        }
      });
    }
  }
}
