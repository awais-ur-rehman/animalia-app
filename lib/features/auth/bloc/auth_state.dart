part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {}

class AuthPasswordReset extends AuthState {}

class AuthOtpSent extends AuthState {
  final String email;
  final bool isReset;
  AuthOtpSent({required this.email, this.isReset = false});
  @override
  List<Object?> get props => [email, isReset];
}

class AuthOtpResent extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
  @override
  List<Object?> get props => [message];
}
