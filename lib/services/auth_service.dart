import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../blocs/auth/auth_state.dart';

class AuthService {
  // Mock storage for demo purposes
  static User? _currentUser;
  static String? _pendingEmailOtp;
  static String? _pendingPhoneOtp;
  static String? _pendingPhoneNumber;

  // Session persistence keys
  static const String _userKey = 'current_user';
  static const String _isLoggedInKey = 'is_logged_in';

  // Simulate network delay
  Future<void> _delay() async {
    await Future.delayed(const Duration(seconds: 1));
  }

  // Generate random OTP
  String _generateOtp() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  // Simulate email OTP sending
  Future<void> _simulateEmailOtpSending(String email, String otp) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // In a real app, this would integrate with an email service like SendGrid, AWS SES, etc.
    print('📧 [EMAIL SERVICE] Sending OTP to $email');
    print('📧 [EMAIL SERVICE] Subject: Your Healthcare App Verification Code');
    print('📧 [EMAIL SERVICE] Body: Your verification code is: $otp');
    print('📧 [EMAIL SERVICE] Email sent successfully!');
  }

  // Simulate SMS OTP sending
  Future<void> _simulateSmsOtpSending(String phoneNumber, String otp) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // In a real app, this would integrate with an SMS service like Twilio, AWS SNS, etc.
    print('📱 [SMS SERVICE] Sending OTP to $phoneNumber');
    print(
      '📱 [SMS SERVICE] Message: Your Healthcare App verification code is: $otp',
    );
    print('📱 [SMS SERVICE] SMS sent successfully!');
  }

  // Session persistence methods
  Future<void> _saveUserSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
    await prefs.setBool(_isLoggedInKey, true);
  }

  Future<User?> _loadUserSession() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    if (!isLoggedIn) return null;

    final userJson = prefs.getString(_userKey);
    if (userJson == null) return null;

    try {
      final userMap = jsonDecode(userJson) as Map<String, dynamic>;
      return User.fromJson(userMap);
    } catch (e) {
      // Clear corrupted session
      await clearSession();
      return null;
    }
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.setBool(_isLoggedInKey, false);
    _currentUser = null;
  }

  Future<User?> getCurrentUser() async {
    if (_currentUser != null) {
      return _currentUser;
    }

    // Try to load from persistent storage
    _currentUser = await _loadUserSession();
    return _currentUser;
  }

  // Force refresh user session from storage
  Future<User?> refreshUserSession() async {
    _currentUser = await _loadUserSession();
    return _currentUser;
  }

  Future<User> signIn({required String email, required String password}) async {
    await _delay();

    // Mock validation
    if (email.isEmpty || password.isEmpty) {
      throw Exception('Email and password are required');
    }

    if (!email.contains('@')) {
      throw Exception('Invalid email format');
    }

    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters');
    }

    // For demo, create a mock user with email and phone verified but account not verified
    final user = User(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      firstName: 'Andrew',
      lastName: 'Smith',
      email: email,
      phoneNumber: '+64 21 123 4567', // Mock phone number
      dateOfBirth: DateTime(
        1990,
        5,
        15,
      ), // Mock date of birth for profile matching
      isEmailVerified: true, // Email verified
      isPhoneVerified: true, // Phone verified
      isKycCompleted: false, // Account verification pending (KYC)
    );

    _currentUser = user;
    await _saveUserSession(user);
    return user;
  }

  /// Sign in with OTP-only (no password required)
  Future<User> signInWithOtp({required String email}) async {
    await _delay();

    if (email.isEmpty) {
      throw Exception('Email is required');
    }

    if (!email.contains('@')) {
      throw Exception('Invalid email format');
    }

    // For OTP-only sign-in, create or retrieve user session
    // In a real app, this would check if user exists in database
    final user = User(
      id: 'user_${email.hashCode}', // Consistent ID based on email
      firstName: 'User', // Default values for OTP sign-in
      lastName: 'Account',
      email: email,
      isEmailVerified: false, // Will be verified via OTP
      isPhoneVerified: false,
      isKycCompleted: false,
    );

    _currentUser = user;
    await _saveUserSession(user);

    return user;
  }

  /// Sign in with phone OTP-only
  Future<User> signInWithPhoneOtp({required String phoneNumber}) async {
    await _delay();

    if (phoneNumber.isEmpty) {
      throw Exception('Phone number is required');
    }

    // For phone OTP sign-in, create or retrieve user session
    final user = User(
      id: 'user_${phoneNumber.hashCode}', // Consistent ID based on phone
      firstName: 'User',
      lastName: 'Account',
      email: 'user@example.com', // Default email for phone sign-in
      phoneNumber: phoneNumber,
      isEmailVerified: false,
      isPhoneVerified: false, // Will be verified via OTP
      isKycCompleted: false,
    );

    _currentUser = user;
    await _saveUserSession(user);

    return user;
  }

  Future<User> signUp({
    required String firstName,
    required String lastName,
    required String email,
    String password = '', // Optional for OTP-only auth
  }) async {
    await _delay();

    // Mock validation - password is optional for OTP-only auth
    if (firstName.isEmpty || lastName.isEmpty || email.isEmpty) {
      throw Exception('First name, last name, and email are required');
    }

    if (!email.contains('@')) {
      throw Exception('Invalid email format');
    }

    // Only validate password if it's provided (for traditional auth)
    if (password.isNotEmpty && password.length < 6) {
      throw Exception('Password must be at least 6 characters');
    }

    // Create new user
    final user = User(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      firstName: firstName,
      lastName: lastName,
      email: email,
      dateOfBirth: null, // Will be set during KYC verification
      isEmailVerified: false,
      isPhoneVerified: false,
      isKycCompleted: false,
    );

    _currentUser = user;

    // Save initial session (user is signed in but not verified)
    await _saveUserSession(user);

    // Generate and "send" email OTP
    _pendingEmailOtp = _generateOtp();

    // Simulate sending email OTP
    await _simulateEmailOtpSending(email, _pendingEmailOtp!);

    print(
      '📧 Email OTP sent to $email: $_pendingEmailOtp (or use 123456 for testing)',
    );

    return user;
  }

  Future<User> verifyEmail({required String otp}) async {
    await _delay();

    // Try to refresh session if current user is null
    _currentUser ??= await _loadUserSession();

    if (_currentUser == null) {
      throw Exception('No user session found. Please sign in again.');
    }

    // For testing purposes, allow verification even without pending OTP
    if (_pendingEmailOtp == null) {
      print(
        'DEBUG: No pending OTP found, but allowing verification for testing',
      );
      _pendingEmailOtp = '123456'; // Set default for testing
    }

    // Accept hardcoded OTP "123456" for testing or the generated OTP
    print(
      'DEBUG: Email OTP verification - Received: "$otp", Expected: "$_pendingEmailOtp" or "123456"',
    );
    if (otp != _pendingEmailOtp && otp != '123456') {
      print('DEBUG: Email OTP verification failed');
      throw Exception('Invalid OTP. Please try again.');
    }
    print('DEBUG: Email OTP verification successful');

    // Update user verification status
    _currentUser = _currentUser!.copyWith(isEmailVerified: true);
    _pendingEmailOtp = null;

    // Save updated session
    await _saveUserSession(_currentUser!);

    return _currentUser!;
  }

  Future<void> resendEmailOtp() async {
    await _delay();

    // Try to refresh session if current user is null
    _currentUser ??= await _loadUserSession();

    if (_currentUser == null) {
      throw Exception('No user session found. Please sign in again.');
    }

    _pendingEmailOtp = _generateOtp();

    // Simulate resending email OTP
    await _simulateEmailOtpSending(_currentUser!.email, _pendingEmailOtp!);

    print(
      '📧 Email OTP resent to ${_currentUser!.email}: $_pendingEmailOtp (or use 123456 for testing)',
    );
  }

  Future<void> sendPhoneOtp({required String phoneNumber}) async {
    await _delay();

    if (_currentUser == null) {
      throw Exception('No user session found');
    }

    if (phoneNumber.isEmpty) {
      throw Exception('Phone number is required');
    }

    _pendingPhoneNumber = phoneNumber;
    _pendingPhoneOtp = _generateOtp();

    // Simulate sending SMS OTP
    await _simulateSmsOtpSending(phoneNumber, _pendingPhoneOtp!);

    print(
      '📱 SMS OTP sent to $phoneNumber: $_pendingPhoneOtp (or use 123456 for testing)',
    );
  }

  Future<User> verifyPhone({required String otp}) async {
    await _delay();

    // Try to refresh session if current user is null
    _currentUser ??= await _loadUserSession();

    if (_currentUser == null) {
      throw Exception('No user session found. Please sign in again.');
    }

    // For testing purposes, allow verification even without pending OTP
    if (_pendingPhoneOtp == null) {
      print(
        'DEBUG: No pending Phone OTP found, but allowing verification for testing',
      );
      _pendingPhoneOtp = '123456'; // Set default for testing
    }

    // Use a default phone number if none is pending (for testing)
    _pendingPhoneNumber ??= '+1234567890';

    // Accept hardcoded OTP "123456" for testing or the generated OTP
    print(
      'DEBUG: Phone OTP verification - Received: "$otp", Expected: "$_pendingPhoneOtp" or "123456"',
    );
    if (otp != _pendingPhoneOtp && otp != '123456') {
      print('DEBUG: Phone OTP verification failed');
      throw Exception('Invalid OTP. Please try again.');
    }
    print('DEBUG: Phone OTP verification successful');

    // Update user verification status
    _currentUser = _currentUser!.copyWith(
      phoneNumber: _pendingPhoneNumber,
      isPhoneVerified: true,
    );

    _pendingPhoneOtp = null;
    _pendingPhoneNumber = null;

    // Save updated session
    await _saveUserSession(_currentUser!);

    return _currentUser!;
  }

  Future<void> resendPhoneOtp() async {
    await _delay();

    // Try to refresh session if current user is null
    _currentUser ??= await _loadUserSession();

    if (_currentUser == null) {
      throw Exception('No user session found. Please sign in again.');
    }

    // For testing, allow resend even without pending phone number
    _pendingPhoneNumber ??= '+1234567890';

    _pendingPhoneOtp = _generateOtp();
    print(
      'Mock Phone OTP: $_pendingPhoneOtp (or use 123456 for testing)',
    ); // For demo purposes
  }

  Future<User> completeKyc({
    String? idDocument,
    Map<String, dynamic>? personalInfo,
  }) async {
    await _delay();

    if (_currentUser == null) {
      throw Exception('No user session found');
    }

    // Mock KYC validation - for demo purposes, we'll simulate successful verification
    // In a real app, this would validate the provided documents and personal info

    // Update user verification status
    _currentUser = _currentUser!.copyWith(isKycCompleted: true);

    // Save updated session
    await _saveUserSession(_currentUser!);

    return _currentUser!;
  }

  Future<void> signOut() async {
    await _delay();

    // Clear session from persistent storage
    await clearSession();

    _pendingEmailOtp = null;
    _pendingPhoneOtp = null;
    _pendingPhoneNumber = null;
  }
}
