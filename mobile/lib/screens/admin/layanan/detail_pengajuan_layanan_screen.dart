
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../models/layanan/pengajuan_layanan_model.dart';
import '../../../services/layanan/layanan_api_service.dart';

class DetailPengajuanLayananScreen extends StatefulWidget {
  final int pengajuanId;

  const DetailPengajuanLayananScreen({
    super.key,
    required this.pengajuanId,
  });

  @override
  State<DetailPengajuanLayananScreen> createState() =>
      _DetailPengajuanLayananScreenState();
}

class _DetailPengajuanLayananScreenState
    extends State<DetailPengajuanLayananScreen> {
  PengajuanLayananModel? _pengajuan;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDetail();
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

      setState(() {
        _pengajuan = result;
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

  String _formatTanggal(String? tanggal) {
    if (tanggal == null || tanggal.isEmpty) {
      return '-';
    }

    try {
      final date = DateTime.parse(tanggal).toLocal();

      const bulan = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];

      return '${date.day} ${bulan[date.month - 1]} ${date.year}';
    } catch (_) {
      return tanggal;
    }
  }

  void _kembali() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/admin/layanan/daftar');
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
          onPressed: _kembali,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          'Detail Pengajuan Layanan',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _loadDetail,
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
                'Gagal Memuat Detail Pengajuan',
                textAlign: TextAlign.center,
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

    return RefreshIndicator(
      onRefresh: _loadDetail,
      color: AppColors.copper,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(data),
            const SizedBox(height: 20),

            _buildSectionTitle(
              'Informasi Pemohon',
              Icons.person_outline_rounded,
            ),
            const SizedBox(height: 12),

            _buildInfoCard([
              _buildInfoRow(
                Icons.person_outline_rounded,
                'Nama Lengkap',
                data.namaLengkap,
              ),
              _buildInfoRow(
                Icons.people_outline_rounded,
                'Jenis Pemohon',
                data.jenisPemohon == 'instansi'
                    ? 'Instansi'
                    : 'Perorangan',
              ),
              if (data.namaInstansi != null &&
                  data.namaInstansi!.isNotEmpty)
                _buildInfoRow(
                  Icons.business_outlined,
                  'Nama Instansi',
                  data.namaInstansi,
                ),
              _buildInfoRow(
                Icons.phone_outlined,
                'Nomor HP',
                data.nomorHp,
              ),
              _buildInfoRow(
                Icons.location_on_outlined,
                'Alamat',
                data.alamat,
              ),
            ]),
            const SizedBox(height: 20),

            _buildSectionTitle(
              'Informasi Layanan',
              Icons.miscellaneous_services_rounded,
            ),
            const SizedBox(height: 12),

            _buildInfoCard([
              _buildInfoRow(
                Icons.confirmation_number_outlined,
                'ID Layanan',
                data.layananId?.toString(),
              ),
              _buildInfoRow(
                Icons.miscellaneous_services_outlined,
                'Nama Layanan',
                data.layanan?.nama,
              ),
              _buildInfoRow(
                Icons.numbers_rounded,
                'Nomor Layanan',
                data.layanan?.nomorLayanan,
              ),
              _buildInfoRow(
                Icons.description_outlined,
                'Deskripsi Layanan',
                data.layanan?.deskripsi,
              ),
            ]),
            const SizedBox(height: 20),

            _buildSectionTitle(
              'Keperluan Pengajuan',
              Icons.edit_note_rounded,
            ),
            const SizedBox(height: 12),

            _buildTextCard(
              data.keperluan,
              'Tidak ada keterangan keperluan.',
            ),
            const SizedBox(height: 20),

            _buildSectionTitle(
              'Catatan Petugas',
              Icons.assignment_outlined,
            ),
            const SizedBox(height: 12),

            _buildTextCard(
              data.catatanPetugas,
              'Belum ada catatan dari petugas.',
            ),
            const SizedBox(height: 20),

            _buildSectionTitle(
              'Informasi Pengajuan',
              Icons.calendar_month_rounded,
            ),
            const SizedBox(height: 12),

            _buildInfoCard([
              _buildInfoRow(
                Icons.confirmation_number_outlined,
                'Nomor Pengajuan',
                data.nomorPengajuan,
              ),
              _buildInfoRow(
                Icons.calendar_today_outlined,
                'Tanggal Pengajuan',
                _formatTanggal(data.createdAt),
              ),
              _buildInfoRow(
                Icons.update_rounded,
                'Terakhir Diperbarui',
                _formatTanggal(data.updatedAt),
              ),
            ]),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.push(
                    '/admin/layanan/pembaruan/${widget.pengajuanId}',
                  ).then((_) {
                    _loadDetail();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.copper,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.edit_rounded),
                label: Text(
                  'PERBARUI STATUS PENGAJUAN',
                  style: GoogleFonts.inter(
                    fontSize: 12,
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
                onPressed: _kembali,
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('KEMBALI KE DAFTAR'),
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
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(PengajuanLayananModel data) {
    final color = _statusColor(data.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
            size: 30,
          ),
          const SizedBox(height: 15),
          Text(
            'NOMOR PENGAJUAN',
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.white.withValues(alpha: 0.7),
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.nomorPengajuan ?? '-',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  size: 8,
                  color: color,
                ),
                const SizedBox(width: 7),
                Text(
                  data.status ?? 'Belum ada status',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ],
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

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i != children.length - 1)
              const Divider(height: 20),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String? value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: AppColors.copperDark,
        ),
        const SizedBox(width: 11),
        SizedBox(
          width: 115,
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.muted,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value == null || value.isEmpty ? '-' : value,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.charcoal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextCard(
    String? value,
    String emptyMessage,
  ) {
    final isEmpty = value == null || value.trim().isEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(
        isEmpty ? emptyMessage : value,
        style: GoogleFonts.inter(
          fontSize: 12,
          height: 1.7,
          color: isEmpty ? AppColors.muted : AppColors.charcoal,
        ),
      ),
    );
  }
}
