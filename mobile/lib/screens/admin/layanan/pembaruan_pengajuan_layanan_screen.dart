
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../models/layanan/pengajuan_layanan_model.dart';
import '../../../services/layanan/layanan_api_service.dart';

class PembaruanPengajuanLayananScreen extends StatefulWidget {
  final int pengajuanId;

  const PembaruanPengajuanLayananScreen({
    super.key,
    required this.pengajuanId,
  });

  @override
  State<PembaruanPengajuanLayananScreen> createState() =>
      _PembaruanPengajuanLayananScreenState();
}

class _PembaruanPengajuanLayananScreenState
    extends State<PembaruanPengajuanLayananScreen> {
  final _formKey = GlobalKey<FormState>();
  final _catatanController = TextEditingController();

  PengajuanLayananModel? _pengajuan;
  String? _selectedStatus;

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  static const List<String> _statusOptions = [
    'Menunggu Verifikasi',
    'Diverifikasi',
    'Disetujui',
    'Ditolak',
  ];

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final result = await LayananApiService.getDetailPengajuan(
        widget.pengajuanId,
      );

      if (!mounted) return;

      final statusSaatIni = result.status?.trim();

      setState(() {
        _pengajuan = result;
        _selectedStatus = _statusOptions.contains(statusSaatIni)
            ? statusSaatIni
            : null;
        _catatanController.text = result.catatanPetugas ?? '';
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'disetujui':
        return Colors.green;
      case 'ditolak':
        return AppColors.danger;
      case 'diverifikasi':
        return Colors.blue;
      case 'menunggu verifikasi':
      case 'menunggu_verifikasi':
        return Colors.orange;
      default:
        return AppColors.muted;
    }
  }

  void _kembali() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/admin/layanan/daftar');
    }
  }

  Future<void> _simpanPembaruan() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    final status = _selectedStatus;

    if (status == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Pembaruan'),
        content: Text(
          'Apakah Anda yakin ingin mengubah status '
          'pengajuan menjadi "$status"?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Ya, Simpan'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final result = await LayananApiService.updatePengajuan(
        id: widget.pengajuanId,
        status: status,
        keterangan: _catatanController.text.trim().isEmpty
            ? null
            : _catatanController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _pengajuan = result;
        _selectedStatus = _statusOptions.contains(result.status)
            ? result.status
            : status;
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Status pengajuan berhasil diperbarui.'),
          backgroundColor: Colors.green,
        ),
      );

      final kembaliKeDaftar = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Pembaruan Berhasil'),
          content: const Text(
            'Status pengajuan layanan telah berhasil diperbarui. '
            'Apakah Anda ingin kembali ke daftar pengajuan?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Tetap di Halaman Ini'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Kembali ke Daftar'),
            ),
          ],
        ),
      );

      if (!mounted) return;

      if (kembaliKeDaftar == true) {
        context.go('/admin/layanan/daftar');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui pengajuan: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.charcoal,
        foregroundColor: AppColors.white,
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: _isSaving ? null : _kembali,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          'Pembaruan Pengajuan Layanan',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Dashboard Admin Layanan',
            onPressed: _isSaving
                ? null
                : () => context.go('/admin/layanan'),
            icon: const Icon(Icons.dashboard_rounded),
          ),
          IconButton(
            onPressed: _isSaving ? null : _loadDetail,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.copper,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 55,
                color: AppColors.danger,
              ),
              const SizedBox(height: 14),
              Text(
                'Gagal Memuat Pengajuan',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadDetail,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _kembali,
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Kembali'),
              ),
            ],
          ),
        ),
      );
    }

    if (_pengajuan == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.folder_off_outlined,
              size: 55,
              color: AppColors.muted,
            ),
            const SizedBox(height: 12),
            const Text('Data pengajuan tidak ditemukan.'),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _kembali,
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Kembali'),
            ),
          ],
        ),
      );
    }

    final data = _pengajuan!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildApplicantCard(data),
            const SizedBox(height: 20),

            _buildSectionTitle(
              'Pembaruan Status',
              Icons.fact_check_outlined,
            ),
            const SizedBox(height: 12),

            _buildStatusDropdown(),
            const SizedBox(height: 20),

            _buildSectionTitle(
              'Catatan Petugas',
              Icons.edit_note_rounded,
            ),
            const SizedBox(height: 12),

            _buildCatatanField(),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _simpanPembaruan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.copper,
                  foregroundColor: AppColors.white,
                  disabledBackgroundColor: AppColors.muted,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: _isSaving
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(
                  _isSaving ? 'Menyimpan...' : 'SIMPAN PEMBARUAN',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _isSaving
                    ? null
                    : () => context.go('/admin/layanan'),
                icon: const Icon(Icons.dashboard_rounded),
                label: const Text('KEMBALI KE DASHBOARD'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.navy,
                  side: const BorderSide(
                    color: AppColors.navy,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicantCard(PengajuanLayananModel data) {
    final color = _statusColor(data.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.miscellaneous_services_rounded,
            color: AppColors.lightCopper,
            size: 29,
          ),
          const SizedBox(height: 14),
          Text(
            data.nomorPengajuan ?? '-',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            data.namaLengkap ?? '-',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Layanan: ${data.layanan?.nama ?? '-'}',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              data.status ?? 'Belum ada status',
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    String title,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 21,
          color: AppColors.copperDark,
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.charcoal,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusDropdown() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.line),
      ),
      child: DropdownButtonFormField<String>(
        initialValue: _selectedStatus,
        isExpanded: true,
        hint: const Text('Pilih Status Pengajuan'),
        decoration: InputDecoration(
          labelText: 'Status Pengajuan',
          labelStyle: GoogleFonts.inter(
            fontSize: 12,
            color: AppColors.muted,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        items: _statusOptions.map((status) {
          return DropdownMenuItem<String>(
            value: status,
            child: Text(
              status,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.charcoal,
              ),
            ),
          );
        }).toList(),
        onChanged: _isSaving
            ? null
            : (value) {
                setState(() {
                  _selectedStatus = value;
                });
              },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Pilih status pengajuan terlebih dahulu.';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildCatatanField() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.line),
      ),
      child: TextFormField(
        controller: _catatanController,
        enabled: !_isSaving,
        maxLines: 5,
        maxLength: 1000,
        decoration: InputDecoration(
          hintText: 'Tuliskan catatan atau keterangan petugas...',
          hintStyle: GoogleFonts.inter(
            fontSize: 12,
            color: AppColors.muted,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        style: GoogleFonts.inter(
          fontSize: 12,
          color: AppColors.charcoal,
        ),
      ),
    );
  }
}
