
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../services/pengaduan/pengaduan_api_service.dart';
import '../../../models/pengaduan/pengaduan_model.dart';

class DaftarPengaduanScreen extends StatefulWidget {
  final String mode;

  const DaftarPengaduanScreen({
    super.key,
    this.mode = 'daftar',
  });

  @override
  State<DaftarPengaduanScreen> createState() =>
      _DaftarPengaduanScreenState();
}

class _DaftarPengaduanScreenState
    extends State<DaftarPengaduanScreen> {
  List<PengaduanModel> pengaduanList = [];
  bool isLoading = true;
  String? errorMessage;

  String get pageTitle {
    switch (widget.mode) {
      case 'detail':
        return 'Pilih Pengaduan untuk Dilihat';
      case 'pembaruan':
        return 'Pilih Pengaduan untuk Diperbarui';
      default:
        return 'Daftar Pengaduan';
    }
  }

  String get actionLabel {
    switch (widget.mode) {
      case 'detail':
        return 'Lihat Detail';
      case 'pembaruan':
        return 'Perbarui Status';
      default:
        return 'Lihat Detail';
    }
  }

  @override
  void initState() {
    super.initState();
    loadPengaduan();
  }

  Future<void> loadPengaduan() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data =
          await PengaduanApiService.getDaftarPengaduan();

      if (!mounted) return;

      setState(() {
        pengaduanList = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'baru':
        return const Color(0xFF2563EB);
      case 'diproses':
        return const Color(0xFFD97706);
      case 'selesai':
        return const Color(0xFF16A34A);
      default:
        return Colors.grey;
    }
  }

  String formatTanggal(DateTime? tanggal) {
    if (tanggal == null) return '-';

    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  void bukaPengaduan(PengaduanModel data) {
    if (data.id == null) return;

    if (widget.mode == 'pembaruan') {
      context.push('/admin/pengaduan/pembaruan/${data.id}');
      return;
    }

    context.push('/admin/pengaduan/detail/${data.id}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFF292F36),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          pageTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: loadPengaduan,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadPengaduan,
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFFC66B32),
        ),
      );
    }

    if (errorMessage != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          const Icon(
            Icons.error_outline,
            size: 55,
            color: Colors.redAccent,
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Gagal Memuat Pengaduan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Center(
            child: ElevatedButton.icon(
              onPressed: loadPengaduan,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC66B32),
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      );
    }

    if (pengaduanList.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 130),
          Icon(
            Icons.inbox_outlined,
            size: 65,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Center(
            child: Text(
              'Belum Ada Pengaduan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 8),
          Center(
            child: Text(
              'Pengaduan masyarakat akan muncul di sini.',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        _buildSummary(),
        const SizedBox(height: 20),
        Text(
          'Data Pengaduan (${pengaduanList.length})',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF292F36),
          ),
        ),
        const SizedBox(height: 12),
        ...pengaduanList.map(_buildPengaduanCard),
      ],
    );
  }

  Widget _buildSummary() {
    final baru = pengaduanList
        .where((e) => e.status.toLowerCase() == 'baru')
        .length;

    final diproses = pengaduanList
        .where((e) => e.status.toLowerCase() == 'diproses')
        .length;

    final selesai = pengaduanList
        .where((e) => e.status.toLowerCase() == 'selesai')
        .length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF292F36),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Pengaduan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _summaryItem('Baru', baru, Colors.blue.shade300),
              _summaryItem(
                'Diproses',
                diproses,
                Colors.orange.shade300,
              ),
              _summaryItem(
                'Selesai',
                selesai,
                Colors.green.shade300,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, int total, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$total',
            style: TextStyle(
              color: color,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPengaduanCard(PengaduanModel data) {
    final color = statusColor(data.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E8E5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => bukaPengaduan(data),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      data.nomorPengaduan ?? '-',
                      style: const TextStyle(
                        color: Color(0xFFC66B32),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      data.status,
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Text(
                data.judul,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF292F36),
                ),
              ),
              const SizedBox(height: 12),
              _infoRow(Icons.person_outline, data.namaLengkap),
              _infoRow(Icons.phone_outlined, data.nomorHp),
              _infoRow(Icons.category_outlined, data.kategori),
              _infoRow(
                Icons.calendar_today_outlined,
                formatTanggal(data.createdAt),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    actionLabel,
                    style: const TextStyle(
                      color: Color(0xFFC66B32),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFFC66B32),
                    size: 16,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
