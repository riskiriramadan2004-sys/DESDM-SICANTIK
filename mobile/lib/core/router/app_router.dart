import 'package:go_router/go_router.dart';

import '../../models/informasi/information_model.dart';

import '../../screens/auth/login_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/informasi/informasi_screen.dart';
import '../../screens/informasi/detail_informasi_screen.dart';

import '../../screens/admin/super_admin_dashboard_screen.dart';
import '../../screens/admin/admin_informasi_dashboard_screen.dart';
import '../../screens/admin/admin_pengaduan_dashboard_screen.dart';
import '../../screens/admin/admin_layanan_dashboard_screen.dart';
import '../../screens/admin/layanan/daftar_pengajuan_layanan_screen.dart';
import '../../screens/admin/layanan/detail_pengajuan_layanan_screen.dart';
import '../../screens/admin/layanan/pembaruan_pengajuan_layanan_screen.dart';
import '../../screens/admin/layanan/monitoring_layanan_screen.dart';
import '../../screens/admin/layanan/tambah_layanan_screen.dart';

import '../../screens/admin/pengaduan/daftar_pengaduan_screen.dart';
import '../../screens/admin/pengaduan/pilih_pengaduan_screen.dart';
import '../../screens/admin/pengaduan/detail_pengaduan_screen.dart';
import '../../screens/admin/pengaduan/pembaruan_status_screen.dart';
import '../../screens/admin/pengaduan/monitoring_pengaduan_screen.dart';
import '../../screens/admin/admin_bantuan_dashboard_screen.dart';
import '../../screens/admin/bantuan/daftar_pengajuan_bantuan_screen.dart';
import '../../screens/admin/bantuan/detail_pengajuan_bantuan_screen.dart';
import '../../screens/admin/bantuan/verifikasi_bantuan_screen.dart';
import '../../screens/admin/bantuan/monitoring_bantuan_screen.dart';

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
        path: '/informasi',
        name: 'informasi',
        builder: (context, state) => const InformasiScreen(),
      ),
      GoRoute(
        path: '/informasi/detail',
        name: 'detail-informasi',
        builder: (context, state) {
          final information = state.extra as InformationModel;
          return DetailInformasiScreen(information: information);
        },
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
        path: '/admin/layanan',
        name: 'admin-layanan',
        builder: (context, state) =>
            const AdminLayananDashboardScreen(),
      ),

      GoRoute(
        path: '/admin/layanan/daftar',
        name: 'daftar-pengajuan-layanan',
        builder: (context, state) =>
            const DaftarPengajuanLayananScreen(),
        ),
      
      GoRoute(
        path: '/admin/layanan/detail/:id',
        name: 'detail-pengajuan-layanan',
        builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return DetailPengajuanLayananScreen(pengajuanId: id);
           },
          ),
      GoRoute(
        path: '/admin/layanan/pembaruan/:id',
        name: 'pembaruan-pengajuan-layanan',
        builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return PembaruanPengajuanLayananScreen(pengajuanId: id);
          },
        ),
      GoRoute(
        path: '/admin/layanan/monitoring',
        name: 'monitoring-layanan',
        builder: (context, state) =>
          const MonitoringLayananScreen(),
        ),      
        GoRoute(
          path: '/admin/layanan/tambah',
          name: 'tambah-layanan',
          builder: (context, state) => const TambahLayananScreen(),
        ),

      // Daftar Pengaduan
      GoRoute(
        path: '/admin/pengaduan/daftar',
        name: 'daftar-pengaduan',
        builder: (context, state) =>
            const DaftarPengaduanScreen(),
      ),

      // Halaman pemilihan laporan untuk Detail atau Pembaruan Status
      GoRoute(
        path: '/admin/pengaduan/pilih/:tujuan',
        name: 'pilih-pengaduan',
        builder: (context, state) {
          final tujuan = state.pathParameters['tujuan']!;
          return PilihPengaduanScreen(tujuan: tujuan);
        },
      ),

      // Detail Pengaduan
      GoRoute(
        path: '/admin/pengaduan/detail/:id',
        name: 'detail-pengaduan',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return DetailPengaduanScreen(pengaduanId: id);
        },
      ),

      // Pembaruan Status
      GoRoute(
        path: '/admin/pengaduan/pembaruan/:id',
        name: 'pembaruan-status-pengaduan',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return PembaruanStatusScreen(pengaduanId: id);
        },
      ),

      // Monitoring
      GoRoute(
        path: '/admin/pengaduan/monitoring',
        name: 'monitoring-pengaduan',
        builder: (context, state) =>
            const MonitoringPengaduanScreen(),
      ),

            // =========================
      // MODUL BANTUAN
      // =========================

      // Dashboard Admin Bantuan
      GoRoute(
        path: '/admin/bantuan',
        name: 'admin-bantuan',
        builder: (context, state) =>
            const AdminBantuanDashboardScreen(),
      ),

      // Daftar Pengajuan Bantuan
      GoRoute(
        path: '/admin/bantuan/daftar',
        name: 'daftar-pengajuan-bantuan',
        builder: (context, state) =>
            const DaftarPengajuanBantuanScreen(),
      ),

      // Detail Pengajuan Bantuan
      GoRoute(
        path: '/admin/bantuan/detail/:id',
        name: 'detail-pengajuan-bantuan',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return DetailPengajuanBantuanScreen(pengajuanId: id);
        },
      ),

      // Verifikasi Bantuan
      GoRoute(
        path: '/admin/bantuan/verifikasi/:id',
        name: 'verifikasi-bantuan',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return VerifikasiBantuanScreen(pengajuanId: id);
        },
      ),

      // Monitoring Bantuan
      GoRoute(
        path: '/admin/bantuan/monitoring',
        name: 'monitoring-bantuan',
        builder: (context, state) =>
            const MonitoringBantuanScreen(),
      ),
    ],
  );
}
