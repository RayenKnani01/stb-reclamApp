import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class RegisterRequested extends AuthEvent {
  final String cin;
  final String numCompte;
  final String fullName;
  final String email;
  final String phone;
  final String password;

  const RegisterRequested({
    required this.cin,
    required this.numCompte,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
  });

  @override
  List<Object?> get props => [cin, numCompte, fullName, email, phone, password];
}

class VerifyOtpRequested extends AuthEvent {
  final String pendingId;
  final String otp;

  const VerifyOtpRequested({required this.pendingId, required this.otp});

  @override
  List<Object?> get props => [pendingId, otp];
}

class ResendOtpRequested extends AuthEvent {
  final String pendingId;

  const ResendOtpRequested(this.pendingId);

  @override
  List<Object?> get props => [pendingId];
}

class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class BiometricLoginRequested extends AuthEvent {
  const BiometricLoginRequested();
}

class ForgotPasswordRequested extends AuthEvent {
  final String email;

  const ForgotPasswordRequested(this.email);

  @override
  List<Object?> get props => [email];
}

class ResetPasswordRequested extends AuthEvent {
  final String email;
  final String otp;
  final String newPassword;

  const ResetPasswordRequested({
    required this.email,
    required this.otp,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [email, otp, newPassword];
}
