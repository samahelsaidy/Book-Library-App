import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/auth_provider.dart';
import 'screens/favorites_page.dart';
import 'screens/home_page.dart';
import 'screens/login_page.dart';
import 'screens/signup_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/home',
    // Route guard. It runs on EVERY navigation.
    redirect: (context, state) {
      final isLoggedIn = ref.read(authProvider) != null;
      final path = state.matchedLocation;
      final isAuthPage = path == '/login' || path == '/signup';

      if (!isLoggedIn && !isAuthPage) return '/login'; // protected page
      if (isLoggedIn && isAuthPage) return '/home'; // already logged in
      return null; // stay where we are (no redirect loop)
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(path: '/signup', builder: (context, state) => const SignUpPage()),
      GoRoute(path: '/home', builder: (context, state) => const HomePage()),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoritesPage(),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
