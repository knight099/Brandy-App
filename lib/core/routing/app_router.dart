import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/insights/presentation/content_optimization_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/studio/presentation/creator_studio_screen.dart';
import '../../features/brand/presentation/media_kit_screen.dart';
import '../../presentation/app_shell.dart';
import '../../providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isAuth = authState.isAuthenticated;
      final location = state.uri.toString();
      final isLoggingIn = location == '/login';
      final isRegistering = location == '/register';
      final isOnboarding = location == '/onboarding';

      if (!isAuth && !isLoggingIn && !isRegistering && !isOnboarding) {
        return '/onboarding'; // Default entry point for new users
      }

      if (isAuth && (isLoggingIn || isRegistering || isOnboarding)) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const AppShell(),
      ),
      GoRoute(
        path: '/optimize/:id',
        builder: (context, state) {
          final contentId = state.pathParameters['id']!;
          return ContentOptimizationScreen(contentId: contentId);
        },
      ),
      GoRoute(
        path: '/studio',
        builder: (context, state) => const CreatorStudioScreen(),
      ),
      GoRoute(
        path: '/media-kit',
        builder: (context, state) => const MediaKitScreen(),
      ),
    ],
  );
});
