
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import 'form_pengajuan_layanan_screen.dart';

class DetailLayananScreen extends StatefulWidget {
  final Map<String, dynamic> layanan;

  const DetailLayananScreen({
    super.key,
    required this.layanan,
  });

  @override
  State<DetailLayananScreen> createState() =>
      _DetailLayananScreenState();
}

class _DetailLayananScreenState
    extends State<DetailLayananScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _detail;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final id = widget.layanan['id'];

    if (id == null) {
      setState(() {
        _detail = widget.layanan;
        _isLoading = false;
      });
      return;
    }

    try {
      final result = await ApiService.getDetailLayanan(
        int.parse(id.toString()),
      );

      if (!mounted) return;

      setState(() {
        _detail = result['success'] == true
            ? Map<String, dynamic>.from(result['data'])
            : widget.layanan;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _detail = widget.layanan;
        _isLoading = false;
      });
    }
  }

  Widget _buildSection({
    required String title,
    required String content,
    IconData? icon,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: AppColors.copper, size: 19),
                const SizedBox(width: 9),
              ],
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content.isEmpty ? 'Informasi belum tersedia.' : content,
            style: GoogleFonts.poppins(
              fontSize: 12,
              height: 1.8,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _detail ?? widget.layanan;

    final bidangData = data['bidang_layanan'] is Map
        ? Map<String, dynamic>.from(data['bidang_layanan'])
        : <String, dynamic>{};

    final nama = data['nama']?.toString() ?? 'Layanan ESDM';
    final nomor = data['nomor_layanan']?.toString() ?? '-';
    final deskripsi = data['deskripsi']?.toString() ?? '';
    final bidang = bidangData['nama']?.toString() ?? 'Umum';
    final deskripsiBidang =
        bidangData['deskripsi']?.toString() ?? '';

    final status = data['status'] == true ||
        data['status'] == 1 ||
        data['status'] == '1';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.white,
        title: Text(
          'Detail Layanan',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.copper,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.navy,
                          AppColors.charcoal,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.account_balance_outlined,
                          color: AppColors.lightCopper,
                          size: 30,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'INFORMASI LAYANAN',
                          style: GoogleFonts.poppins(
                            color: AppColors.lightCopper,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          nama,
                          style: GoogleFonts.poppins(
                            color: AppColors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          nomor,
                          style: GoogleFonts.poppins(
                            color: AppColors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildSection(
                    title: 'Bidang Layanan',
                    content: bidang,
                    icon: Icons.domain_outlined,
                  ),

                  if (deskripsiBidang.isNotEmpty)
                    _buildSection(
                      title: 'Deskripsi Bidang',
                      content: deskripsiBidang,
                      icon: Icons.info_outline,
                    ),

                  _buildSection(
                    title: 'Deskripsi Layanan',
                    content: deskripsi,
                    icon: Icons.description_outlined,
                  ),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          status
                              ? Icons.check_circle
                              : Icons.cancel,
                          color: status
                              ? AppColors.success
                              : AppColors.danger,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          status ? 'Layanan Aktif' : 'Layanan Tidak Aktif',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: status
                                ? AppColors.success
                                : AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                    onPressed: status
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FormPengajuanLayananScreen(
                              layanan: data,
                            ),
                          ),
                        );
                      }
                    : null,
                      icon: const Icon(Icons.assignment_outlined),
                      label: Text(
                        'Ajukan Layanan',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.copper,
                        foregroundColor: AppColors.white,
                        disabledBackgroundColor: AppColors.line,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}
