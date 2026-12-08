import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../widgets/admin/admin_dashboard_layout.dart';

class AdminBantuanDashboardScreen extends StatefulWidget {
  const AdminBantuanDashboardScreen({super.key});

  @override
  State<AdminBantuanDashboardScreen> createState() =>
      _AdminBantuanDashboardScreenState();
}

class _AdminBantuanDashboardScreenState
    extends State<AdminBantuanDashboardScreen> {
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

    if (user == null || user['role'] != 'admin_bantuan') {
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
      title: 'Dashboard Admin Bantuan',
      subtitle: 'Pengelolaan pengajuan dan monitoring bantuan',
      role: 'Admin Bantuan',
      roleIcon: Icons.volunteer_activism_rounded,
      selectedIndex: 0,
      menuItems: [
        AdminMenuItem(
          label: 'Dashboard',
          icon: Icons.dashboard_rounded,
          onTap: () => context.go('/admin/bantuan'),
        ),
        AdminMenuItem(
          label: 'Pengajuan Bantuan',
          icon: Icons.assignment_rounded,
          onTap: () => context.go('/admin/bantuan/daftar'),
        ),
        AdminMenuItem(
          label: 'Monitoring Bantuan',
          icon: Icons.analytics_rounded,
          onTap: () => context.go('/admin/bantuan/monitoring'),
        ),
      ],
      child: _buildDashboardContent(),
    );
  }

  Widget _buildDashboardContent() {
    final name = _user?['name'] ?? 'Admin Bantuan';

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard Admin Bantuan',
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
            'Pengelolaan Bantuan',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 14),

          _buildMenuCard(
            title: 'Pengajuan Bantuan',
            description:
                'Lihat dan periksa pengajuan bantuan yang disampaikan masyarakat.',
            icon: Icons.assignment_rounded,
            onTap: () => context.go('/admin/bantuan/daftar'),
          ),

          _buildMenuCard(
            title: 'Detail Pengajuan',
            description:
                'Periksa data pemohon dan kelengkapan dokumen pengajuan.',
            icon: Icons.description_rounded,
            onTap: () => context.go('/admin/bantuan/daftar'),
          ),

          _buildMenuCard(
            title: 'Verifikasi Bantuan',
            description:
                'Kelola proses pemeriksaan dan tindak lanjut pengajuan bantuan.',
            icon: Icons.fact_check_rounded,
            onTap: () => context.go('/admin/bantuan/daftar'),
          ),

          _buildMenuCard(
            title: 'Monitoring Bantuan',
            description:
                'Pantau perkembangan proses bantuan yang telah diajukan.',
            icon: Icons.analytics_rounded,
            onTap: () => context.go('/admin/bantuan/monitoring'),
          ),

          const SizedBox(height: 18),

          _buildInfoCard(),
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
            Icons.volunteer_activism_rounded,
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
            'Anda masuk sebagai Admin Bantuan. '
            'Kelola pengajuan bantuan masyarakat dan '
            'pantau proses penanganannya melalui dashboard ini.',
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.line),
        ),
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
    );
  }

  Widget _buildInfoCard() {
    return Container(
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
            Icons.info_outline_rounded,
            color: AppColors.copperDark,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Pastikan setiap pengajuan bantuan diperiksa '
              'sesuai persyaratan dan proses administrasi '
              'yang berlaku.',
              style: GoogleFonts.inter(
                fontSize: 12,
                height: 1.6,
                color: AppColors.charcoal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
