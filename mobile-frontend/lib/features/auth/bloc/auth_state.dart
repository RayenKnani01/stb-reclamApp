import 'package:equatable/equatable.dart';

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

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthAuthenticated extends AuthState {
  final String userId;
  final String fullName;
  final String email;
  final String role;

  const AuthAuthenticated({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.role,
  });

  @override
  List<Object?> get props => [userId, fullName, email, role];
}

class AuthOtpPending extends AuthState {
  final String pendingId;
  final String email;

  const AuthOtpPending({required this.pendingId, required this.email});

  @override
  List<Object?> get props => [pendingId, email];
}

class AuthError extends AuthState {
  final String message;
  final String? errorCode;

  const AuthError({required this.message, this.errorCode});

  @override
  List<Object?> get props => [message, errorCode];
}

class AuthOtpResent extends AuthState {
  final String pendingId;
  final String message;

  const AuthOtpResent({required this.pendingId, required this.message});

  @override
  List<Object?> get props => [pendingId, message];
}

class AuthForgotPasswordSent extends AuthState {
  final String email;
  final String message;

  const AuthForgotPasswordSent({required this.email, required this.message});

  @override
  List<Object?> get props => [email, message];
}

class AuthPasswordResetSuccess extends AuthState {
  final String message;

  const AuthPasswordResetSuccess(this.message);

  @override
  List<Object?> get props => [message];
}
