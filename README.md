# AgriHealth - Healthcare Management App

A comprehensive Flutter healthcare application that provides complete patient management, medical records, appointments, and authentication flow with verification system.

## 🏥 Overview

AgriHealth is a modern healthcare management platform built with Flutter that enables users to:
- Manage patient records and medical data
- Schedule and track appointments
- Access GP services (with verification)
- Maintain secure authentication with multi-step verification
- Store data locally with offline-first approach

## ✨ Features

### 🔐 Authentication & Security
- **Complete Auth Flow**: Sign In, Sign Up, Forgot Password
- **Multi-Step Verification**: Email OTP → Phone OTP → Account Verified
- **Progressive Access**: GP services locked until full verification
- **Secure Storage**: Local data encryption with Hive

### 🏠 Core Functionality
- **Patient Management**: Add, edit, view patient records
- **Medical Records**: Vital signs, diagnoses, prescriptions, lab results
- **Appointments**: Schedule, manage, and track appointments
- **Offline-First**: Works without internet, syncs when connected
- **Real-time Updates**: BLoC state management for reactive UI

### 🎨 User Experience
- **Modern UI**: Clean, healthcare-focused design
- **Responsive**: Works on all screen sizes
- **Accessibility**: Screen reader support and high contrast
- **Intuitive Navigation**: Bottom navigation with conditional access

## 🚀 Quick Start

