import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_toast.dart';
import '../bloc/auth_bloc.dart';
import '../data/auth_repository.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(AuthRepository(sl<ApiClient>(), sl<SecureStorage>())),
      child: const _SignupView(),
    );
  }
}

class _SignupView extends StatefulWidget {
  const _SignupView();

  @override
  State<_SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<_SignupView> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthOtpSent) context.push('/auth/otp', extra: state.email);
        if (state is AuthError) AppToast.show(context, state.message, type: ToastType.error);
      },
      child: AppScaffold(
        body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 64, 32, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Create\nAccount', style: AppTextStyles.display),
                    const SizedBox(height: 48),
                    AppTextField(
                      label: 'Email',
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      label: 'Password',
                      controller: _password,
                      obscure: true,
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      label: 'Confirm Password',
                      controller: _confirm,
                      obscure: true,
                      textInputAction: TextInputAction.done,
                      onSubmit: _submit,
                    ),
                    const SizedBox(height: 40),
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) => AppButton(
                        label: 'Create Account',
                        loading: state is AuthLoading,
                        onTap: _submit,
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppButton.secondary(
                      label: 'Already have an account',
                      onTap: () => context.pop(),
                    ),
                  ],
                ),
              ),
        ),
      ),
    );
  }

  void _submit() {
    if (_password.text != _confirm.text) {
      AppToast.show(context, 'Passwords do not match.', type: ToastType.error);
      return;
    }
    context.read<AuthBloc>().add(SignupRequested(email: _email.text.trim(), password: _password.text));
  }
}
