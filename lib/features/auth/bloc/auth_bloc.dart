import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repo;

  AuthBloc(this._repo) : super(AuthInitial()) {
    on<SignupRequested>(_onSignup);
    on<OtpVerifyRequested>(_onVerifyOtp);
    on<OtpResendRequested>(_onResendOtp);
    on<LoginRequested>(_onLogin);
    on<ForgotPasswordRequested>(_onForgotPassword);
    on<ResetPasswordRequested>(_onResetPassword);
  }

  Future<void> _onSignup(SignupRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _repo.signup(e.email, e.password);
      emit(AuthOtpSent(email: e.email));
    } catch (err) {
      emit(AuthError(_repo.toHumanError(err)));
    }
  }

  Future<void> _onVerifyOtp(OtpVerifyRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _repo.verifyOtp(e.email, e.code);
      emit(AuthSuccess());
    } catch (err) {
      emit(AuthError(_repo.toHumanError(err)));
    }
  }

  Future<void> _onResendOtp(OtpResendRequested e, Emitter<AuthState> emit) async {
    try {
      await _repo.resendOtp(e.email);
      emit(AuthOtpResent());
    } catch (err) {
      emit(AuthError(_repo.toHumanError(err)));
    }
  }

  Future<void> _onLogin(LoginRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _repo.login(e.email, e.password);
      emit(AuthSuccess());
    } catch (err) {
      emit(AuthError(_repo.toHumanError(err)));
    }
  }

  Future<void> _onForgotPassword(ForgotPasswordRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _repo.forgotPassword(e.email);
      emit(AuthOtpSent(email: e.email, isReset: true));
    } catch (err) {
      emit(AuthError(_repo.toHumanError(err)));
    }
  }

  Future<void> _onResetPassword(ResetPasswordRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _repo.resetPassword(e.email, e.code, e.newPassword);
      emit(AuthPasswordReset());
    } catch (err) {
      emit(AuthError(_repo.toHumanError(err)));
    }
  }
}
