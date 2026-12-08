
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../widgets/admin/admin_dashboard_layout.dart';

class AdminPengaduanDashboardScreen extends StatefulWidget {
  const AdminPengaduanDashboardScreen({super.key});

  @override
  State<AdminPengaduanDashboardScreen> createState() =>
      _AdminPengaduanDashboardScreenState();
}

class _AdminPengaduanDashboardScreenState
    extends State<AdminPengaduanDashboardScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    final user = await ApiService.getUser();

    if (!mounted) return;

    if (user == null || user['role'] != 'admin_pengaduan') {
      await ApiService.clearSession();

      if (!mounted) return;

      context.go('/admin/login');
      return;
    }

    setState(() {
      _user = user;
      _isLoading = false;
    });
  }

  void _bukaDaftarPengaduan() {
    context.push('/admin/pengaduan/daftar');
  }

  void _bukaPilihDetail() {
    context.push('/admin/pengaduan/pilih/detail');
  }

  void _bukaPilihPembaruan() {
    context.push('/admin/pengaduan/pilih/pembaruan');
  }

  void _bukaMonitoring() {
    context.push('/admin/pengaduan/monitoring');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.copper,
          ),
        ),
      );
    }

    return AdminDashboardLayout(
      title: 'Dashboard Admin Pengaduan',
      subtitle: 'Pengelolaan pengaduan masyarakat',
      role: 'Admin Pengaduan',
      roleIcon: Icons.report_problem_rounded,
      selectedIndex: 0,
      menuItems: [
        AdminMenuItem(
          label: 'Dashboard',
          icon: Icons.dashboard_rounded,
          onTap: () => context.go('/admin/pengaduan'),
        ),
        AdminMenuItem(
          label: 'Daftar Pengaduan',
          icon: Icons.assignment_rounded,
          onTap: _bukaDaftarPengaduan,
        ),
        AdminMenuItem(
          label: 'Monitoring',
          icon: Icons.analytics_rounded,
          onTap: _bukaMonitoring,
        ),
      ],
      child: _buildDashboardContent(),
    );
  }

  Widget _buildDashboardContent() {
    final name = _user?['name'] ?? 'Admin Pengaduan';

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard Admin Pengaduan',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Selamat datang kembali, $name.',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 24),
          _buildWelcomeCard(name),
          const SizedBox(height: 26),
          Text(
            'Pengelolaan Pengaduan',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 14),

          _buildMenuCard(
            title: 'Daftar Pengaduan',
            description:
                'Lihat dan periksa laporan pengaduan yang masuk dari masyarakat.',
            icon: Icons.assignment_rounded,
            onTap: _bukaDaftarPengaduan,
          ),

          _buildMenuCard(
            title: 'Detail Pengaduan',
            description:
                'Pilih laporan untuk melihat informasi dan kelengkapannya.',
            icon: Icons.description_rounded,
            onTap: _bukaPilihDetail,
          ),

          _buildMenuCard(
            title: 'Pembaruan Status',
            description:
                'Pilih laporan untuk memperbarui status dan memberikan tanggapan.',
            icon: Icons.update_rounded,
            onTap: _bukaPilihPembaruan,
          ),

          const SizedBox(height: 18),
          _buildMonitoringCard(),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(String name) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.report_problem_rounded,
            color: AppColors.lightCopper,
            size: 30,
          ),
          const SizedBox(height: 16),
          Text(
            'Selamat Datang, $name',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Anda masuk sebagai Admin Pengaduan. '
            'Kelola laporan masyarakat dan pantau proses '
            'penanganannya melalui dashboard ini.',
            style: GoogleFonts.inter(
              fontSize: 12,
              height: 1.6,
              color: AppColors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.line),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.softCopper,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.copperDark,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.charcoal,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        description,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          height: 1.5,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 15,
                  color: AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMonitoringCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _bukaMonitoring,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: AppColors.softCopper,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.analytics_rounded,
                color: AppColors.copperDark,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Monitoring pengaduan digunakan untuk '
                  'memantau proses penanganan laporan masyarakat '
                  'agar dapat ditindaklanjuti dengan baik. '
                  'Tekan untuk membuka monitoring.',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    height: 1.6,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: AppColors.copperDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
