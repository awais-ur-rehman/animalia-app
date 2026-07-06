import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/otp_input.dart';
import '../bloc/auth_bloc.dart';
import '../data/auth_repository.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(AuthRepository(sl<ApiClient>(), sl<SecureStorage>())),
      child: const _ForgotPasswordView(),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final _email = TextEditingController();
  final _newPassword = TextEditingController();
  String? _otpCode;
  String? _sentEmail;

  @override
  void dispose() {
    _email.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthOtpSent && state.isReset) {
          setState(() => _sentEmail = state.email);
        }
        if (state is AuthPasswordReset) {
          AppToast.show(context, 'Password updated! Please sign in.');
          context.go('/auth/login');
        }
        if (state is AuthError) AppToast.show(context, state.message, type: ToastType.error);
      },
      child: AppScaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 48, 32, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: const Icon(Icons.arrow_back, size: 24, color: AppColors.primary),
                ),
                const SizedBox(height: 32),
                Text('Reset\nPassword', style: AppTextStyles.display),
                const SizedBox(height: 48),
                if (_sentEmail == null) ...[
                  AppTextField(
                    label: 'Email',
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 40),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) => AppButton(
                      label: 'Send Reset Code',
                      loading: state is AuthLoading,
                      onTap: () => context.read<AuthBloc>().add(ForgotPasswordRequested(email: _email.text.trim())),
                    ),
                  ),
                ] else ...[
                  Text(
                    'Enter the code sent to $_sentEmail and your new password.',
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: 32),
                  OtpInput(onCompleted: (code) => setState(() => _otpCode = code)),
                  const SizedBox(height: 24),
                  AppTextField(
                    label: 'New Password',
                    controller: _newPassword,
                    obscure: true,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 40),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) => AppButton(
                      label: 'Update Password',
                      loading: state is AuthLoading,
                      onTap: _otpCode != null
                          ? () => context.read<AuthBloc>().add(ResetPasswordRequested(
                                email: _sentEmail!,
                                code: _otpCode!,
                                newPassword: _newPassword.text,
                              ))
                          : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
