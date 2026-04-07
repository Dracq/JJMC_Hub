import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../screens/complete_profile_screen.dart';
import '../../screens/home_screen.dart';
import '../../screens/login_screen.dart';
import '../../screens/splash_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final path = state.uri.toString();
      final isLogin = path == '/login';
      final isCompleteProfile = path == '/complete-profile';

      if (authState.isLoading || !authState.hasValue) return null;

      final isAuth = authState.value != null;

      if (!isAuth) {
        if (isLogin) return null;
        return '/login';
      }

      if (currentUser.isLoading) return null;

      final hasProfile = currentUser.asData?.value != null;

      if (!hasProfile && !isCompleteProfile) {
        return '/complete-profile';
      }

      if (hasProfile && (isLogin || isCompleteProfile || path == '/')) {
        return '/home';
      }

      if (!hasProfile && path == '/') {
        return '/complete-profile';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/complete-profile',
        builder: (context, state) => const CompleteProfileScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
    ],
  );
});

