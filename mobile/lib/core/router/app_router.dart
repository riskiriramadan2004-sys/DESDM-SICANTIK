
import 'package:go_router/go_router.dart';

import '../../models/informasi/information_model.dart';

import '../../screens/auth/login_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/informasi/informasi_screen.dart';
import '../../screens/informasi/detail_informasi_screen.dart';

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
      // HALAMAN BERANDA
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),

      // HALAMAN INFORMASI PUBLIK
      GoRoute(
        path: '/informasi',
        name: 'informasi',
        builder: (context, state) => const InformasiScreen(),
      ),

      // HALAMAN DETAIL INFORMASI
      GoRoute(
        path: '/informasi/detail',
        name: 'detail-informasi',
        builder: (context, state) {
          final information = state.extra as InformationModel;

          return DetailInformasiScreen(
            information: information,
          );
        },
      ),

      // LOGIN ADMIN
      GoRoute(
        path: '/admin/login',
        name: 'admin-login',
        builder: (context, state) => const LoginScreen(),
      ),

      // DASHBOARD SUPER ADMIN
      GoRoute(
        path: '/admin/super',
        name: 'super-admin',
        builder: (context, state) =>
            const SuperAdminDashboardScreen(),
      ),

      // DASHBOARD ADMIN INFORMASI
      GoRoute(
        path: '/admin/informasi',
        name: 'admin-informasi',
        builder: (context, state) =>
            const AdminInformasiDashboardScreen(),
      ),

      // DASHBOARD ADMIN PENGADUAN
      GoRoute(
        path: '/admin/pengaduan',
        name: 'admin-pengaduan',
        builder: (context, state) =>
            const AdminPengaduanDashboardScreen(),
      ),

      // DASHBOARD ADMIN BANTUAN
      GoRoute(
        path: '/admin/bantuan',
        name: 'admin-bantuan',
        builder: (context, state) =>
            const AdminBantuanDashboardScreen(),
      ),

      // DASHBOARD ADMIN LAYANAN
      GoRoute(
        path: '/admin/layanan',
        name: 'admin-layanan',
        builder: (context, state) =>
            const AdminLayananDashboardScreen(),
      ),
    ],
  );
}
