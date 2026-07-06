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
import '../bloc/auth_bloc.dart';
import '../data/auth_repository.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(AuthRepository(sl<ApiClient>(), sl<SecureStorage>())),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) context.go('/library');
        if (state is AuthError) AppToast.show(context, state.message, type: ToastType.error);
      },
      child: AppScaffold(
        body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 64, 32, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Welcome\nBack!', style: AppTextStyles.display),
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
                      textInputAction: TextInputAction.done,
                      onSubmit: _submit,
                    ),
                    const SizedBox(height: 40),
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) => AppButton(
                        label: 'Sign In',
                        loading: state is AuthLoading,
                        onTap: _submit,
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppButton.secondary(
                      label: 'Sign Up',
                      onTap: () => context.push('/auth/signup'),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: GestureDetector(
                        onTap: () => context.push('/auth/forgot-password'),
                        child: Text(
                          'Forgot your password?',
                          style: AppTextStyles.bodySmall.copyWith(
                            decoration: TextDecoration.underline,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        ),
      ),
    );
  }

  void _submit() {
    context.read<AuthBloc>().add(LoginRequested(email: _email.text.trim(), password: _password.text));
  }
}
