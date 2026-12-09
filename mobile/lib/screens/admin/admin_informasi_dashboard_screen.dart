
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../widgets/admin/admin_dashboard_layout.dart';
import '../informasi/admin_informasi_screen.dart';

class AdminInformasiDashboardScreen extends StatefulWidget {
  const AdminInformasiDashboardScreen({super.key});

  @override
  State<AdminInformasiDashboardScreen> createState() =>
      _AdminInformasiDashboardScreenState();
}

class _AdminInformasiDashboardScreenState
    extends State<AdminInformasiDashboardScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  // Pengecekan akses admin tetap dipertahankan.
  Future<void> _checkAccess() async {
    final user = await ApiService.getUser();

    if (!mounted) return;

    if (user == null ||
    !['admin_informasi', 'admin_layanan', 'super_admin']
        .contains(user['role'])) {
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

  // Navigasi menuju halaman pengelolaan informasi.
  void _openKelolaInformasi() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminInformasiScreen(),
      ),
    );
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
      title: 'Dashboard Admin Informasi',
      subtitle: 'Pengelolaan informasi dan data pegawai',
      role: 'Admin Informasi',
      roleIcon: Icons.article_rounded,
      selectedIndex: 0,
      menuItems: [
        const AdminMenuItem(
          label: 'Dashboard',
          icon: Icons.dashboard_rounded,
        ),
        AdminMenuItem(
          label: 'Kelola Informasi',
          icon: Icons.article_rounded,
          onTap: _openKelolaInformasi,
        ),
        const AdminMenuItem(
          label: 'Data Pegawai',
          icon: Icons.people_alt_rounded,
        ),
      ],
      child: _buildDashboardContent(),
    );
  }

  Widget _buildDashboardContent() {
    final name = _user?['name'] ?? 'Admin Informasi';

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard Admin Informasi',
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
            'Menu Pengelolaan',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 14),

          // Kartu Kelola Informasi sekarang dapat diklik.
          _buildMenuCard(
            title: 'Kelola Informasi',
            description:
                'Tambah, ubah, hapus, dan kelola publikasi informasi SICANTIK.',
            icon: Icons.article_rounded,
            onTap: _openKelolaInformasi,
          ),

          // Data Pegawai belum dihubungkan.
          _buildMenuCard(
            title: 'Data Pegawai',
            description:
                'Kelola data pegawai dan informasi kepegawaian.',
            icon: Icons.people_alt_rounded,
          ),

          const SizedBox(height: 20),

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
            Icons.article_rounded,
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
            'Anda masuk sebagai Admin Informasi. '
            'Kelola informasi publik dan data pegawai '
            'melalui dashboard ini.',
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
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
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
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
              'Gunakan dashboard ini untuk memastikan '
              'informasi yang ditampilkan kepada masyarakat '
              'selalu akurat dan terbaru.',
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
