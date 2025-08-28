import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;

  AuthBloc({required AuthService authService})
    : _authService = authService,
      super(const AuthInitial()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<SignInRequested>(_onSignInRequested);
    on<SignInWithOtpRequested>(_onSignInWithOtpRequested);
    on<SignInWithPhoneOtpRequested>(_onSignInWithPhoneOtpRequested);
    on<SignUpRequested>(_onSignUpRequested);
    on<VerifyEmailRequested>(_onVerifyEmailRequested);
    on<ResendEmailOtpRequested>(_onResendEmailOtpRequested);
    on<VerifyPhoneRequested>(_onVerifyPhoneRequested);
    on<VerifyPhoneOtpRequested>(_onVerifyPhoneOtpRequested);
    on<ResendPhoneOtpRequested>(_onResendPhoneOtpRequested);
    on<CompleteKycRequested>(_onCompleteKycRequested);
    on<SignOutRequested>(_onSignOutRequested);
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());

      final user = await _authService.getCurrentUser();
      if (user == null) {
        emit(const AuthUnauthenticated());
        return;
      }

      // Determine auth status based on verification state
      if (!user.isEmailVerified) {
        emit(AuthEmailVerificationPending(user: user, email: user.email));
      } else if (!user.isPhoneVerified) {
        emit(AuthKycPending(user: user));
      } else if (!user.isKycCompleted) {
        emit(AuthKycPending(user: user));
      } else {
        emit(AuthAuthenticated(user: user, status: AuthStatus.fullyVerified));
      }
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onSignInRequested(
    SignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());

      final user = await _authService.signIn(
        email: event.email,
        password: event.password,
      );

      if (!user.isEmailVerified) {
        emit(AuthEmailVerificationPending(user: user, email: user.email));
      } else if (!user.isPhoneVerified) {
        emit(AuthKycPending(user: user));
      } else if (!user.isKycCompleted) {
        emit(AuthKycPending(user: user));
      } else {
        emit(AuthAuthenticated(user: user, status: AuthStatus.fullyVerified));
      }
    } catch (e) {
      emit(
        AuthError(
          message: e.toString(),
          previousState: const AuthUnauthenticated(),
        ),
      );
    }
  }

  Future<void> _onSignInWithOtpRequested(
    SignInWithOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());

      // Create user session for OTP sign-in
      final user = await _authService.signInWithOtp(email: event.email);

      // Send email OTP
      await _authService.resendEmailOtp();

      // Move to email verification
      emit(AuthEmailVerificationPending(user: user, email: user.email));
    } catch (e) {
      emit(
        AuthError(
          message: e.toString(),
          previousState: const AuthUnauthenticated(),
        ),
      );
    }
  }

  Future<void> _onSignInWithPhoneOtpRequested(
    SignInWithPhoneOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());

      // Create user session for phone OTP sign-in
      final user = await _authService.signInWithPhoneOtp(
        phoneNumber: event.phoneNumber,
      );

      // Send phone OTP
      await _authService.sendPhoneOtp(phoneNumber: event.phoneNumber);

      // Move to phone verification
      emit(
        AuthPhoneVerificationPending(
          user: user,
          phoneNumber: event.phoneNumber,
        ),
      );
    } catch (e) {
      emit(
        AuthError(
          message: e.toString(),
          previousState: const AuthUnauthenticated(),
        ),
      );
    }
  }

  Future<void> _onSignUpRequested(
    SignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());

      final user = await _authService.signUp(
        firstName: event.firstName,
        lastName: event.lastName,
        email: event.email,
        password: event.password,
      );

      // After signup, always need email verification
      emit(AuthEmailVerificationPending(user: user, email: user.email));
    } catch (e) {
      emit(
        AuthError(
          message: e.toString(),
          previousState: const AuthUnauthenticated(),
        ),
      );
    }
  }

  Future<void> _onVerifyEmailRequested(
    VerifyEmailRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());

      final user = await _authService.verifyEmail(otp: event.otp);

      // After email verification, move to phone verification
      emit(AuthKycPending(user: user));
    } catch (e) {
      final currentState = state;

      // If session error, try to restore from current user
      if (e.toString().contains('No user session found')) {
        final currentUser = await _authService.getCurrentUser();
        if (currentUser != null &&
            currentState is AuthEmailVerificationPending) {
          emit(
            AuthError(
              message: 'Session restored. Please try again.',
              previousState: AuthEmailVerificationPending(
                user: currentUser,
                email: currentUser.email,
              ),
            ),
          );
          return;
        }
      }

      if (currentState is AuthEmailVerificationPending) {
        emit(AuthError(message: e.toString(), previousState: currentState));
      } else {
        emit(AuthError(message: e.toString()));
      }
    }
  }

  Future<void> _onResendEmailOtpRequested(
    ResendEmailOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _authService.resendEmailOtp();
      emit(const AuthSuccess(message: 'OTP sent successfully'));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onVerifyPhoneRequested(
    VerifyPhoneRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      // Store the current state before emitting loading
      final currentState = state;
      if (currentState is! AuthKycPending) {
        emit(AuthError(message: 'Invalid state for phone verification'));
        return;
      }

      emit(const AuthLoading());

      await _authService.sendPhoneOtp(phoneNumber: event.phoneNumber);

      emit(
        AuthPhoneVerificationPending(
          user: currentState.user,
          phoneNumber: event.phoneNumber,
        ),
      );
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onVerifyPhoneOtpRequested(
    VerifyPhoneOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());

      final user = await _authService.verifyPhone(otp: event.otp);

      // After phone verification, user is fully verified
      emit(AuthAuthenticated(user: user, status: AuthStatus.fullyVerified));
    } catch (e) {
      final currentState = state;

      // If session error, try to restore from current user
      if (e.toString().contains('No user session found')) {
        final currentUser = await _authService.getCurrentUser();
        if (currentUser != null &&
            currentState is AuthPhoneVerificationPending) {
          emit(
            AuthError(
              message: 'Session restored. Please try again.',
              previousState: AuthPhoneVerificationPending(
                user: currentUser,
                phoneNumber: currentState.phoneNumber,
              ),
            ),
          );
          return;
        }
      }

      if (currentState is AuthPhoneVerificationPending) {
        emit(AuthError(message: e.toString(), previousState: currentState));
      } else {
        emit(AuthError(message: e.toString()));
      }
    }
  }

  Future<void> _onResendPhoneOtpRequested(
    ResendPhoneOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _authService.resendPhoneOtp();
      emit(const AuthSuccess(message: 'OTP sent successfully'));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onCompleteKycRequested(
    CompleteKycRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());

      final user = await _authService.completeKyc(
        idDocument: event.idDocument,
        personalInfo: event.personalInfo,
      );

      emit(AuthAuthenticated(user: user, status: AuthStatus.fullyVerified));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _authService.signOut();
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }
}
