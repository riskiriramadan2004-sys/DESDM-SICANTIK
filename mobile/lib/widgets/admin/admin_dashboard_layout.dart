
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';

class AdminDashboardLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final String role;
  final IconData roleIcon;
  final List<AdminMenuItem> menuItems;
  final int selectedIndex;
  final Widget child;
  final bool showBackButton;

  const AdminDashboardLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.role,
    required this.roleIcon,
    required this.menuItems,
    required this.selectedIndex,
    required this.child,
    this.showBackButton = false,
  });

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun admin?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    final success = await ApiService.logout();

    if (!context.mounted) return;

    if (success) {
      context.go('/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Logout gagal. Periksa koneksi server dan coba lagi.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 800;

                  if (isWide) {
                    return Row(
                      children: [
                        _buildSidebar(context),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: child,
                          ),
                        ),
                      ],
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.all(18),
                    child: child,
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar:
          MediaQuery.of(context).size.width < 800
              ? _buildBottomNavigation(context)
              : null,
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 16,
      ),
      decoration: const BoxDecoration(
        color: AppColors.charcoal,
      ),
      child: Row(
        children: [
          if (showBackButton) ...[
            IconButton(
              tooltip: 'Kembali',
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/admin/pengaduan');
                }
              },
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.white,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.copper,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.account_balance_rounded,
              color: AppColors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SICANTIK',
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  'ESDM JAYA',
                  style: GoogleFonts.inter(
                    color: AppColors.lightCopper,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            roleIcon,
            color: AppColors.lightCopper,
            size: 21,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              role,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                color: AppColors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: 240,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'MENU UTAMA',
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppColors.muted,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView.builder(
              itemCount: menuItems.length,
              itemBuilder: (context, index) {
                final item = menuItems[index];
                final selected = selectedIndex == index;

                return _buildMenuTile(
                  context,
                  item,
                  selected,
                );
              },
            ),
          ),
          const Divider(color: AppColors.line),
          ListTile(
            leading: const Icon(
              Icons.logout_rounded,
              color: AppColors.danger,
            ),
            title: Text(
              'Keluar',
              style: GoogleFonts.inter(
                color: AppColors.danger,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile(
    BuildContext context,
    AdminMenuItem item,
    bool selected,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      decoration: BoxDecoration(
        color: selected
            ? AppColors.softCopper
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          item.icon,
          size: 20,
          color: selected
              ? AppColors.copper
              : AppColors.muted,
        ),
        title: Text(
          item.label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: selected
                ? FontWeight.w700
                : FontWeight.w500,
            color: selected
                ? AppColors.copperDark
                : AppColors.charcoal,
          ),
        ),
        onTap: item.onTap,
      ),
    );
  }

  Widget _buildBottomNavigation(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(color: AppColors.line),
        ),
      ),
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          menuItems[index].onTap?.call();
        },
        destinations: menuItems.map((item) {
          return NavigationDestination(
            icon: Icon(item.icon),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }
}

class AdminMenuItem {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  const AdminMenuItem({
    required this.label,
    required this.icon,
    this.onTap,
  });
}
