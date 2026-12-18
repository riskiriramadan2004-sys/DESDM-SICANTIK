import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../widgets/admin/admin_dashboard_layout.dart';

class AdminLayananDashboardScreen extends StatefulWidget {
  const AdminLayananDashboardScreen({super.key});

  @override
  State<AdminLayananDashboardScreen> createState() =>
      _AdminLayananDashboardScreenState();
}

class _AdminLayananDashboardScreenState
    extends State<AdminLayananDashboardScreen> {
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

    if (user == null || user['role'] != 'admin_layanan') {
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
      title: 'Dashboard Admin Layanan',
      subtitle: 'Pengelolaan layanan masyarakat',
      role: 'Admin Layanan',
      roleIcon: Icons.support_agent_rounded,
      selectedIndex: 0,
      menuItems: [
        AdminMenuItem(
          label: 'Dashboard',
          icon: Icons.dashboard_rounded,
          onTap: () {
                context.go('/admin/layanan');
           },
        ),
        AdminMenuItem(
          label: 'Data Layanan',
          icon: Icons.miscellaneous_services_rounded,
          onTap: () {
            context.go('/admin/layanan/daftar');
          },
        ),
        AdminMenuItem(
          label: 'Monitoring Layanan',
          icon: Icons.analytics_rounded,
          onTap: () {
            context.go('/admin/layanan/monitoring');
          },
        ),
      ],
      child: _buildDashboardContent(),
    );
  }

  Widget _buildDashboardContent() {
    final name = _user?['name'] ?? 'Admin Layanan';

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard Admin Layanan',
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
            'Pengelolaan Layanan',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 14),

          _buildMenuCard(
            title: 'Data Layanan',
            description:
                'Lihat dan kelola informasi layanan yang tersedia bagi masyarakat.',
            icon: Icons.miscellaneous_services_rounded,
            onTap: () {
              context.push('/admin/layanan/daftar');
            },  
          ),

          _buildMenuCard(
            title: 'Tambah Layanan',
            description:
                'Siapkan penambahan informasi layanan baru pada sistem.',
            icon: Icons.add_business_rounded,
            onTap: () {
              context.push('/admin/layanan/tambah');
            },
          ),

          _buildMenuCard(
            title: 'Pengelolaan Informasi',
            description:
                'Periksa informasi, persyaratan, dan detail layanan.',
            icon: Icons.edit_document,
              onTap: () {
                context.go('/admin/informasi');
              },
          ),

          _buildMenuCard(
            title: 'Monitoring Layanan',
            description:
                'Pantau aktivitas dan perkembangan layanan masyarakat.',
            icon: Icons.analytics_rounded,
              onTap: () {
                context.go('/admin/layanan/monitoring');
              },  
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
            Icons.support_agent_rounded,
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
            'Anda masuk sebagai Admin Layanan. '
            'Kelola informasi layanan dan pantau aktivitas '
            'pelayanan masyarakat melalui dashboard ini.',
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
  VoidCallback? onTap,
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
              'Pastikan informasi layanan yang ditampilkan '
              'selalu akurat, jelas, dan sesuai dengan '
              'ketentuan yang berlaku.',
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
