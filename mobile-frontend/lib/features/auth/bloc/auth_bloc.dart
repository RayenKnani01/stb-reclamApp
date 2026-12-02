import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:local_auth/local_auth.dart';
import '../../../core/network/socket_service.dart';
import '../repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final SocketService _socketService;
  final LocalAuthentication _localAuth = LocalAuthentication();

  AuthBloc(this._authRepository, this._socketService) : super(const AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<VerifyOtpRequested>(_onVerifyOtpRequested);
    on<ResendOtpRequested>(_onResendOtpRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<BiometricLoginRequested>(_onBiometricLoginRequested);
    on<ForgotPasswordRequested>(_onForgotPasswordRequested);
    on<ResetPasswordRequested>(_onResetPasswordRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final result = await _authRepository.login(
        email: event.email,
        password: event.password,
      );

      final user = result['user'];
      await _socketService.connect();
      emit(AuthAuthenticated(
        userId: user['id'],
        fullName: user['fullName'],
        email: user['email'],
        role: user['role'],
      ));
    } on AuthException catch (e) {
      emit(AuthError(message: e.message, errorCode: e.errorCode));
    } catch (e) {
      emit(AuthError(message: 'Erreur de connexion: ${e.toString()}'));
    }
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final result = await _authRepository.register(
        cin: event.cin,
        numCompte: event.numCompte,
        fullName: event.fullName,
        email: event.email,
        phone: event.phone,
        password: event.password,
      );

      emit(AuthOtpPending(
        pendingId: result['pendingId'],
        email: event.email,
      ));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onVerifyOtpRequested(
    VerifyOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _authRepository.verifyOtp(
        pendingId: event.pendingId,
        otp: event.otp,
      );
      // After verification, user needs to login
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onResendOtpRequested(
    ResendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final message = await _authRepository.resendOtp(event.pendingId);
      emit(AuthOtpResent(pendingId: event.pendingId, message: message));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    _socketService.disconnect();
    try {
      await _authRepository.logout();
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final isAuth = await _authRepository.isAuthenticated();
      if (isAuth) {
        final user = await _authRepository.getCurrentUser();
        await _socketService.connect();
        emit(AuthAuthenticated(
          userId: user['_id'],
          fullName: user['fullName'],
          email: user['email'],
          role: user['role'],
        ));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (e) {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onBiometricLoginRequested(
    BiometricLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      if (!canCheck) {
        emit(const AuthError(
          message: 'Authentification biométrique non disponible',
        ));
        return;
      }

      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Confirmez votre identité pour vous connecter',
        options: const AuthenticationOptions(biometricOnly: true),
      );

      if (authenticated) {
        // In real app, retrieve saved credentials and login
        // For now, just check if already authenticated
        add(const AuthCheckRequested());
      }
    } catch (e) {
      emit(const AuthError(message: 'Erreur d\'authentification biométrique'));
    }
  }

  Future<void> _onForgotPasswordRequested(
    ForgotPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final message = await _authRepository.forgotPassword(event.email);
      emit(AuthForgotPasswordSent(email: event.email, message: message));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onResetPasswordRequested(
    ResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final message = await _authRepository.resetPassword(
        email: event.email,
        otp: event.otp,
        newPassword: event.newPassword,
      );
      emit(AuthPasswordResetSuccess(message));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }
}
