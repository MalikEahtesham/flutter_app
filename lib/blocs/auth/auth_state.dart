import 'package:equatable/equatable.dart';

enum AuthStatus {
  unknown,
  authenticated,
  unauthenticated,
  emailVerificationPending,
  phoneVerificationPending,
  kycPending,
  fullyVerified,
}

enum VerificationStep { none, email, phone, kyc, complete }

class User extends Equatable {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phoneNumber;
  final DateTime? dateOfBirth; // Added for profile matching
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool isKycCompleted;

  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumber,
    this.dateOfBirth, // Added for profile matching
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.isKycCompleted = false,
  });

  bool get isFullyVerified =>
      isEmailVerified && isPhoneVerified && isKycCompleted;

  User copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    DateTime? dateOfBirth,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    bool? isKycCompleted,
  }) {
    return User(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isKycCompleted: isKycCompleted ?? this.isKycCompleted,
    );
  }

  // JSON serialization methods for session persistence
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'isEmailVerified': isEmailVerified,
      'isPhoneVerified': isPhoneVerified,
      'isKycCompleted': isKycCompleted,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      email: json['email'] as String,
      phoneNumber: json['phoneNumber'] as String?,
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'] as String)
          : null,
      isEmailVerified: json['isEmailVerified'] as bool? ?? false,
      isPhoneVerified: json['isPhoneVerified'] as bool? ?? false,
      isKycCompleted: json['isKycCompleted'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    email,
    phoneNumber,
    dateOfBirth,
    isEmailVerified,
    isPhoneVerified,
    isKycCompleted,
  ];
}

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final User user;
  final AuthStatus status;

  const AuthAuthenticated({required this.user, required this.status});

  @override
  List<Object?> get props => [user, status];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthEmailVerificationPending extends AuthState {
  final User user;
  final String email;

  const AuthEmailVerificationPending({required this.user, required this.email});

  @override
  List<Object?> get props => [user, email];
}

class AuthPhoneVerificationPending extends AuthState {
  final User user;
  final String phoneNumber;

  const AuthPhoneVerificationPending({
    required this.user,
    required this.phoneNumber,
  });

  @override
  List<Object?> get props => [user, phoneNumber];
}

class AuthKycPending extends AuthState {
  final User user;

  const AuthKycPending({required this.user});

  @override
  List<Object?> get props => [user];
}

class AuthError extends AuthState {
  final String message;
  final AuthState? previousState;

  const AuthError({required this.message, this.previousState});

  @override
  List<Object?> get props => [message, previousState];
}

class AuthSuccess extends AuthState {
  final String message;

  const AuthSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}
