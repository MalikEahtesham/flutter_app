import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class CheckAuthStatus extends AuthEvent {
  const CheckAuthStatus();
}

class SignInRequested extends AuthEvent {
  final String email;
  final String password;

  const SignInRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class SignInWithOtpRequested extends AuthEvent {
  final String email;

  const SignInWithOtpRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

class SignInWithPhoneOtpRequested extends AuthEvent {
  final String phoneNumber;

  const SignInWithPhoneOtpRequested({required this.phoneNumber});

  @override
  List<Object?> get props => [phoneNumber];
}

class SignUpRequested extends AuthEvent {
  final String firstName;
  final String lastName;
  final String email;
  final String password;

  const SignUpRequested({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [firstName, lastName, email, password];
}

class VerifyEmailRequested extends AuthEvent {
  final String otp;

  const VerifyEmailRequested({required this.otp});

  @override
  List<Object?> get props => [otp];
}

class ResendEmailOtpRequested extends AuthEvent {
  const ResendEmailOtpRequested();
}

class VerifyPhoneRequested extends AuthEvent {
  final String phoneNumber;

  const VerifyPhoneRequested({required this.phoneNumber});

  @override
  List<Object?> get props => [phoneNumber];
}

class VerifyPhoneOtpRequested extends AuthEvent {
  final String otp;

  const VerifyPhoneOtpRequested({required this.otp});

  @override
  List<Object?> get props => [otp];
}

class ResendPhoneOtpRequested extends AuthEvent {
  const ResendPhoneOtpRequested();
}

class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}

class CompleteKycRequested extends AuthEvent {
  final String? idDocument;
  final Map<String, dynamic>? personalInfo;

  const CompleteKycRequested({this.idDocument, this.personalInfo});

  @override
  List<Object?> get props => [idDocument, personalInfo];
}
