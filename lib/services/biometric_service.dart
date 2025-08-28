import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_codes.dart' as auth_error;

class BiometricService {
  static final LocalAuthentication _localAuth = LocalAuthentication();

  /// Check if biometric authentication is available on the device
  static Future<bool> isAvailable() async {
    try {
      final bool isAvailable = await _localAuth.canCheckBiometrics;
      final bool isDeviceSupported = await _localAuth.isDeviceSupported();
      return isAvailable && isDeviceSupported;
    } catch (e) {
      return false;
    }
  }

  /// Get available biometric types
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  /// Check if device has enrolled biometrics
  static Future<bool> hasEnrolledBiometrics() async {
    try {
      final availableBiometrics = await getAvailableBiometrics();
      return availableBiometrics.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Authenticate using biometrics
  static Future<BiometricAuthResult> authenticate({
    String localizedReason = 'Please authenticate to access your account',
    bool biometricOnly = false,
  }) async {
    try {
      // Check if biometrics are available
      if (!await isAvailable()) {
        return BiometricAuthResult.notAvailable;
      }

      // Check if biometrics are enrolled
      if (!await hasEnrolledBiometrics()) {
        return BiometricAuthResult.notEnrolled;
      }

      // Perform authentication
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: localizedReason,
        options: AuthenticationOptions(
          biometricOnly: biometricOnly,
          stickyAuth: true,
          sensitiveTransaction: true,
        ),
      );

      return didAuthenticate
          ? BiometricAuthResult.success
          : BiometricAuthResult.failed;
    } catch (e) {
      // Handle specific error cases
      if (e.toString().contains(auth_error.notAvailable)) {
        return BiometricAuthResult.notAvailable;
      } else if (e.toString().contains(auth_error.notEnrolled)) {
        return BiometricAuthResult.notEnrolled;
      } else if (e.toString().contains(auth_error.lockedOut) ||
          e.toString().contains(auth_error.permanentlyLockedOut)) {
        return BiometricAuthResult.lockedOut;
      } else if (e.toString().contains('UserCancel') ||
          e.toString().contains('UserFallback')) {
        return BiometricAuthResult.cancelled;
      } else {
        return BiometricAuthResult.error;
      }
    }
  }

  /// Get biometric type display name
  static String getBiometricTypeName(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return 'Face ID';
      case BiometricType.fingerprint:
        return 'Fingerprint';
      case BiometricType.iris:
        return 'Iris';
      case BiometricType.strong:
        return 'Strong Biometric';
      case BiometricType.weak:
        return 'Weak Biometric';
    }
  }

  /// Get primary biometric type available
  static Future<BiometricType?> getPrimaryBiometricType() async {
    final availableBiometrics = await getAvailableBiometrics();
    if (availableBiometrics.isEmpty) return null;

    // Prioritize face ID, then fingerprint, then others
    if (availableBiometrics.contains(BiometricType.face)) {
      return BiometricType.face;
    } else if (availableBiometrics.contains(BiometricType.fingerprint)) {
      return BiometricType.fingerprint;
    } else if (availableBiometrics.contains(BiometricType.strong)) {
      return BiometricType.strong;
    } else {
      return availableBiometrics.first;
    }
  }

  /// Get appropriate icon for biometric type
  static String getBiometricIcon(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return '👤'; // Face icon
      case BiometricType.fingerprint:
        return '👆'; // Fingerprint icon
      case BiometricType.iris:
        return '👁'; // Eye icon
      default:
        return '🔐'; // Lock icon
    }
  }

  /// Check if biometric authentication should be offered
  static Future<bool> shouldOfferBiometric() async {
    return await isAvailable() && await hasEnrolledBiometrics();
  }
}

/// Result of biometric authentication attempt
enum BiometricAuthResult {
  success,
  failed,
  cancelled,
  notAvailable,
  notEnrolled,
  lockedOut,
  error,
}

/// Extension to get user-friendly messages
extension BiometricAuthResultExtension on BiometricAuthResult {
  String get message {
    switch (this) {
      case BiometricAuthResult.success:
        return 'Authentication successful';
      case BiometricAuthResult.failed:
        return 'Authentication failed. Please try again.';
      case BiometricAuthResult.cancelled:
        return 'Authentication cancelled by user';
      case BiometricAuthResult.notAvailable:
        return 'Biometric authentication is not available on this device';
      case BiometricAuthResult.notEnrolled:
        return 'No biometrics enrolled. Please set up biometric authentication in device settings.';
      case BiometricAuthResult.lockedOut:
        return 'Biometric authentication is temporarily locked. Please try again later.';
      case BiometricAuthResult.error:
        return 'An error occurred during authentication';
    }
  }

  bool get isSuccess => this == BiometricAuthResult.success;
  bool get isError => this != BiometricAuthResult.success;
}