### Prerequisites
- Flutter SDK (3.8.1 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code
- Android device or emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd my_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code (for Hive models)**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 📱 App Flow & Navigation

### Authentication Flow
```
Sign In Screen
    ↓
[New User] → Create Account → Email OTP → Phone Verification → Phone OTP → Home
    ↓
[Existing User] → Home (if verified) / Verification Flow (if not verified)
    ↓
[Forgot Password] → Reset Email → Email Sent Confirmation
```

### Main App Flow
```
Home Screen (with verification banner if not verified)
    ↓
├── GP Tab (disabled until verified)
├── Appointments Tab
├── Marketplace Tab
└── Profile Tab
```

## 🏗️ Project Structure

```
lib/
├── main.dart                          # App entry point
├── blocs/                            # State Management (BLoC)
│   ├── auth/                         # Authentication BLoC
│   │   ├── auth_bloc.dart
│   │   ├── auth_event.dart
│   │   └── auth_state.dart
│   ├── patient/                      # Patient Management BLoC
│   │   ├── patient_bloc.dart
│   │   ├── patient_event.dart
│   │   └── patient_state.dart
│   └── observation/                  # Medical Records BLoC
│       ├── observation_bloc.dart
│       ├── observation_event.dart
│       └── observation_state.dart
├── core/                            # Core utilities and constants
│   ├── constants/                   # App constants
│   │   ├── app_colors.dart
│   │   └── app_text_styles.dart
│   ├── design_system/              # Design tokens and theme
│   │   └── design_tokens.dart
│   ├── di/                         # Dependency injection
│   │   └── service_locator.dart
│   └── theme/                      # App theme
│       └── app_theme.dart
├── models/                         # Data models
│   ├── simple_patient.dart        # Simplified patient model
│   ├── medical_record.dart        # Medical records model
│   └── auth/                       # Auth models (in auth_state.dart)
├── repositories/                   # Data layer
│   ├── patient_repository.dart
│   └── observation_repository.dart
├── routes/                         # Navigation
│   └── app_routes.dart
├── screens/                        # UI Screens
│   ├── auth/                       # Authentication screens
│   │   ├── sign_in_screen.dart
│   │   ├── create_account_screen.dart
│   │   ├── forgot_password_screen.dart
│   │   ├── email_verification_screen.dart
│   │   ├── phone_verification_screen.dart
│   │   ├── phone_otp_verification_screen.dart
│   │   └── welcome_screen.dart
│   ├── home/                       # Home screen and widgets
│   │   ├── home_screen.dart
│   │   └── widgets/
│   ├── main/                       # Main app container
│   │   └── main_screen.dart
│   ├── appointments/               # Appointments management
│   ├── marketplace/                # Marketplace features
│   ├── my_records/                 # Medical records (GP)
│   └── profile/                    # User profile
├── services/                       # Business logic services
│   ├── auth_service.dart          # Authentication service
│   ├── api_service.dart           # API communication
│   └── storage_service.dart       # Local storage
└── widgets/                        # Reusable UI components
    ├── custom_button.dart
    ├── custom_text_field.dart
    ├── otp_input_field.dart
    └── custom_card.dart
```

## 🔧 Key Technologies & Packages

### Core Dependencies
- **flutter_bloc**: State management with BLoC pattern
- **equatable**: Value equality for models and states
- **hive & hive_flutter**: Local database for offline storage
- **http**: HTTP client for API communication
- **google_fonts**: Typography (DM Sans font family)

### Development Dependencies
- **build_runner**: Code generation
- **hive_generator**: Hive type adapter generation
- **json_serializable**: JSON serialization
- **flutter_lints**: Code quality and linting
- **bloc_test**: Testing BLoC components
- **mocktail**: Mocking for tests

## 🎨 Design System

### Color Palette
- **Primary**: Kiwi Green (#6BA86F) - Healthcare theme
- **Background**: Light Grey (#F4F4F2) - Clean, medical feel
- **Text**: Dark Grey (#2E2E2E) - High contrast for accessibility
- **Success**: Green (#4CAF50) - Positive actions
- **Warning**: Orange (#FF9800) - Caution states
- **Error**: Red (#F44336) - Error states

### Typography
- **Font Family**: DM Sans (Google Fonts)
- **Weights**: ExtraLight (200), Regular (400), Medium (500), SemiBold (600), Bold (700)
- **Scale**: 18px and 20px base sizes with proper line heights

### Spacing System
- **Base Unit**: 4px
- **Scale**: 4, 8, 12, 16, 20, 24, 32, 40, 48, 64px
- **Consistent**: All spacing follows the 4px grid system

## 🔐 Authentication System

### User Verification Flow
1. **Account Creation**: User provides basic information
2. **Email Verification**: 4-digit OTP sent to email
3. **Phone Verification**: User enters phone number
4. **Phone OTP**: 6-digit OTP sent via SMS
5. **Account Verified**: Full access to all features

### Security Features
- **Progressive Access**: Features unlock as verification completes
- **Session Management**: Secure token-based authentication
- **Local Storage**: Encrypted user data with Hive
- **Mock OTP System**: For development (check console for codes)

### Auth States
```dart
enum AuthStatus {
  unknown,
  authenticated,
  unauthenticated,
  emailVerificationPending,
  phoneVerificationPending,
  kycPending,
  fullyVerified,
}
```

## 📊 Data Models

### SimplePatient Model
```dart
class SimplePatient {
  final String id;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;
  final String gender;
  final String? phoneNumber;
  final String? email;
  final List<String>? allergies;
  final List<String>? medications;
  // ... additional fields
}
```

### MedicalRecord Model
```dart
class MedicalRecord {
  final String id;
  final String patientId;
  final String type; // 'vital_signs', 'diagnosis', 'prescription', etc.
  final String title;
  final Map<String, dynamic> data; // Flexible data storage
  final DateTime recordDate;
  final String? doctorName;
  // ... additional fields
}
```

## 🧪 Testing & Development

### Running Tests
```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/blocs/auth_bloc_test.dart
```

### Code Generation
```bash
# Generate Hive adapters and JSON serialization
flutter packages pub run build_runner build

# Watch for changes and auto-generate
flutter packages pub run build_runner watch

# Clean and rebuild
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### Development Tips
- **Hot Reload**: Use `r` in terminal for quick UI updates
- **Hot Restart**: Use `R` for full app restart
- **Debug Console**: Check for mock OTP codes during testing
- **State Inspection**: Use Flutter Inspector for BLoC state debugging

## 📱 Testing the App

### Authentication Flow Testing
1. **Start App**: Opens to Sign In screen
2. **Create Account**:
   - Fill: First Name, Last Name, Email, Password
   - Submit → Email OTP screen
3. **Email Verification**:
   - Check console for 4-digit OTP
   - Enter OTP → Phone verification screen
4. **Phone Verification**:
   - Enter phone number → Phone OTP screen
   - Check console for 6-digit OTP
   - Enter OTP → Success dialog → Home screen
5. **Verified User**: All tabs accessible, no verification banner

### Mock Data
- **OTP Codes**: Printed in console during development
- **Patient Data**: Auto-generated mock patients
- **Medical Records**: Sample vital signs and appointments

## 🚀 Deployment

### Android Build
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# App Bundle (for Play Store)
flutter build appbundle --release
```

### iOS Build
```bash
# Debug build
flutter build ios --debug

# Release build
flutter build ios --release
```

## 🔧 Configuration

### Environment Setup
1. **Flutter Version**: Ensure Flutter 3.8.1+ is installed
2. **Dependencies**: Run `flutter pub get` after cloning
3. **Code Generation**: Run build_runner for Hive adapters
4. **Device Setup**: Enable developer mode on Android devices

### App Configuration
- **Package Name**: `com.example.my_app`
- **App Name**: AgriHealth
- **Minimum SDK**: Android API 21 (Android 5.0)
- **Target SDK**: Android API 34

## 🤝 Contributing

### Development Workflow
1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/amazing-feature`)
3. **Commit** changes (`git commit -m 'Add amazing feature'`)
4. **Push** to branch (`git push origin feature/amazing-feature`)
5. **Open** a Pull Request

### Code Standards
- **Linting**: Follow Flutter lints configuration
- **Formatting**: Use `dart format` before committing
- **Testing**: Add tests for new features
- **Documentation**: Update README for significant changes

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support & Troubleshooting

### Common Issues

**Build Errors**
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter packages pub run build_runner build --delete-conflicting-outputs
```

**Hive Errors**
```bash
# Regenerate Hive adapters
flutter packages pub run build_runner build --delete-conflicting-outputs
```

**Authentication Issues**
- Check console for mock OTP codes
- Ensure proper navigation flow
- Verify BLoC state transitions

### Getting Help
- **Issues**: Report bugs via GitHub Issues
- **Documentation**: Check inline code comments
- **Flutter Docs**: [flutter.dev](https://flutter.dev)
- **BLoC Guide**: [bloclibrary.dev](https://bloclibrary.dev)

---

**Built with ❤️ using Flutter & BLoC**
