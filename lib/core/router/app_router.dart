import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/video_call/presentation/video_call_screen.dart';
import '../../features/user_list/presentation/user_list_screen.dart';
import '../../shared/widgets/splash_screen.dart';

// Router provider
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isOnSplash = state.uri.toString() == '/splash';
      final isOnLogin = state.uri.toString() == '/login';

      // Don't redirect if we're still on splash or already on login
      if (isOnSplash || isOnLogin) {
        return null;
      }

      // If not authenticated and trying to access protected routes, redirect to login
      if (!authState.isLoggedIn) {
        return '/login';
      }

      return null; // No redirect needed
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/users',
        name: 'users',
        builder: (context, state) => const UserListScreen(),
      ),
      GoRoute(
        path: '/video-call',
        name: 'video-call',
        builder: (context, state) {
          final meetingId =
              state.uri.queryParameters['meetingId'] ?? 'default-meeting';
          return VideoCallScreen(meetingId: meetingId);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found: ${state.uri.toString()}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/login'),
              child: const Text('Go to Login'),
            ),
          ],
        ),
      ),
    ),
  );
});

// Route names for easy reference
abstract class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const users = '/users';
  static const videoCall = '/video-call';
}
