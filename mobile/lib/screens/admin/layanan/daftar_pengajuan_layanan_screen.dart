
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../models/layanan/pengajuan_layanan_model.dart';
import '../../../services/layanan/layanan_api_service.dart';

class DaftarPengajuanLayananScreen extends StatefulWidget {
  const DaftarPengajuanLayananScreen({super.key});

  @override
  State<DaftarPengajuanLayananScreen> createState() =>
      _DaftarPengajuanLayananScreenState();
}

class _DaftarPengajuanLayananScreenState
    extends State<DaftarPengajuanLayananScreen> {
  List<PengajuanLayananModel> _pengajuan = [];

  bool _isLoading = true;
  String? _errorMessage;
  String _filterStatus = 'Semua';

  static const List<String> _filterOptions = [
    'Semua',
    'Menunggu Verifikasi',
    'Diverifikasi',
    'Disetujui',
    'Ditolak',
  ];

  @override
  void initState() {
    super.initState();
    _loadPengajuan();
  }

  Future<void> _loadPengajuan() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final result = await LayananApiService.getDaftarPengajuan();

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

  List<PengajuanLayananModel> get _filteredPengajuan {
    if (_filterStatus == 'Semua') {
      return _pengajuan;
    }

    return _pengajuan.where((item) {
      return item.status?.toLowerCase() ==
          _filterStatus.toLowerCase();
    }).toList();
  }

  int _jumlahStatus(String status) {
    return _pengajuan.where((item) {
      return item.status?.toLowerCase() == status.toLowerCase();
    }).length;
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
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];

      return '${date.day} ${bulan[date.month - 1]} ${date.year}';
    } catch (_) {
      return tanggal;
    }
  }

  void _bukaPembaruan(int id) {
    context.push('/admin/layanan/pembaruan/$id').then((_) {
      _loadPengajuan();
    });
  }

  void _bukaDetail(int id) {
    context.push('/admin/layanan/detail/$id').then((_) {
      _loadPengajuan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.charcoal,
        foregroundColor: AppColors.white,
        leading: IconButton(
          onPressed: () => context.go('/admin/layanan'),
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Kembali',
        ),
        title: Text(
          'Daftar Pengajuan Layanan',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadPengajuan,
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
                onPressed: _loadPengajuan,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPengajuan,
      color: AppColors.copper,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _buildHeader(),
          const SizedBox(height: 18),
          _buildSummary(),
          const SizedBox(height: 22),
          _buildFilter(),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Data Pengajuan',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.charcoal,
                ),
              ),
              Text(
                '${_filteredPengajuan.length} data',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_filteredPengajuan.isEmpty)
            _buildEmptyState()
          else
            ..._filteredPengajuan.map(_buildPengajuanCard),
          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.miscellaneous_services_rounded,
              color: AppColors.lightCopper,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pengelolaan Pengajuan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Kelola dan pantau seluruh permohonan layanan.',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.8,
      children: [
        _buildSummaryCard(
          'Total Pengajuan',
          _pengajuan.length.toString(),
          Icons.assignment_rounded,
          AppColors.navy,
        ),
        _buildSummaryCard(
          'Menunggu Verifikasi',
          _jumlahStatus('Menunggu Verifikasi').toString(),
          Icons.hourglass_top_rounded,
          Colors.orange,
        ),
        _buildSummaryCard(
          'Diverifikasi',
          _jumlahStatus('Diverifikasi').toString(),
          Icons.fact_check_rounded,
          Colors.blue,
        ),
        _buildSummaryCard(
          'Disetujui',
          _jumlahStatus('Disetujui').toString(),
          Icons.check_circle_rounded,
          Colors.green,
        ),
        _buildSummaryCard(
          'Ditolak',
          _jumlahStatus('Ditolak').toString(),
          Icons.cancel_rounded,
          AppColors.danger,
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 19,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.charcoal,
                  ),
                ),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilter() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filter Status Pengajuan',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _filterStatus,
            isExpanded: true,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            items: _filterOptions.map((status) {
              return DropdownMenuItem<String>(
                value: status,
                child: Text(
                  status,
                  style: GoogleFonts.inter(fontSize: 12),
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                _filterStatus = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPengajuanCard(PengajuanLayananModel data) {
    final statusColor = _statusColor(data.status);
    final id = data.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  data.nomorPengajuan ?? 'Nomor pengajuan belum tersedia',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  data.status ?? '-',
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 22),
          _buildInfoRow(
            Icons.person_outline_rounded,
            'Nama Pemohon',
            data.namaLengkap,
          ),
          _buildInfoRow(
            Icons.business_outlined,
            'Jenis Pemohon',
            data.jenisPemohon == 'instansi'
                ? 'Instansi'
                : 'Perorangan',
          ),
          if (data.namaInstansi != null &&
              data.namaInstansi!.isNotEmpty)
            _buildInfoRow(
              Icons.apartment_rounded,
              'Nama Instansi',
              data.namaInstansi,
            ),
          _buildInfoRow(
            Icons.miscellaneous_services_outlined,
            'Nama Layanan',
            data.layanan?.nama,
          ),
          _buildInfoRow(
            Icons.phone_outlined,
            'Nomor HP',
            data.nomorHp,
          ),
          _buildInfoRow(
            Icons.calendar_today_outlined,
            'Tanggal Pengajuan',
            _formatTanggal(data.createdAt),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: id == null ? null : () => _bukaDetail(id),
                  icon: const Icon(Icons.visibility_outlined, size: 17),
                  label: const Text('Detail'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    side: const BorderSide(color: AppColors.navy),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    textStyle: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: id == null
                      ? null
                      : () => _bukaPembaruan(id),
                  icon: const Icon(Icons.edit_rounded, size: 17),
                  label: const Text('Ubah Status'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.copper,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    textStyle: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String? value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 17,
            color: AppColors.copperDark,
          ),
          const SizedBox(width: 9),
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.muted,
              ),
            ),
          ),
          const SizedBox(width: 5),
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
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.inbox_rounded,
            size: 48,
            color: AppColors.muted,
          ),
          const SizedBox(height: 12),
          Text(
            'Belum Ada Pengajuan',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _filterStatus == 'Semua'
                ? 'Belum terdapat data pengajuan layanan.'
                : 'Tidak ada pengajuan dengan status "$_filterStatus".',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
