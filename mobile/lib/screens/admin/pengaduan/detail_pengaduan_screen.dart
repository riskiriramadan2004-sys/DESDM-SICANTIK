
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../models/pengaduan/pengaduan_model.dart';
import '../../../services/pengaduan/pengaduan_api_service.dart';

class DetailPengaduanScreen extends StatefulWidget {
  final int pengaduanId;

  const DetailPengaduanScreen({
    super.key,
    required this.pengaduanId,
  });

  @override
  State<DetailPengaduanScreen> createState() =>
      _DetailPengaduanScreenState();
}

class _DetailPengaduanScreenState
    extends State<DetailPengaduanScreen> {
  PengaduanModel? pengaduan;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadDetail();
  }

  Uri _buildFileUri(String path) {
    final cleanPath = path.trim().replaceAll('\\', '/');
    final existingUri = Uri.tryParse(cleanPath);

    if (existingUri != null &&
        (existingUri.scheme == 'http' ||
            existingUri.scheme == 'https')) {
      return existingUri;
    }

    final normalizedPath =
        cleanPath.replaceFirst(RegExp(r'^/+'), '');

    if (normalizedPath.startsWith('storage/')) {
      return Uri.parse(
        'http://127.0.0.1:8000/$normalizedPath',
      );
    }

    return Uri.parse(
      'http://127.0.0.1:8000/storage/$normalizedPath',
    );
  }

  Future<void> bukaLampiran(String path) async {
    try {
      final uri = _buildFileUri(path);

      final opened = await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
      );

      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lampiran tidak dapat dibuka.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuka lampiran: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> loadDetail() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result =
          await PengaduanApiService.getDetailPengaduan(
        widget.pengaduanId,
      );

      if (!mounted) return;

      setState(() {
        pengaduan = result;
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

  Color _statusColor(String status) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFF292F36),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Detail Pengaduan',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: loadDetail,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFFC66B32),
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 50,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: loadDetail,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (pengaduan == null) {
      return const Center(
        child: Text('Data pengaduan tidak ditemukan.'),
      );
    }

    return RefreshIndicator(
      onRefresh: loadDetail,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildIdentitasCard(),
          const SizedBox(height: 16),
          _buildIsiPengaduanCard(),
          const SizedBox(height: 16),
          _buildLampiranCard(),
        ],
      ),
    );
  }

  Widget _buildIdentitasCard() {
    final data = pengaduan!;
    final color = _statusColor(data.status);

    return _card(
      title: 'Informasi Pengaduan',
      icon: Icons.assignment_outlined,
      children: [
        _detailRow(
          'Nomor Pengaduan',
          data.nomorPengaduan ?? '-',
        ),
        _detailRow('Nama Lengkap', data.namaLengkap),
        _detailRow('Nomor HP', data.nomorHp),
        _detailRow('Kategori', data.kategori),
        _detailRow('Judul', data.judul),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Status Pengaduan',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 7),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                data.status,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        if (data.tanggapan != null &&
            data.tanggapan!.trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          _detailRow('Tanggapan Admin', data.tanggapan!),
        ],
      ],
    );
  }

  Widget _buildIsiPengaduanCard() {
    return _card(
      title: 'Isi Pengaduan',
      icon: Icons.description_outlined,
      children: [
        Text(
          pengaduan!.isiPengaduan,
          style: const TextStyle(
            fontSize: 14,
            height: 1.7,
            color: Color(0xFF4B5563),
          ),
        ),
      ],
    );
  }

  Widget _buildLampiranCard() {
    final data = pengaduan!;

    return _card(
      title: 'Lampiran Pengaduan',
      icon: Icons.attach_file,
      children: [
        if (data.foto == null && data.dokumen == null)
          const Text(
            'Tidak ada lampiran.',
            style: TextStyle(color: Colors.grey),
          ),

        if (data.foto != null) ...[
          const Text(
            'Foto Pengaduan',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => bukaLampiran(data.foto!),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                _buildFileUri(data.foto!).toString(),
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return Container(
                    height: 180,
                    alignment: Alignment.center,
                    color: const Color(0xFFF5F5F3),
                    child: const CircularProgressIndicator(
                      color: Color(0xFFC66B32),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 150,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.broken_image_outlined,
                          size: 40,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 8),
                        Text('Preview foto tidak tersedia'),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => bukaLampiran(data.foto!),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Buka Foto di Browser'),
          ),
        ],

        if (data.dokumen != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFE8E8E5),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.picture_as_pdf_outlined,
                  size: 35,
                  color: Color(0xFFC66B32),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Dokumen Lampiran',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  onPressed: () => bukaLampiran(data.dokumen!),
                  icon: const Icon(
                    Icons.open_in_new,
                    color: Color(0xFFC66B32),
                  ),
                  tooltip: 'Buka dokumen',
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => bukaLampiran(data.dokumen!),
            icon: const Icon(Icons.visibility_outlined),
            label: const Text('Lihat Dokumen Pengaduan'),
          ),
        ],
      ],
    );
  }

  Widget _card({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE8E8E5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFC66B32)),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF292F36),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF292F36),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
