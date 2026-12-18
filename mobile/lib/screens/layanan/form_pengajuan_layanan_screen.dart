import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';

class FormPengajuanLayananScreen extends StatefulWidget {
  final Map<String, dynamic> layanan;

  const FormPengajuanLayananScreen({
    super.key,
    required this.layanan,
  });

  @override
  State<FormPengajuanLayananScreen> createState() =>
      _FormPengajuanLayananScreenState();
}

class _FormPengajuanLayananScreenState
    extends State<FormPengajuanLayananScreen> {
  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _instansiController = TextEditingController();
  final _hpController = TextEditingController();
  final _alamatController = TextEditingController();
  final _keperluanController = TextEditingController();

  String _jenisPemohon = 'perorangan';
  bool _isLoading = false;

  @override
  void dispose() {
    _namaController.dispose();
    _instansiController.dispose();
    _hpController.dispose();
    _alamatController.dispose();
    _keperluanController.dispose();
    super.dispose();
  }

  Future<void> _submitPengajuan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await ApiService.submitPengajuanLayanan(
        layananId: int.parse(widget.layanan['id'].toString()),
        jenisPemohon: _jenisPemohon,
        namaLengkap: _namaController.text.trim(),
        namaInstansi: _jenisPemohon == 'instansi'
            ? _instansiController.text.trim()
            : null,
        nomorHp: _hpController.text.trim(),
        alamat: _alamatController.text.trim(),
        keperluan: _keperluanController.text.trim(),
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (result['success'] == true) {
        final data = result['data'] ?? {};

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Pengajuan Berhasil'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pengajuan layanan berhasil dikirim.',
                ),
                const SizedBox(height: 12),
                const Text('Nomor Pengajuan:'),
                SelectableText(
                  data['nomor_pengajuan']?.toString() ?? '-',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.copper,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Status: ${data['status'] ?? 'Menunggu Verifikasi'}',
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  Navigator.pop(context);
                },
                child: const Text('Selesai'),
              ),
            ],
          ),
        );
      } else {
        _showMessage(
          result['message'] ?? 'Pengajuan gagal dikirim.',
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      _showMessage('Terjadi kesalahan: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label wajib diisi.';
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.all(14),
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
              borderSide: const BorderSide(color: AppColors.copper),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final namaLayanan =
        widget.layanan['nama']?.toString() ?? 'Layanan ESDM';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.white,
        title: Text(
          'Form Pengajuan Layanan',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Layanan yang Diajukan',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                namaLayanan,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'Jenis Pemohon',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _jenisPemohon,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: AppColors.white,
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'perorangan',
                    child: Text('Perorangan'),
                  ),
                  DropdownMenuItem(
                    value: 'instansi',
                    child: Text('Instansi'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _jenisPemohon = value);
                  }
                },
              ),
              const SizedBox(height: 18),

              _buildField(
                label: 'Nama Lengkap',
                controller: _namaController,
                hint: 'Masukkan nama lengkap',
              ),
              const SizedBox(height: 18),

              if (_jenisPemohon == 'instansi') ...[
                _buildField(
                  label: 'Nama Instansi',
                  controller: _instansiController,
                  hint: 'Masukkan nama instansi',
                ),
                const SizedBox(height: 18),
              ],

              _buildField(
                label: 'Nomor HP',
                controller: _hpController,
                hint: 'Masukkan nomor HP aktif',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 18),

              _buildField(
                label: 'Alamat',
                controller: _alamatController,
                hint: 'Masukkan alamat lengkap',
                maxLines: 3,
              ),
              const SizedBox(height: 18),

              _buildField(
                label: 'Keperluan Pengajuan',
                controller: _keperluanController,
                hint: 'Jelaskan keperluan pengajuan layanan',
                maxLines: 4,
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      _isLoading ? null : _submitPengajuan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.copper,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          color: AppColors.white,
                        )
                      : Text(
                          'Kirim Pengajuan',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}