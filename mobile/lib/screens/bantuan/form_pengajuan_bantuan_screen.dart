
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../services/bantuan/bantuan_api_service.dart';

class FormPengajuanBantuanScreen extends StatefulWidget {
  const FormPengajuanBantuanScreen({super.key});

  @override
  State<FormPengajuanBantuanScreen> createState() =>
      _FormPengajuanBantuanScreenState();
}

class _FormPengajuanBantuanScreenState
    extends State<FormPengajuanBantuanScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nikController = TextEditingController();
  final _namaController = TextEditingController();
  final _kkController = TextEditingController();
  final _hpController = TextEditingController();
  final _alamatController = TextEditingController();
  final _desaController = TextEditingController();
  final _kecamatanController = TextEditingController();
  final _kabupatenController = TextEditingController();
  final _provinsiController = TextEditingController();
  final _dayaController = TextEditingController();
  final _alasanController = TextEditingController();

  String? _statusKepemilikan;
  String? _kondisiRumah;
  String? _sumberListrik;

  PlatformFile? _dokumenKtp;
  PlatformFile? _dokumenKk;
  PlatformFile? _dokumenPendukung;

  bool _isLoading = false;

  final List<String> _statusKepemilikanOptions = [
    'Milik Sendiri',
    'Sewa/Kontrak',
    'Menumpang',
    'Lainnya',
  ];

  final List<String> _kondisiRumahOptions = [
    'Permanen',
    'Semi Permanen',
    'Tidak Permanen',
    'Tidak Layak Huni',
  ];

  final List<String> _sumberListrikOptions = [
    'PLN',
    'Non-PLN',
    'Belum Memiliki Listrik',
    'Berbagi Sambungan',
  ];

  @override
  void dispose() {
    _nikController.dispose();
    _namaController.dispose();
    _kkController.dispose();
    _hpController.dispose();
    _alamatController.dispose();
    _desaController.dispose();
    _kecamatanController.dispose();
    _kabupatenController.dispose();
    _provinsiController.dispose();
    _dayaController.dispose();
    _alasanController.dispose();
    super.dispose();
  }

  Future<void> _pilihDokumen(String jenis) async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (file == null) return;

      final ukuranFile = await file.length();

      if (ukuranFile == null) {
        _showMessage('Ukuran dokumen tidak dapat dibaca.');
        return;
      }

      if (ukuranFile > 2 * 1024 * 1024) {
        _showMessage('Ukuran dokumen maksimal 2 MB.');
        return;
      }

      if (!mounted) return;

      setState(() {
        switch (jenis) {
          case 'ktp':
            _dokumenKtp = file;
            break;
          case 'kk':
            _dokumenKk = file;
            break;
          case 'pendukung':
            _dokumenPendukung = file;
            break;
        }
      });
    } catch (e) {
      if (!mounted) return;
      _showMessage('Gagal memilih dokumen: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _kirimPengajuan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_dokumenKtp == null || _dokumenKk == null) {
      _showMessage('Dokumen KTP dan KK wajib diunggah.');
      return;
    }

    if (_statusKepemilikan == null ||
        _kondisiRumah == null ||
        _sumberListrik == null) {
      _showMessage('Lengkapi pilihan kondisi rumah dan sumber listrik.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await BantuanApiService.kirimPengajuan(
        data: {
          'nik': _nikController.text.trim(),
          'nama_lengkap': _namaController.text.trim(),
          'nomor_kk': _kkController.text.trim(),
          'nomor_hp': _hpController.text.trim(),
          'alamat': _alamatController.text.trim(),
          'desa_kelurahan': _desaController.text.trim(),
          'kecamatan': _kecamatanController.text.trim(),
          'kabupaten_kota': _kabupatenController.text.trim(),
          'provinsi': _provinsiController.text.trim(),
          'status_kepemilikan_rumah': _statusKepemilikan!,
          'kondisi_rumah': _kondisiRumah!,
          'sumber_listrik': _sumberListrik!,
          'daya_listrik': _dayaController.text.trim(),
          'alasan_pengajuan': _alasanController.text.trim(),
        },
        dokumenKtp: _dokumenKtp!,
        dokumenKk: _dokumenKk!,
        dokumenPendukung: _dokumenPendukung,
      );

      if (!mounted) return;

      final dataResponse = response['data'];

      final nomorPengajuan = dataResponse is Map
          ? dataResponse['nomor_pengajuan']?.toString() ?? '-'
          : response['nomor_pengajuan']?.toString() ?? '-';

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            icon: const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 55,
            ),
            title: const Text(
              'Pengajuan Berhasil',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Text(
              'Pengajuan Bantuan Listrik berhasil dikirim.\n\n'
              'Nomor Pengajuan:\n$nomorPengajuan\n\n'
              'Simpan nomor tersebut untuk mengecek status pengajuan.',
              textAlign: TextAlign.center,
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Selesai'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _showMessage('Gagal mengirim pengajuan: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        title: const Text(
          'Pengajuan Bantuan Listrik',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        backgroundColor: AppColors.charcoal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildHeader(),
            const SizedBox(height: 20),

            _buildSection(
              title: 'Data Pemohon',
              subtitle: 'Lengkapi identitas sesuai dokumen resmi.',
              icon: Icons.person_outline,
              children: [
                _buildTextField(
                  'NIK',
                  _nikController,
                  icon: Icons.badge_outlined,
                  keyboardType: TextInputType.number,
                  maxLength: 16,
                ),
                _buildTextField(
                  'Nama Lengkap',
                  _namaController,
                  icon: Icons.person_outline,
                ),
                _buildTextField(
                  'Nomor Kartu Keluarga',
                  _kkController,
                  icon: Icons.credit_card_outlined,
                  keyboardType: TextInputType.number,
                  maxLength: 16,
                ),
                _buildTextField(
                  'Nomor HP',
                  _hpController,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),

            _buildSection(
              title: 'Alamat Pemohon',
              subtitle: 'Masukkan alamat tempat tinggal saat ini.',
              icon: Icons.location_on_outlined,
              children: [
                _buildTextField(
                  'Alamat Lengkap',
                  _alamatController,
                  icon: Icons.home_outlined,
                  maxLines: 2,
                ),
                _buildTextField(
                  'Desa / Kelurahan',
                  _desaController,
                  icon: Icons.location_city_outlined,
                ),
                _buildTextField(
                  'Kecamatan',
                  _kecamatanController,
                  icon: Icons.map_outlined,
                ),
                _buildTextField(
                  'Kabupaten / Kota',
                  _kabupatenController,
                  icon: Icons.location_city,
                ),
                _buildTextField(
                  'Provinsi',
                  _provinsiController,
                  icon: Icons.public,
                ),
              ],
            ),

            _buildSection(
              title: 'Kondisi Tempat Tinggal',
              subtitle: 'Informasi kepemilikan dan kondisi rumah.',
              icon: Icons.house_outlined,
              children: [
                _buildDropdown(
                  label: 'Status Kepemilikan Rumah',
                  value: _statusKepemilikan,
                  items: _statusKepemilikanOptions,
                  onChanged: (value) {
                    setState(() => _statusKepemilikan = value);
                  },
                ),
                _buildDropdown(
                  label: 'Kondisi Rumah',
                  value: _kondisiRumah,
                  items: _kondisiRumahOptions,
                  onChanged: (value) {
                    setState(() => _kondisiRumah = value);
                  },
                ),
              ],
            ),

            _buildSection(
              title: 'Informasi Kelistrikan',
              subtitle: 'Isi informasi sumber dan daya listrik rumah.',
              icon: Icons.electrical_services_outlined,
              children: [
                _buildDropdown(
                  label: 'Sumber Listrik',
                  value: _sumberListrik,
                  items: _sumberListrikOptions,
                  onChanged: (value) {
                    setState(() => _sumberListrik = value);
                  },
                ),
                _buildTextField(
                  'Daya Listrik',
                  _dayaController,
                  icon: Icons.bolt_outlined,
                  hint: 'Contoh: 450 VA atau 900 VA',
                ),
                _buildTextField(
                  'Alasan Pengajuan Bantuan',
                  _alasanController,
                  icon: Icons.edit_note,
                  maxLines: 4,
                  hint: 'Jelaskan alasan mengajukan bantuan listrik...',
                ),
              ],
            ),

            _buildSection(
              title: 'Dokumen Persyaratan',
              subtitle: 'Format PDF, JPG, JPEG, PNG. Maksimal 2 MB.',
              icon: Icons.attach_file,
              children: [
                _buildFilePicker(
                  title: 'Dokumen KTP',
                  subtitle: 'Wajib diunggah',
                  file: _dokumenKtp,
                  onTap: () => _pilihDokumen('ktp'),
                  required: true,
                ),
                _buildFilePicker(
                  title: 'Dokumen Kartu Keluarga',
                  subtitle: 'Wajib diunggah',
                  file: _dokumenKk,
                  onTap: () => _pilihDokumen('kk'),
                  required: true,
                ),
                _buildFilePicker(
                  title: 'Dokumen Pendukung',
                  subtitle: 'Opsional',
                  file: _dokumenPendukung,
                  onTap: () => _pilihDokumen('pendukung'),
                ),
              ],
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _kirimPengajuan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.charcoal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.send_rounded, size: 19),
                          SizedBox(width: 10),
                          Text(
                            'Kirim Pengajuan',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF263746),
            Color(0xFF40576B),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.electric_bolt_rounded,
            color: Color(0xFFE7AD68),
            size: 35,
          ),
          SizedBox(height: 15),
          Text(
            'Form Pengajuan Bantuan Listrik',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Silakan lengkapi data dan dokumen persyaratan '
            'untuk mengajukan bantuan listrik.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F2F4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: AppColors.charcoal,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF263238),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        maxLength: maxLength,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label wajib diisi';
          }

          if ((label == 'NIK' ||
                  label == 'Nomor Kartu Keluarga') &&
              value.trim().length != 16) {
            return '$label harus terdiri dari 16 digit';
          }

          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, size: 20),
          filled: true,
          fillColor: const Color(0xFFF8F9FA),
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE5E7EB),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE5E7EB),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.charcoal,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(
            Icons.arrow_drop_down_circle_outlined,
          ),
          filled: true,
          fillColor: const Color(0xFFF8F9FA),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE5E7EB),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE5E7EB),
            ),
          ),
        ),
        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        validator: (value) {
          return value == null ? '$label wajib dipilih' : null;
        },
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildFilePicker({
    required String title,
    required String subtitle,
    required PlatformFile? file,
    required VoidCallback onTap,
    bool required = false,
  }) {
    final selected = file != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFF0F8F2)
              : const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? Colors.green.shade300
                : const Color(0xFFE5E7EB),
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.check_circle_outline
                  : Icons.upload_file_outlined,
              color: selected ? Colors.green : AppColors.charcoal,
              size: 27,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    selected ? file.name : subtitle,
                    style: TextStyle(
                      color: selected
                          ? Colors.green.shade700
                          : Colors.grey,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (required && !selected)
              const Text(
                'Wajib',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              )
            else
              Icon(
                selected ? Icons.check : Icons.add,
                color: selected ? Colors.green : Colors.grey,
              ),
          ],
        ),
      ),
    );
  }
}
