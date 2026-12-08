
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../models/bantuan/bantuan_model.dart';
import '../../../services/bantuan/bantuan_api_service.dart';

class DaftarPengajuanBantuanScreen extends StatefulWidget {
  const DaftarPengajuanBantuanScreen({super.key});

  @override
  State<DaftarPengajuanBantuanScreen> createState() =>
      _DaftarPengajuanBantuanScreenState();
}

class _DaftarPengajuanBantuanScreenState
    extends State<DaftarPengajuanBantuanScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  List<BantuanModel> _pengajuan = [];

  // Menyimpan ID pengajuan yang sedang diproses penghapusannya.
  final Set<int> _deletingIds = {};

  @override
  void initState() {
    super.initState();
    _loadPengajuan();
  }

  // Memuat daftar pengajuan dari API.
  Future<void> _loadPengajuan() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await BantuanApiService.getDaftarPengajuan();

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

  // Membuka halaman verifikasi dan memuat ulang daftar
  // ketika admin kembali ke halaman ini.
  Future<void> _bukaVerifikasi(int id) async {
    await context.push('/admin/bantuan/verifikasi/$id');

    if (!mounted) return;

    await _loadPengajuan();
  }

  // Dialog konfirmasi sebelum menghapus pengajuan.
  Future<void> _konfirmasiHapus(BantuanModel data) async {
    final id = data.id;

    if (id == null) {
      _tampilkanPesan(
        'ID pengajuan tidak ditemukan.',
        Colors.red,
      );
      return;
    }

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Hapus Pengajuan?',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: AppColors.charcoal,
            ),
          ),
          content: Text(
            'Apakah Anda yakin ingin menghapus pengajuan '
            '${data.nomorPengajuan ?? ''} atas nama '
            '${data.namaLengkap ?? '-'}?\n\n'
            'Data pengajuan dan riwayatnya akan dihapus '
            'secara permanen.',
            style: GoogleFonts.inter(
              fontSize: 13,
              height: 1.5,
              color: AppColors.muted,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(
                'Batal',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 17,
              ),
              label: const Text('Ya, Hapus'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ],
        );
      },
    );

    if (konfirmasi == true && mounted) {
      await _hapusPengajuan(id);
    }
  }

  // Memanggil API untuk menghapus pengajuan.
  Future<void> _hapusPengajuan(int id) async {
    if (_deletingIds.contains(id)) return;

    setState(() {
      _deletingIds.add(id);
    });

    try {
      await BantuanApiService.hapusPengajuan(id);

      if (!mounted) return;

      _tampilkanPesan(
        'Pengajuan bantuan berhasil dihapus.',
        Colors.green,
      );

      // Muat ulang daftar setelah penghapusan berhasil.
      await _loadPengajuan();
    } catch (e) {
      if (!mounted) return;

      _tampilkanPesan(
        'Gagal menghapus pengajuan: $e',
        AppColors.danger,
      );
    } finally {
      if (mounted) {
        setState(() {
          _deletingIds.remove(id);
        });
      }
    }
  }

  // Menampilkan notifikasi.
  void _tampilkanPesan(String pesan, Color warna) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            pesan,
            style: GoogleFonts.inter(fontSize: 12),
          ),
          backgroundColor: warna,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // Warna badge berdasarkan status.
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

  // Format tanggal pengajuan.
  String _formatTanggal(String? tanggal) {
    if (tanggal == null || tanggal.isEmpty) {
      return '-';
    }

    final parsed = DateTime.tryParse(tanggal);

    if (parsed == null) return tanggal;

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

    return '${parsed.day} ${bulan[parsed.month - 1]} ${parsed.year}';
  }

  // Menghitung jumlah pengajuan berdasarkan status.
  int _jumlahStatus(String status) {
    return _pengajuan.where((item) {
      return item.status?.toLowerCase() == status.toLowerCase();
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.charcoal,
        foregroundColor: AppColors.white,
        title: Text(
          'Daftar Pengajuan Bantuan',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _loadPengajuan,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.copper,
        onRefresh: _loadPengajuan,
        child: _buildBody(),
      ),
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
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 100),
          const Icon(
            Icons.cloud_off_rounded,
            size: 55,
            color: AppColors.danger,
          ),
          const SizedBox(height: 16),
          Text(
            'Gagal Memuat Pengajuan',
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
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton.icon(
              onPressed: _loadPengajuan,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(18),
      children: [
        _buildHeader(),
        const SizedBox(height: 20),
        _buildSummary(),
        const SizedBox(height: 24),
        Text(
          'Data Pengajuan',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.charcoal,
          ),
        ),
        const SizedBox(height: 12),
        if (_pengajuan.isEmpty)
          _buildEmptyState()
        else
          ..._pengajuan.map(_buildPengajuanCard),
      ],
    );
  }

  // Header halaman.
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pengajuan Bantuan Masyarakat',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: AppColors.charcoal,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Periksa dan kelola seluruh pengajuan bantuan '
          'yang masuk.',
          style: GoogleFonts.inter(
            fontSize: 12,
            color: AppColors.muted,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // Ringkasan jumlah pengajuan.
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
          (_jumlahStatus('Menunggu Verifikasi') +
                  _jumlahStatus('menunggu_verifikasi'))
              .toString(),
          Icons.pending_actions_rounded,
          Colors.orange,
        ),
        _buildSummaryCard(
          'Disetujui',
          _jumlahStatus('Disetujui').toString(),
          Icons.check_circle_outline_rounded,
          Colors.green,
        ),
        _buildSummaryCard(
          'Ditolak',
          _jumlahStatus('Ditolak').toString(),
          Icons.cancel_outlined,
          AppColors.danger,
        ),
      ],
    );
  }

  // Komponen kartu ringkasan.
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
          Icon(icon, color: color, size: 25),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.charcoal,
                  ),
                ),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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
  }

  // Kartu setiap pengajuan.
  Widget _buildPengajuanCard(BantuanModel data) {
    final color = _statusColor(data.status);
    final id = data.id;
    final sedangDihapus = id != null && _deletingIds.contains(id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            children: [
              Expanded(
                child: Text(
                  data.nomorPengajuan ?? 'Nomor belum tersedia',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  data.status ?? 'Belum ada status',
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            data.namaLengkap ?? '-',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            Icons.badge_outlined,
            'NIK',
            data.nik ?? '-',
          ),
          _buildInfoRow(
            Icons.phone_outlined,
            'Nomor HP',
            data.nomorHp ?? '-',
          ),
          _buildInfoRow(
            Icons.location_on_outlined,
            'Desa/Kelurahan',
            data.desaKelurahan ?? '-',
          ),
          _buildInfoRow(
            Icons.calendar_today_outlined,
            'Tanggal',
            _formatTanggal(data.createdAt),
          ),
          const SizedBox(height: 14),

          // Tombol verifikasi / ubah status.
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: data.id == null || sedangDihapus
                  ? null
                  : () => _bukaVerifikasi(data.id!),
              icon: const Icon(
                Icons.fact_check_outlined,
                size: 17,
              ),
              label: const Text('Verifikasi / Ubah Status'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.copper,
                foregroundColor: AppColors.white,
                disabledBackgroundColor: AppColors.muted,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Tombol detail dan hapus tetap tersedia.
          Row(
            children: [
              Expanded(
                flex: 3,
                child: OutlinedButton.icon(
                  onPressed: data.id == null
                      ? null
                      : () {
                          context.push(
                            '/admin/bantuan/detail/${data.id}',
                          );
                        },
                  icon: const Icon(
                    Icons.visibility_outlined,
                    size: 17,
                  ),
                  label: const Text('Detail'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.copperDark,
                    side: const BorderSide(
                      color: AppColors.copper,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: data.id == null || sedangDihapus
                      ? null
                      : () => _konfirmasiHapus(data),
                  icon: sedangDihapus
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.danger,
                          ),
                        )
                      : const Icon(
                          Icons.delete_outline_rounded,
                          size: 17,
                        ),
                  label: Text(
                    sedangDihapus ? 'Menghapus' : 'Hapus',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(
                      color: AppColors.danger,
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

  // Informasi pemohon.
  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Icon(
            icon,
            size: 15,
            color: AppColors.muted,
          ),
          const SizedBox(width: 8),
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
          Expanded(
            child: Text(
              value,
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

  // Tampilan jika belum ada pengajuan.
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.inbox_outlined,
            size: 55,
            color: AppColors.muted,
          ),
          const SizedBox(height: 12),
          Text(
            'Belum Ada Pengajuan',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pengajuan bantuan masyarakat akan muncul '
            'di halaman ini.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
