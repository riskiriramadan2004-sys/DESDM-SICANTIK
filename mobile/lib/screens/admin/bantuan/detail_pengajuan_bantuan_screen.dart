import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../models/bantuan/bantuan_model.dart';
import '../../../services/bantuan/bantuan_api_service.dart';
import 'preview_dokumen_screen.dart';

class DetailPengajuanBantuanScreen extends StatefulWidget {
  final int pengajuanId;

  const DetailPengajuanBantuanScreen({
    super.key,
    required this.pengajuanId,
  });

  @override
  State<DetailPengajuanBantuanScreen> createState() =>
      _DetailPengajuanBantuanScreenState();
}

class _DetailPengajuanBantuanScreenState
    extends State<DetailPengajuanBantuanScreen> {
  BantuanModel? _pengajuan;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  // =====================================================
  // MEMUAT DETAIL PENGAJUAN
  // =====================================================

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result =
          await BantuanApiService.getDetailPengajuan(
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

  // =====================================================
  // MEMBUKA DOKUMEN PDF / JPG / PNG
  // =====================================================

  Future<void> _bukaDokumen({
    required String title,
    required String jenis,
  }) async {
    bool dialogTerbuka = false;

    try {
      // Tampilkan loading
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(
            color: AppColors.copper,
          ),
        ),
      );

      dialogTerbuka = true;

      // Ambil dokumen dari API Laravel
      final response =
          await BantuanApiService.getDokumenPengajuan(
        id: widget.pengajuanId,
        jenis: jenis,
      );

      // DEBUG DOKUMEN
      debugPrint('========== DEBUG DOKUMEN ==========');
      debugPrint('Jenis dokumen: $jenis');
      debugPrint('Status HTTP: ${response.statusCode}');
      debugPrint(
        'Content-Type: ${response.headers['content-type']}',
      );
      debugPrint('Ukuran file: ${response.bodyBytes.length}');
      debugPrint(
        'Signature: ${response.bodyBytes.take(20).toList()}',
      );
      debugPrint('===================================');
      
      if (!mounted) return;

      // Tutup loading
      Navigator.of(
        context,
        rootNavigator: true,
      ).pop();

      dialogTerbuka = false;

      // Periksa tipe dokumen
      final contentType =
          response.headers['content-type']
              ?.split(';')
              .first
              .trim()
              .toLowerCase() ??
          '';

      final isPdf = contentType == 'application/pdf';

      final isImage =
          contentType == 'image/jpeg' ||
          contentType == 'image/png';

      if (!isPdf && !isImage) {
        throw Exception(
          'Format dokumen tidak didukung.',
        );
      }

      // Buka halaman preview dokumen
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PreviewDokumenScreen(
            title: title,
            bytes: response.bodyBytes,
            contentType: contentType,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      // Tutup loading jika masih terbuka
      if (dialogTerbuka) {
        Navigator.of(
          context,
          rootNavigator: true,
        ).pop();

        dialogTerbuka = false;
      }

      // Tampilkan pesan kesalahan
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal membuka dokumen: ${e.toString()}',
            style: GoogleFonts.inter(
              fontSize: 12,
            ),
          ),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // =====================================================
  // WARNA STATUS PENGAJUAN
  // =====================================================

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

  // =====================================================
  // FORMAT TANGGAL
  // =====================================================

  String _formatTanggal(String? tanggal) {
    if (tanggal == null || tanggal.isEmpty) {
      return '-';
    }

    final parsed = DateTime.tryParse(tanggal);

    if (parsed == null) return tanggal;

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

    return '${parsed.day} ${bulan[parsed.month - 1]} ${parsed.year}';
  }

  // =====================================================
  // BUILD HALAMAN
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.charcoal,
        foregroundColor: AppColors.white,
        title: Text(
          'Detail Pengajuan Bantuan',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadDetail,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  // =====================================================
  // BODY HALAMAN
  // =====================================================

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
              const SizedBox(height: 15),
              Text(
                'Gagal Memuat Detail',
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
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _loadDetail,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_pengajuan == null) {
      return const Center(
        child: Text(
          'Data pengajuan tidak ditemukan.',
        ),
      );
    }

    final data = _pengajuan!;

    return RefreshIndicator(
      color: AppColors.copper,
      onRefresh: _loadDetail,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(18),
        children: [
          // HEADER
          _buildHeader(data),

          const SizedBox(height: 18),

          // IDENTITAS PEMOHON
          _buildSection(
            title: 'Identitas Pemohon',
            icon: Icons.person_outline_rounded,
            children: [
              _buildInfo(
                'Nama Lengkap',
                data.namaLengkap,
              ),
              _buildInfo(
                'NIK',
                data.nik,
              ),
              _buildInfo(
                'Nomor KK',
                data.nomorKk,
              ),
              _buildInfo(
                'Nomor HP',
                data.nomorHp,
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ALAMAT PEMOHON
          _buildSection(
            title: 'Alamat Pemohon',
            icon: Icons.location_on_outlined,
            children: [
              _buildInfo(
                'Alamat',
                data.alamat,
              ),
              _buildInfo(
                'Desa/Kelurahan',
                data.desaKelurahan,
              ),
              _buildInfo(
                'Kecamatan',
                data.kecamatan,
              ),
              _buildInfo(
                'Kabupaten/Kota',
                data.kabupatenKota,
              ),
              _buildInfo(
                'Provinsi',
                data.provinsi,
              ),
            ],
          ),

          const SizedBox(height: 14),

          // KONDISI RUMAH
          _buildSection(
            title: 'Kondisi Rumah',
            icon: Icons.home_work_outlined,
            children: [
              _buildInfo(
                'Kepemilikan Rumah',
                data.statusKepemilikanRumah,
              ),
              _buildInfo(
                'Kondisi Rumah',
                data.kondisiRumah,
              ),
            ],
          ),

          const SizedBox(height: 14),

          // INFORMASI LISTRIK
          _buildSection(
            title: 'Informasi Listrik',
            icon: Icons.bolt_rounded,
            children: [
              _buildInfo(
                'Sumber Listrik',
                data.sumberListrik,
              ),
              _buildInfo(
                'Daya Listrik',
                data.dayaListrik,
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ALASAN PENGAJUAN
          _buildSection(
            title: 'Alasan Pengajuan',
            icon: Icons.description_outlined,
            children: [
              Text(
                data.alasanPengajuan ?? '-',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  height: 1.7,
                  color: AppColors.charcoal,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // DOKUMEN PERSYARATAN
          _buildSection(
            title: 'Dokumen Persyaratan',
            icon: Icons.folder_outlined,
            children: [
              _buildDocument(
                title: 'Dokumen KTP',
                path: data.dokumenKtp,
                jenis: 'ktp',
              ),

              _buildDocument(
                title: 'Dokumen Kartu Keluarga',
                path: data.dokumenKk,
                jenis: 'kk',
              ),

              _buildDocument(
                title: 'Dokumen Pendukung',
                path: data.dokumenPendukung,
                jenis: 'pendukung',
              ),
            ],
          ),

          const SizedBox(height: 14),

          // RIWAYAT PENGAJUAN
          _buildSection(
            title: 'Riwayat Pengajuan',
            icon: Icons.history_rounded,
            children: [
              if (data.riwayat.isEmpty)
                Text(
                  'Belum ada riwayat pengajuan.',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                )
              else
                ...data.riwayat.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: 15,
                    ),
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.circle,
                          size: 10,
                          color: AppColors.copper,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.status ?? '-',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.charcoal,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.keterangan ?? '-',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatTanggal(item.createdAt),
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),

          const SizedBox(height: 14),

          // INFORMASI PENGAJUAN
          _buildSection(
            title: 'Informasi Pengajuan',
            icon: Icons.info_outline_rounded,
            children: [
              _buildInfo(
                'Nomor Pengajuan',
                data.nomorPengajuan,
              ),
              _buildInfo(
                'Tanggal Pengajuan',
                _formatTanggal(data.createdAt),
              ),
              _buildInfo(
                'Catatan Petugas',
                data.catatanPetugas,
              ),
            ],
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // =====================================================
  // HEADER PENGAJUAN
  // =====================================================

  Widget _buildHeader(BantuanModel data) {
    final color = _statusColor(data.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.volunteer_activism_rounded,
            size: 30,
            color: AppColors.lightCopper,
          ),
          const SizedBox(height: 15),
          Text(
            data.nomorPengajuan ?? '-',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              data.status ?? 'Belum ada status',
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // SECTION / KARTU INFORMASI
  // =====================================================

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: AppColors.copperDark,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ...children,
        ],
      ),
    );
  }

  // =====================================================
  // INFORMASI DETAIL
  // =====================================================

  Widget _buildInfo(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value == null || value.isEmpty
                ? '-'
                : value,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.charcoal,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // DOKUMEN PERSYARATAN
  // =====================================================

  Widget _buildDocument({
    required String title,
    required String? path,
    required String jenis,
  }) {
    final tersedia = path != null && path.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(
        bottom: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),

        // Dokumen hanya bisa diklik jika tersedia
        onTap: tersedia
            ? () => _bukaDokumen(
                  title: title,
                  jenis: jenis,
                )
            : null,

        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                tersedia
                    ? Icons.insert_drive_file_outlined
                    : Icons.file_present_outlined,
                color: tersedia
                    ? AppColors.copperDark
                    : AppColors.muted,
                size: 22,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoal,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      tersedia
                          ? path
                          : 'Belum tersedia',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        color: AppColors.muted,
                      ),
                    ),

                    if (tersedia) ...[
                      const SizedBox(height: 7),

                      Row(
                        children: [
                          const Icon(
                            Icons.visibility_outlined,
                            size: 13,
                            color: AppColors.copperDark,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Lihat Dokumen',
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.copperDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Icon(
                tersedia
                    ? Icons.check_circle_outline_rounded
                    : Icons.remove_circle_outline_rounded,
                color: tersedia
                    ? Colors.green
                    : AppColors.muted,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
