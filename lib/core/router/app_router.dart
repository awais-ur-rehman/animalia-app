import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/di/service_locator.dart';
import '../../core/storage/secure_storage.dart';
import '../../core/storage/app_database.dart';
import '../../features/auth/ui/login_screen.dart';
import '../../features/auth/ui/signup_screen.dart';
import '../../features/auth/ui/otp_screen.dart';
import '../../features/auth/ui/forgot_password_screen.dart';
import '../../features/onboarding/ui/child_profile_screen.dart';
import '../../features/library/ui/library_screen.dart';
import '../../features/learning/ui/learning_screen.dart';
import '../../features/quiz/ui/quiz_screen.dart';
import '../../features/quiz/ui/quiz_tab_screen.dart';
import '../../features/profile/ui/profile_screen.dart';
import '../../shared/widgets/floating_nav_bar.dart';
import '../../shared/widgets/app_scaffold.dart';

final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) async {
    final loc = state.uri.toString();
    final token = await sl<SecureStorage>().getAccessToken();

    if (loc == '/splash') {
      if (token == null) return '/auth/login';
      final child = await sl<AppDatabase>().getChildProfile();
      return child == null ? '/onboarding' : '/library';
    }

    if (token == null) {
      if (loc.startsWith('/auth')) return null;
      return '/auth/login';
    }

    final child = await sl<AppDatabase>().getChildProfile();
    if (child == null) {
      if (loc == '/onboarding') return null;
      return '/onboarding';
    }

    if (loc.startsWith('/auth') || loc == '/onboarding') return '/library';

    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: (ctx, s) => const _SplashScreen()),
    GoRoute(path: '/auth/login', builder: (ctx, s) => const LoginScreen()),
    GoRoute(path: '/auth/signup', builder: (ctx, s) => const SignupScreen()),
    GoRoute(
      path: '/auth/otp',
      builder: (ctx, s) => OtpScreen(email: s.extra as String),
    ),
    GoRoute(path: '/auth/forgot-password', builder: (ctx, s) => const ForgotPasswordScreen()),
    GoRoute(path: '/onboarding', builder: (ctx, s) => const ChildProfileScreen()),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      pageBuilder: (context, state, child) => NoTransitionPage(
        child: _ShellScaffold(location: state.uri.toString(), child: child),
      ),
      routes: [
        GoRoute(
          path: '/library',
          pageBuilder: (ctx, s) => const NoTransitionPage(child: LibraryScreen()),
        ),
        GoRoute(
          path: '/quiz-tab',
          pageBuilder: (ctx, s) => const NoTransitionPage(child: QuizTabScreen()),
        ),
        GoRoute(
          path: '/profile',
          pageBuilder: (ctx, s) => const NoTransitionPage(child: ProfileScreen()),
        ),
      ],
    ),
    GoRoute(
      path: '/animal/:id',
      builder: (ctx, s) => LearningScreen(animalId: s.pathParameters['id']!),
    ),
    GoRoute(
      path: '/quiz/:id',
      builder: (ctx, s) => QuizScreen(animalId: s.pathParameters['id']!),
    ),
  ],
);

class _ShellScaffold extends StatelessWidget {
  final Widget child;
  final String location;

  const _ShellScaffold({required this.child, required this.location});

  int get _currentIndex {
    if (location.startsWith('/quiz-tab')) return 1;
    if (location.startsWith('/profile')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      extendBehindNav: true,
      body: child,
      bottomNavigationBar: FloatingNavBar(
        currentIndex: _currentIndex,
        onTap: (i) {
          switch (i) {
            case 0:
              context.go('/library');
            case 1:
              context.go('/quiz-tab');
            case 2:
              context.go('/profile');
          }
        },
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: Center(child: CircularProgressIndicator(color: Color(0xFF0D0D0D))),
    );
  }
}
