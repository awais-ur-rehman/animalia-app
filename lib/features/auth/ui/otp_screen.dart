import 'dart:async';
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
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/otp_input.dart';
import '../bloc/auth_bloc.dart';
import '../data/auth_repository.dart';

class OtpScreen extends StatelessWidget {
  final String email;
  const OtpScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(AuthRepository(sl<ApiClient>(), sl<SecureStorage>())),
      child: _OtpView(email: email),
    );
  }
}

class _OtpView extends StatefulWidget {
  final String email;
  const _OtpView({required this.email});

  @override
  State<_OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<_OtpView> {
  int _cooldown = 0;
  Timer? _timer;
  String? _code;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    setState(() => _cooldown = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _cooldown--);
      if (_cooldown == 0) t.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) context.go('/onboarding');
        if (state is AuthOtpResent) {
          AppToast.show(context, 'New code sent to your email.');
          _startCooldown();
        }
        if (state is AuthError) AppToast.show(context, state.message, type: ToastType.error);
      },
      child: AppScaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 48),
                GestureDetector(
                  onTap: () => context.pop(),
                  child: const Icon(Icons.arrow_back, size: 24, color: AppColors.primary),
                ),
                const SizedBox(height: 32),
                Text('Check your\nemail', style: AppTextStyles.display),
                const SizedBox(height: 12),
                Text(
                  'We sent a 6-digit code to ${widget.email}',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 48),
                OtpInput(onCompleted: (code) => setState(() => _code = code)),
                const SizedBox(height: 40),
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) => AppButton(
                    label: 'Verify',
                    loading: state is AuthLoading,
                    onTap: _code?.length == 6
                        ? () => context.read<AuthBloc>().add(OtpVerifyRequested(email: widget.email, code: _code!))
                        : null,
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: _cooldown > 0
                      ? Text(
                          'Resend in ${_cooldown}s',
                          style: AppTextStyles.bodySmall,
                        )
                      : GestureDetector(
                          onTap: () => context.read<AuthBloc>().add(OtpResendRequested(email: widget.email)),
                          child: Text(
                            'Resend code',
                            style: AppTextStyles.bodySmall.copyWith(
                              decoration: TextDecoration.underline,
                              color: AppColors.primary,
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
}
