import 'package:flutter/material.dart';
import '../screens/main/main_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/my_records/my_records_screen.dart';
import '../screens/appointments/appointments_screen.dart';
import '../screens/marketplace/marketplace_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/auth/sign_in_screen.dart';
import '../screens/auth/create_account_screen.dart';
import '../screens/auth/email_verification_screen.dart';
import '../screens/auth/phone_verification_screen.dart';
import '../screens/auth/phone_otp_verification_screen.dart';
import '../screens/auth/welcome_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/identity_verification_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../debug/otp_test_widget.dart';

class AppRoutes {
  // Auth routes
  static const String welcome = '/';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';
  static const String emailVerification = '/email-verification';
  static const String phoneVerification = '/phone-verification';
  static const String phoneOtpVerification = '/phone-otp-verification';
  static const String identityVerification = '/identity-verification';

  // Main app routes
  static const String main = '/main';
  static const String home = '/home';
  static const String myRecords = '/my-records';
  static const String appointments = '/appointments';
  static const String marketplace = '/marketplace';
  static const String profile = '/profile';
  static const String notifications = '/notifications';

  // Debug routes
  static const String otpTest = '/otp-test';

  static Map<String, WidgetBuilder> get routes {
    return {
      // Auth routes
      welcome: (context) => const WelcomeScreen(),
      signIn: (context) => const SignInScreen(),
      signUp: (context) => const CreateAccountScreen(),
      forgotPassword: (context) => const ForgotPasswordScreen(),
      emailVerification: (context) => const EmailVerificationScreen(),
      phoneVerification: (context) => const PhoneVerificationScreen(),
      phoneOtpVerification: (context) => const PhoneOtpVerificationScreen(),
      identityVerification: (context) => const IdentityVerificationScreen(),

      // Main app routes
      main: (context) => const MainScreen(),
      home: (context) => const HomeScreen(),
      myRecords: (context) => const MyRecordsScreen(),
      appointments: (context) => const AppointmentsScreen(),
      marketplace: (context) => const MarketplaceScreen(),
      profile: (context) => const ProfileScreen(),
      notifications: (context) => const NotificationsScreen(),

      // Debug routes
      otpTest: (context) => const OtpTestWidget(),
    };
  }
}