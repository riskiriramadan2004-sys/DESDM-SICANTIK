
import 'package:go_router/go_router.dart';

import '../../screens/auth/login_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/admin/super_admin_dashboard_screen.dart';
import '../../screens/admin/admin_informasi_dashboard_screen.dart';
import '../../screens/admin/admin_pengaduan_dashboard_screen.dart';
import '../../screens/admin/admin_bantuan_dashboard_screen.dart';
import '../../screens/admin/admin_layanan_dashboard_screen.dart';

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

      GoRoute(
        path: '/admin/super',
        name: 'super-admin',
        builder: (context, state) =>
            const SuperAdminDashboardScreen(),
      ),

      GoRoute(
        path: '/admin/informasi',
        name: 'admin-informasi',
        builder: (context, state) =>
            const AdminInformasiDashboardScreen(),
      ),

      GoRoute(
        path: '/admin/pengaduan',
        name: 'admin-pengaduan',
        builder: (context, state) =>
            const AdminPengaduanDashboardScreen(),
      ),

      GoRoute(
        path: '/admin/bantuan',
        name: 'admin-bantuan',
        builder: (context, state) =>
            const AdminBantuanDashboardScreen(),
      ),

      GoRoute(
        path: '/admin/layanan',
        name: 'admin-layanan',
        builder: (context, state) =>
            const AdminLayananDashboardScreen(),
      ),
    ],
  );
}
