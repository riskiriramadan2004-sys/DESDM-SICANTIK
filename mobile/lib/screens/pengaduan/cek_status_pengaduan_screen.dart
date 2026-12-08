
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/pengaduan/pengaduan_model.dart';
import '../../services/pengaduan/pengaduan_api_service.dart';

class CekStatusPengaduanScreen extends StatefulWidget {
  const CekStatusPengaduanScreen({super.key});

  @override
  State<CekStatusPengaduanScreen> createState() =>
      _CekStatusPengaduanScreenState();
}

class _CekStatusPengaduanScreenState
    extends State<CekStatusPengaduanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomorController = TextEditingController();
  final _hpController = TextEditingController();

  PengaduanModel? _pengaduan;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nomorController.dispose();
    _hpController.dispose();
    super.dispose();
  }

  Future<void> _cekStatus() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _pengaduan = null;
    });

    try {
      final result = await PengaduanApiService.cekStatus(
        nomorPengaduan: _nomorController.text.trim(),
        nomorHp: _hpController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _pengaduan = result;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'baru':
        return AppColors.navy;
      case 'diproses':
        return AppColors.copperDark;
      case 'selesai':
        return AppColors.success;
      case 'ditolak':
        return AppColors.danger;
      default:
        return AppColors.muted;
    }
  }

  Color _statusBackground(String status) {
    switch (status.toLowerCase()) {
      case 'baru':
        return const Color(0xFFEAF0F6);
      case 'diproses':
        return AppColors.softCopper;
      case 'selesai':
        return const Color(0xFFE8F3ED);
      case 'ditolak':
        return const Color(0xFFFCEBE9);
      default:
        return AppColors.soft;
    }
  }

  Widget _buildInput({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.muted),
          filled: true,
          fillColor: AppColors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.copper,
              width: 1.6,
            ),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label wajib diisi';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value.isEmpty ? '-' : value,
            style: const TextStyle(
              color: AppColors.charcoal,
              fontWeight: FontWeight.w600,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHasil() {
    final data = _pengaduan!;
    final color = _statusColor(data.status);
    final background = _statusBackground(data.status);

    return Card(
      elevation: 0,
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Hasil Pengecekan',
                    style: TextStyle(
                      color: AppColors.charcoal,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    data.status,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.softCopper,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'NOMOR PENGADUAN',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    data.nomorPengaduan ?? '-',
                    style: const TextStyle(
                      color: AppColors.copperDark,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 30, color: AppColors.line),
            _buildDetail('Nama Pelapor', data.namaLengkap),
            _buildDetail('Nomor HP', data.nomorHp),
            _buildDetail('Kategori', data.kategori),
            _buildDetail('Judul Pengaduan', data.judul),
            _buildDetail('Isi Pengaduan', data.isiPengaduan),
            _buildDetail(
              'Tanggal Pengaduan',
              data.createdAt != null
                  ? '${data.createdAt!.day.toString().padLeft(2, '0')}-'
                      '${data.createdAt!.month.toString().padLeft(2, '0')}-'
                      '${data.createdAt!.year}'
                  : '-',
            ),
            const Divider(height: 20, color: AppColors.line),
            const Text(
              'Tanggapan Admin',
              style: TextStyle(
                color: AppColors.charcoal,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppColors.warmWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: AppColors.copper,
                    size: 19,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      data.tanggapan?.isNotEmpty == true
                          ? data.tanggapan!
                          : 'Belum ada tanggapan dari admin.',
                      style: const TextStyle(
                        color: AppColors.charcoal,
                        height: 1.5,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFCEBE9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE9B8B3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(
                color: AppColors.danger,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Cek Status Pengaduan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.charcoal,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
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
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.manage_search_rounded,
                          color: AppColors.lightCopper,
                          size: 36,
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Pantau Pengaduan Anda',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Masukkan nomor pengaduan dan nomor HP yang '
                          'digunakan saat mengirim laporan untuk melihat '
                          'perkembangan pengaduan.',
                          style: TextStyle(
                            color: Color(0xFFE6E9ED),
                            height: 1.5,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  const Text(
                    'Informasi Pencarian',
                    style: TextStyle(
                      color: AppColors.charcoal,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Masukkan data sesuai dengan laporan yang telah dikirim.',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 0,
                    color: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: AppColors.line),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _buildInput(
                              label: 'Nomor Pengaduan',
                              hint: 'Contoh: ADU-20261207-N9ZPTL2Z',
                              icon: Icons.confirmation_number_outlined,
                              controller: _nomorController,
                            ),
                            _buildInput(
                              label: 'Nomor HP',
                              hint: 'Masukkan nomor HP pelapor',
                              icon: Icons.phone_outlined,
                              controller: _hpController,
                            ),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed: _isLoading ? null : _cekStatus,
                                icon: _isLoading
                                    ? const SizedBox(
                                        width: 19,
                                        height: 19,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.white,
                                        ),
                                      )
                                    : const Icon(Icons.search_rounded),
                                label: Text(
                                  _isLoading
                                      ? 'Memeriksa...'
                                      : 'Cek Status Pengaduan',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.copper,
                                  foregroundColor: AppColors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 20),
                    _buildErrorMessage(),
                  ],
                  if (_pengaduan != null) ...[
                    const SizedBox(height: 24),
                    _buildHasil(),
                  ],
                  const SizedBox(height: 24),
                  const Center(
                    child: Text(
                      'ESDM JAYA • Layanan Pengaduan Masyarakat',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
