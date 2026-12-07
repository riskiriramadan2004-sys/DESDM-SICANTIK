import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../widgets/admin/admin_dashboard_layout.dart';

class SuperAdminDashboardScreen extends StatefulWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  State<SuperAdminDashboardScreen> createState() =>
      _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState
    extends State<SuperAdminDashboardScreen> {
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

    if (user == null || user['role'] != 'super_admin') {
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
      title: 'Dashboard Super Admin',
      subtitle: 'Ringkasan dan pengelolaan seluruh sistem SICANTIK',
      role: 'Super Admin',
      roleIcon: Icons.admin_panel_settings_rounded,
      selectedIndex: 0,
      menuItems: [
        const AdminMenuItem(
          label: 'Dashboard',
          icon: Icons.dashboard_rounded,
        ),
        const AdminMenuItem(
          label: 'Informasi',
          icon: Icons.article_rounded,
        ),
        const AdminMenuItem(
          label: 'Pengaduan',
          icon: Icons.report_problem_rounded,
        ),
        const AdminMenuItem(
          label: 'Bantuan',
          icon: Icons.volunteer_activism_rounded,
        ),
        const AdminMenuItem(
          label: 'Layanan',
          icon: Icons.miscellaneous_services_rounded,
        ),
      ],
      child: _buildDashboardContent(),
    );
  }

  Widget _buildDashboardContent() {
    final name = _user?['name'] ?? 'Super Admin';

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard Super Admin',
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

          const SizedBox(height: 24),

          Text(
            'Ringkasan Sistem',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 14),

          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900
                  ? 4
                  : constraints.maxWidth >= 550
                      ? 2
                      : 1;

              return GridView.count(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: columns == 1 ? 3.2 : 1.45,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  _StatCard(
                    title: 'Informasi',
                    value: 'Kelola',
                    icon: Icons.article_rounded,
                    color: AppColors.navy,
                  ),
                  _StatCard(
                    title: 'Pengaduan',
                    value: 'Kelola',
                    icon: Icons.report_problem_rounded,
                    color: AppColors.copper,
                  ),
                  _StatCard(
                    title: 'Bantuan',
                    value: 'Kelola',
                    icon: Icons.volunteer_activism_rounded,
                    color: AppColors.success,
                  ),
                  _StatCard(
                    title: 'Layanan',
                    value: 'Kelola',
                    icon: Icons.miscellaneous_services_rounded,
                    color: AppColors.copperDark,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 26),

          Text(
            'Akses Administrasi',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 14),

          _buildAccessCard(
            'Manajemen Informasi',
            'Pengelolaan berita, publikasi, dan data pegawai.',
            Icons.article_outlined,
          ),
          _buildAccessCard(
            'Manajemen Pengaduan',
            'Pemantauan dan pengelolaan laporan masyarakat.',
            Icons.report_gmailerrorred_rounded,
          ),
          _buildAccessCard(
            'Manajemen Bantuan',
            'Pemantauan pengajuan dan proses bantuan.',
            Icons.volunteer_activism_outlined,
          ),
          _buildAccessCard(
            'Manajemen Layanan',
            'Pemantauan pengajuan dan proses layanan.',
            Icons.miscellaneous_services_outlined,
          ),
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
            Icons.verified_user_rounded,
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
            'Anda masuk sebagai Super Admin SICANTIK. '
            'Anda memiliki akses administrasi untuk seluruh modul sistem.',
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

  Widget _buildAccessCard(
    String title,
    String description,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.softCopper,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: AppColors.copperDark,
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
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: AppColors.muted,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.charcoal,
                  ),
                ),
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
