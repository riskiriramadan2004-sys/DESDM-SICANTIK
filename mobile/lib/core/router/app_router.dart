import 'package:go_router/go_router.dart';

import '../../screens/auth/login_screen.dart';
import '../../screens/home/home_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/admin/login',
        name: 'admin-login',
        builder: (context, state) => const LoginScreen(),
      ),
    ],
  );
}
