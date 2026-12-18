
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../models/pengaduan/pengaduan_model.dart';
import '../../../services/pengaduan/pengaduan_api_service.dart';

class PilihPengaduanScreen extends StatefulWidget {
  final String tujuan;

  const PilihPengaduanScreen({
    super.key,
    required this.tujuan,
  });

  @override
  State<PilihPengaduanScreen> createState() =>
      _PilihPengaduanScreenState();
}

class _PilihPengaduanScreenState
    extends State<PilihPengaduanScreen> {
  List<PengaduanModel> daftar = [];
  bool loading = true;
  String? error;

  bool get menujuDetail => widget.tujuan == 'detail';

  @override
  void initState() {
    super.initState();
    _muatPengaduan();
  }

  Future<void> _muatPengaduan() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final hasil =
          await PengaduanApiService.getDaftarPengaduan();

      if (!mounted) return;

      setState(() {
        daftar = hasil;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  void _pilihPengaduan(int id) {
    if (menujuDetail) {
      context.push('/admin/pengaduan/detail/$id');
    } else {
      context.push('/admin/pengaduan/pembaruan/$id');
    }
  }

  Color _warnaStatus(String status) {
    switch (status.toLowerCase()) {
      case 'baru':
        return Colors.blue;
      case 'diproses':
        return Colors.orange;
      case 'selesai':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFF292F36),
        foregroundColor: Colors.white,
        title: Text(
          menujuDetail
              ? 'Pilih Pengaduan - Detail'
              : 'Pilih Pengaduan - Pembaruan Status',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isiHalaman(),
    );
  }

  Widget _isiHalaman() {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFFC66B32),
        ),
      );
    }

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 45,
              ),
              const SizedBox(height: 12),
              const Text(
                'Gagal memuat daftar pengaduan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _muatPengaduan,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (daftar.isEmpty) {
      return const Center(
        child: Text('Belum ada data pengaduan.'),
      );
    }

    return RefreshIndicator(
      onRefresh: _muatPengaduan,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            menujuDetail
                ? 'Pilih laporan yang ingin dilihat detailnya.'
                : 'Pilih laporan yang ingin diperbarui statusnya.',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF555555),
            ),
          ),
          const SizedBox(height: 16),
          ...daftar.map(_kartuPengaduan),
        ],
      ),
    );
  }

  Widget _kartuPengaduan(PengaduanModel data) {
    final warna = _warnaStatus(data.status);
    final id = data.id;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(
          color: Color(0xFFE8E8E5),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: id == null ? null : () => _pilihPengaduan(id),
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
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: warna.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      data.status,
                      style: TextStyle(
                        color: warna,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                data.judul,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF292F36),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Nama: ${data.namaLengkap}',
                style: const TextStyle(
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Kategori: ${data.kategori}',
                style: const TextStyle(
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    id == null
                        ? 'ID pengaduan tidak tersedia'
                        : menujuDetail
                            ? 'Lihat Detail'
                            : 'Perbarui Status',
                    style: TextStyle(
                      color: id == null
                          ? Colors.grey
                          : const Color(0xFFC66B32),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: id == null
                        ? Colors.grey
                        : const Color(0xFFC66B32),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
