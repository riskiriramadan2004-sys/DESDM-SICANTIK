import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../pengaduan/form_pengaduan_screen.dart';
import '../pengaduan/cek_status_pengaduan_screen.dart';
import '../bantuan/form_pengajuan_bantuan_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.charcoal,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: const Border(
                  bottom: BorderSide(
                    color: AppColors.copper,
                    width: 3,
                  ),
                ),
              ),
              child: const Text(
                'SC',
                style: TextStyle(
                  color: AppColors.charcoal,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SI CANTIK',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Layanan ESDM',
                  style: TextStyle(fontSize: 10),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => context.go('/admin/login'),
            icon: const Icon(
              Icons.admin_panel_settings_outlined,
              color: AppColors.white,
              size: 20,
            ),
            label: const Text(
              'Admin',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner utama
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.charcoal,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SELAMAT DATANG',
                    style: TextStyle(
                      color: AppColors.lightCopper,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Layanan ESDM dalam Satu Genggaman',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(color: AppColors.white),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Akses informasi dan layanan Dinas Energi '
                    'dan Sumber Daya Mineral dengan mudah, '
                    'cepat, dan terpadu.',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            Text(
              'Layanan SICANTIK',
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 8),

            Text(
              'Pilih layanan yang ingin kamu akses.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),

            const SizedBox(height: 18),

            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 0.95,
              children: const [
                _ServiceCard(
                  icon: Icons.article_outlined,
                  title: 'Informasi',
                  description: 'Berita dan informasi ESDM',
                ),
                _ServiceCard(
                  icon: Icons.miscellaneous_services_outlined,
                  title: 'Layanan',
                  description: 'Informasi layanan ESDM',
                ),
                _ServiceCard(
                  icon: Icons.campaign_outlined,
                  title: 'Pengaduan',
                  description: 'Sampaikan pengaduan',
                ),
                _ServiceCard(
                  icon: Icons.manage_search,
                  title: 'Cek Status',
                  description: 'Pantau status pengaduan Anda',
                ),
                _ServiceCard(
                  icon: Icons.electrical_services_outlined,
                  title: 'Bantuan',
                  description: 'Pengajuan bantuan kelistrikan',
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Informasi tambahan
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.line),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pelayanan Terpadu ESDM',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Nikmati kemudahan mendapatkan informasi '
                    'dan mengakses layanan melalui aplikasi '
                    'SI CANTIK.',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),

      // Navigasi bawah
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 0) {
            context.go('/home');
          } else if (index == 1) {
            context.go('/informasi');
          } else if (index == 2) {
            _showComingSoon(context, 'Profil');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            label: 'Informasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  static void _showComingSoon(
    BuildContext context,
    String feature,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Halaman $feature sedang dikembangkan.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _ServiceCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (title == 'Informasi') {
            context.go('/informasi');
          } else if (title == 'Pengaduan') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const FormPengaduanScreen(),
              ),
            );
          } else if (title == 'Cek Status') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const CekStatusPengaduanScreen(),
              ),
            );
          } else if (title == 'Bantuan') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const FormPengajuanBantuanScreen(),
              ),
            );
          } else {
            _showComingSoon(context, title);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                  color: AppColors.copper,
                  size: 24,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _showComingSoon(
    BuildContext context,
    String feature,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Halaman $feature sedang dikembangkan.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
