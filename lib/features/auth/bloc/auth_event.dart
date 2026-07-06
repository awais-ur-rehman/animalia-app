part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SignupRequested extends AuthEvent {
  final String email;
  final String password;
  SignupRequested({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class OtpVerifyRequested extends AuthEvent {
  final String email;
  final String code;
  OtpVerifyRequested({required this.email, required this.code});
  @override
  List<Object?> get props => [email, code];
}

class OtpResendRequested extends AuthEvent {
  final String email;
  OtpResendRequested({required this.email});
  @override
  List<Object?> get props => [email];
}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  LoginRequested({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class ForgotPasswordRequested extends AuthEvent {
  final String email;
  ForgotPasswordRequested({required this.email});
  @override
  List<Object?> get props => [email];
}

class ResetPasswordRequested extends AuthEvent {
  final String email;
  final String code;
  final String newPassword;
  ResetPasswordRequested({required this.email, required this.code, required this.newPassword});
  @override
  List<Object?> get props => [email, code, newPassword];
}
