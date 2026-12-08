
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../services/pengaduan/pengaduan_api_service.dart';

class FormPengaduanScreen extends StatefulWidget {
  const FormPengaduanScreen({super.key});

  @override
  State<FormPengaduanScreen> createState() => _FormPengaduanScreenState();
}

class _FormPengaduanScreenState extends State<FormPengaduanScreen> {
  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _nomorHpController = TextEditingController();
  final _kategoriController = TextEditingController();
  final _judulController = TextEditingController();
  final _isiController = TextEditingController();

  PlatformFile? _foto;
  PlatformFile? _dokumen;
  bool _isLoading = false;

  @override
  void dispose() {
    _namaController.dispose();
    _nomorHpController.dispose();
    _kategoriController.dispose();
    _judulController.dispose();
    _isiController.dispose();
    super.dispose();
  }

  Future<void> _pilihFoto() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png'],
      );

      if (files.isEmpty) return;

      final file = files.first;
      final fileSize = file.lengthSync() ?? await file.length() ?? 0;

      if (fileSize > 2 * 1024 * 1024) {
        _showMessage('Ukuran foto maksimal 2 MB.', isError: true);
        return;
      }

      if (!mounted) return;
      setState(() => _foto = file);
    } catch (e) {
      _showMessage('Gagal memilih foto: $e', isError: true);
    }
  }

  Future<void> _pilihDokumen() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (files.isEmpty) return;

      final file = files.first;
      final fileSize = file.lengthSync() ?? await file.length() ?? 0;

      if (fileSize > 5 * 1024 * 1024) {
        _showMessage('Ukuran dokumen maksimal 5 MB.', isError: true);
        return;
      }

      if (!mounted) return;
      setState(() => _dokumen = file);
    } catch (e) {
      _showMessage('Gagal memilih dokumen: $e', isError: true);
    }
  }

  void _hapusFoto() {
    setState(() => _foto = null);
  }

  void _hapusDokumen() {
    setState(() => _dokumen = null);
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.danger : AppColors.charcoal,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _kirimPengaduan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final result = await PengaduanApiService.kirimPengaduan(
        namaLengkap: _namaController.text.trim(),
        nomorHp: _nomorHpController.text.trim(),
        kategori: _kategoriController.text.trim(),
        judul: _judulController.text.trim(),
        isiPengaduan: _isiController.text.trim(),
        foto: _foto,
        dokumen: _dokumen,
      );

      if (!mounted) return;

      final data = result['data'];
      final nomorPengaduan =
          data is Map ? data['nomor_pengaduan']?.toString() : null;

      _formKey.currentState!.reset();
      _namaController.clear();
      _nomorHpController.clear();
      _kategoriController.clear();
      _judulController.clear();
      _isiController.clear();

      setState(() {
        _foto = null;
        _dokumen = null;
      });

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            icon: const Icon(
              Icons.check_circle_outline_rounded,
              color: AppColors.success,
              size: 58,
            ),
            title: const Text(
              'Pengaduan Berhasil Dikirim',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.charcoal,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Terima kasih. Pengaduan Anda telah berhasil dikirim '
                  'dan akan segera diproses.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.muted,
                    height: 1.5,
                  ),
                ),
                if (nomorPengaduan != null) ...[
                  const SizedBox(height: 18),
                  const Text(
                    'Nomor Pengaduan Anda:',
                    style: TextStyle(
                      color: AppColors.charcoal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.softCopper,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SelectableText(
                      nomorPengaduan,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.copperDark,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Simpan nomor ini untuk mengecek status pengaduan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.copper,
                  foregroundColor: AppColors.white,
                ),
                child: const Text('Selesai'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.muted),
          alignLabelWithHint: maxLines > 1,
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

  Widget _buildAttachment({
    required String title,
    required String description,
    required PlatformFile? file,
    required VoidCallback onPick,
    required VoidCallback onRemove,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColors.softCopper,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.copperDark, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.charcoal,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          if (file != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.insert_drive_file_outlined,
                    color: AppColors.copper,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      file.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.charcoal,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _isLoading ? null : onRemove,
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.danger,
                    ),
                    tooltip: 'Hapus file',
                  ),
                ],
              ),
            )
          else
            OutlinedButton.icon(
              onPressed: _isLoading ? null : onPick,
              icon: const Icon(Icons.upload_file_rounded),
              label: const Text('Pilih File'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.copperDark,
                side: const BorderSide(color: AppColors.copper),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.charcoal,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Form Pengaduan',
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
                          Icons.campaign_outlined,
                          color: AppColors.lightCopper,
                          size: 36,
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Sampaikan Pengaduan Anda',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Silakan isi formulir berikut dengan informasi '
                          'yang benar dan lengkap agar pengaduan dapat '
                          'ditindaklanjuti.',
                          style: TextStyle(
                            color: Color(0xFFE6E9ED),
                            height: 1.5,
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(height: 14),
                        Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              color: AppColors.lightCopper,
                              size: 16,
                            ),
                            SizedBox(width: 7),
                            Text(
                              'Layanan Pengaduan Masyarakat',
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  _buildSectionHeading(
                    'Data Pengaduan',
                    'Lengkapi seluruh informasi di bawah ini.',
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTextField(
                              label: 'Nama Lengkap',
                              hint: 'Masukkan nama lengkap Anda',
                              controller: _namaController,
                              icon: Icons.person_outline,
                            ),
                            _buildTextField(
                              label: 'Nomor HP',
                              hint: 'Contoh: 081234567890',
                              controller: _nomorHpController,
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                            ),
                            _buildTextField(
                              label: 'Kategori Pengaduan',
                              hint: 'Contoh: Pertambangan, Energi, dll.',
                              controller: _kategoriController,
                              icon: Icons.category_outlined,
                            ),
                            _buildTextField(
                              label: 'Judul Pengaduan',
                              hint: 'Tuliskan judul pengaduan',
                              controller: _judulController,
                              icon: Icons.title,
                            ),
                            _buildTextField(
                              label: 'Isi Pengaduan',
                              hint: 'Jelaskan pengaduan Anda secara lengkap...',
                              controller: _isiController,
                              icon: Icons.description_outlined,
                              maxLines: 5,
                            ),
                            const Divider(
                              height: 30,
                              color: AppColors.line,
                            ),
                            const Text(
                              'Lampiran Pendukung',
                              style: TextStyle(
                                color: AppColors.charcoal,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Lampiran bersifat opsional. Tambahkan bukti '
                              'jika tersedia.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildAttachment(
                              title: 'Foto Pengaduan',
                              description:
                                  'Format JPG, JPEG, PNG • Maksimal 2 MB',
                              file: _foto,
                              onPick: _pilihFoto,
                              onRemove: _hapusFoto,
                              icon: Icons.image_outlined,
                            ),
                            _buildAttachment(
                              title: 'Dokumen Pendukung',
                              description:
                                  'Format PDF, JPG, JPEG, PNG • Maksimal 5 MB',
                              file: _dokumen,
                              onPick: _pilihDokumen,
                              onRemove: _hapusDokumen,
                              icon: Icons.attach_file_rounded,
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed:
                                    _isLoading ? null : _kirimPengaduan,
                                icon: _isLoading
                                    ? const SizedBox(
                                        width: 19,
                                        height: 19,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.white,
                                        ),
                                      )
                                    : const Icon(Icons.send_rounded),
                                label: Text(
                                  _isLoading
                                      ? 'Mengirim Pengaduan...'
                                      : 'Kirim Pengaduan',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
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
                  const SizedBox(height: 22),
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
