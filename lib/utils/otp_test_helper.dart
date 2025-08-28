import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

/// Helper class for OTP testing and debugging
class OtpTestHelper {
  static const String testOtp = '123456';
  
  /// Check if we're in debug mode and print helpful OTP information
  static void printOtpDebugInfo() {
    if (kDebugMode) {
      debugPrint('🔐 OTP Test Helper:');
      debugPrint('   Test OTP: $testOtp');
      debugPrint('   This OTP will always work for testing');
      debugPrint('   Generated OTPs are also printed in console');
    }
  }
  
  /// Get current user session info for debugging
  static Future<void> printSessionDebugInfo() async {
    if (!kDebugMode) return;
    
    final authService = AuthService();
    final currentUser = await authService.getCurrentUser();
    
    debugPrint('👤 Session Debug Info:');
    if (currentUser == null) {
      debugPrint('   ❌ No user session found');
    } else {
      debugPrint('   ✅ User session exists:');
      debugPrint('      Email: ${currentUser.email}');
      debugPrint('      Email Verified: ${currentUser.isEmailVerified}');
      debugPrint('      Phone Verified: ${currentUser.isPhoneVerified}');
      debugPrint('      KYC Completed: ${currentUser.isKycCompleted}');
    }
  }
  
  /// Force refresh user session (useful for testing)
  static Future<void> refreshSession() async {
    if (!kDebugMode) return;
    
    final authService = AuthService();
    final user = await authService.refreshUserSession();
    
    debugPrint('🔄 Session Refreshed:');
    if (user == null) {
      debugPrint('   ❌ No session found after refresh');
    } else {
      debugPrint('   ✅ Session refreshed successfully');
    }
  }
  
  /// Create a test user session for debugging
  static Future<void> createTestSession() async {
    if (!kDebugMode) return;
    
    try {
      final authService = AuthService();
      
      // Sign up with test credentials
      await authService.signUp(
        firstName: 'Test',
        lastName: 'User',
        email: 'test@example.com',
        password: 'password123',
      );
      
      debugPrint('✅ Test session created successfully');
      await printSessionDebugInfo();
    } catch (e) {
      debugPrint('❌ Failed to create test session: $e');
    }
  }
  
  /// Verify test OTP for current session
  static Future<void> verifyTestEmailOtp() async {
    if (!kDebugMode) return;
    
    try {
      final authService = AuthService();
      await authService.verifyEmail(otp: testOtp);
      debugPrint('✅ Test email OTP verified successfully');
    } catch (e) {
      debugPrint('❌ Failed to verify test email OTP: $e');
    }
  }
  
  /// Verify test phone OTP for current session
  static Future<void> verifyTestPhoneOtp() async {
    if (!kDebugMode) return;
    
    try {
      final authService = AuthService();
      await authService.verifyPhone(otp: testOtp);
      debugPrint('✅ Test phone OTP verified successfully');
    } catch (e) {
      debugPrint('❌ Failed to verify test phone OTP: $e');
    }
  }
  
  /// Complete test flow: signup -> email verify -> phone verify
  static Future<void> completeTestFlow() async {
    if (!kDebugMode) return;
    
    debugPrint('🚀 Starting complete test flow...');
    
    try {
      // Step 1: Create test session
      await createTestSession();
      
      // Step 2: Verify email
      await verifyTestEmailOtp();
      await printSessionDebugInfo();
      
      // Step 3: Send phone OTP
      final authService = AuthService();
      await authService.sendPhoneOtp(phoneNumber: '+1234567890');
      
      // Step 4: Verify phone
      await verifyTestPhoneOtp();
      await printSessionDebugInfo();
      
      debugPrint('🎉 Complete test flow finished successfully!');
    } catch (e) {
      debugPrint('❌ Test flow failed: $e');
    }
  }
  
  /// Clear all sessions and start fresh
  static Future<void> clearAllSessions() async {
    if (!kDebugMode) return;
    
    try {
      final authService = AuthService();
      await authService.signOut();
      debugPrint('🧹 All sessions cleared');
    } catch (e) {
      debugPrint('❌ Failed to clear sessions: $e');
    }
  }
  
  /// Show OTP testing instructions
  static void showTestingInstructions() {
    if (!kDebugMode) return;
    
    debugPrint('📋 OTP Testing Instructions:');
    debugPrint('');
    debugPrint('1. Use OTP: $testOtp (always works)');
    debugPrint('2. Or check console for generated OTP');
    debugPrint('3. If you get "No user session found":');
    debugPrint('   - Make sure you signed up/signed in first');
    debugPrint('   - Check that session is saved properly');
    debugPrint('   - Try refreshing the session');
    debugPrint('');
    debugPrint('🔧 Debug Commands:');
    debugPrint('   OtpTestHelper.printSessionDebugInfo()');
    debugPrint('   OtpTestHelper.refreshSession()');
    debugPrint('   OtpTestHelper.createTestSession()');
    debugPrint('   OtpTestHelper.completeTestFlow()');
    debugPrint('');
  }
}

/// Extension to add debug methods to AuthService
extension AuthServiceDebug on AuthService {
  /// Debug method to check session state
  Future<void> debugSessionState() async {
    if (kDebugMode) {
      await OtpTestHelper.printSessionDebugInfo();
    }
  }
  
  /// Debug method to force session refresh
  Future<void> debugRefreshSession() async {
    if (kDebugMode) {
      await OtpTestHelper.refreshSession();
    }
  }
}
