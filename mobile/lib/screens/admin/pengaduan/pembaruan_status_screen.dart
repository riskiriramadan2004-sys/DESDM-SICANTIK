import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../models/pengaduan/pengaduan_model.dart';
import '../../../services/pengaduan/pengaduan_api_service.dart';

class PembaruanStatusScreen extends StatefulWidget {
  final int pengaduanId;

  const PembaruanStatusScreen({
    super.key,
    required this.pengaduanId,
  });

  @override
  State<PembaruanStatusScreen> createState() =>
      _PembaruanStatusScreenState();
}

class _PembaruanStatusScreenState
    extends State<PembaruanStatusScreen> {
  final TextEditingController _tanggapanController =
      TextEditingController();

  final List<String> _pilihanStatus = [
    'Baru',
    'Diproses',
    'Selesai',
  ];

  String _status = 'Baru';
  PengaduanModel? _pengaduan;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _muatDetailPengaduan();
  }

  @override
  void dispose() {
    _tanggapanController.dispose();
    super.dispose();
  }

  Future<void> _muatDetailPengaduan() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result =
          await PengaduanApiService.getDetailPengaduan(
        widget.pengaduanId,
      );

      if (!mounted) return;

      setState(() {
        _pengaduan = result;
        _status = _pilihanStatus.contains(result.status)
            ? result.status
            : 'Baru';
        _tanggapanController.text = result.tanggapan ?? '';
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat pengaduan: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _simpanPembaruan() async {
    if (_pengaduan == null) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await PengaduanApiService.updatePengaduan(
        id: widget.pengaduanId,
        status: _status,
        tanggapan: _tanggapanController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pembaruan status berhasil disimpan.'),
          backgroundColor: Color(0xFF26734D),
        ),
      );

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan pembaruan: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Color _warnaStatus(String status) {
    switch (status) {
      case 'Baru':
        return const Color(0xFFB7791F);
      case 'Diproses':
        return const Color(0xFF315B85);
      case 'Selesai':
        return const Color(0xFF26734D);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Widget _label(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        teks,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF343A40),
        ),
      ),
    );
  }

  Widget _informasiPengaduan({
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: const Color(0xFF858585),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value.isEmpty ? '-' : value,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF292D32),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF202A32),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Pembaruan Status',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFB8794A),
              ),
            )
          : _pengaduan == null
              ? _buildGagalMemuat()
              : _buildKonten(),
    );
  }

  Widget _buildGagalMemuat() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            Text(
              'Data pengaduan tidak dapat dimuat.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF343A40),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _muatDetailPengaduan,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKonten() {
    final data = _pengaduan!;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kelola Pengaduan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF202A32),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Perbarui status dan berikan tanggapan '
                  'terhadap pengaduan masyarakat.',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    height: 1.5,
                    color: const Color(0xFF777777),
                  ),
                ),
                const SizedBox(height: 22),

                // INFORMASI PENGADUAN
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE8E5E1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.description_outlined,
                            color: Color(0xFFB8794A),
                          ),
                          const SizedBox(width: 9),
                          Text(
                            'Informasi Pengaduan',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF202A32),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _informasiPengaduan(
                        label: 'Nomor Pengaduan',
                        value: data.nomorPengaduan ?? '-',
                      ),
                      _informasiPengaduan(
                        label: 'Nama Pelapor',
                        value: data.namaLengkap,
                      ),
                      _informasiPengaduan(
                        label: 'Judul Pengaduan',
                        value: data.judul,
                      ),
                      _informasiPengaduan(
                        label: 'Kategori',
                        value: data.kategori,
                      ),
                      Row(
                        children: [
                          Text(
                            'Status Saat Ini',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: const Color(0xFF858585),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _warnaStatus(data.status)
                                  .withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              data.status,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _warnaStatus(data.status),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // FORM PEMBARUAN STATUS
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE8E5E1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.edit_note,
                            color: Color(0xFFB8794A),
                          ),
                          const SizedBox(width: 9),
                          Text(
                            'Form Pembaruan Status',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF202A32),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _label('Status Pengaduan'),
                      DropdownButtonFormField<String>(
                        initialValue: _status,
                        isExpanded: true,
                        decoration: InputDecoration(
                          hintText: 'Pilih status pengaduan',
                          filled: true,
                          fillColor: const Color(0xFFFAFAF9),
                          contentPadding:
                              const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFE1DED9),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFE1DED9),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFB8794A),
                              width: 1.5,
                            ),
                          ),
                        ),
                        items: _pilihanStatus.map((status) {
                          return DropdownMenuItem<String>(
                            value: status,
                            child: Text(
                              status,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: const Color(0xFF343A40),
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: _isSaving
                            ? null
                            : (value) {
                                if (value == null) return;
                                setState(() {
                                  _status = value;
                                });
                              },
                      ),
                      const SizedBox(height: 22),
                      _label('Tanggapan Admin'),
                      TextField(
                        controller: _tanggapanController,
                        enabled: !_isSaving,
                        minLines: 5,
                        maxLines: 8,
                        textCapitalization:
                            TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText:
                              'Tuliskan tanggapan atau informasi '
                              'tindak lanjut untuk pelapor...',
                          hintStyle: GoogleFonts.inter(
                            fontSize: 13,
                            color: const Color(0xFFAAAAAA),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFFAFAF9),
                          contentPadding: const EdgeInsets.all(14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFE1DED9),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFE1DED9),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFB8794A),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Tanggapan ini akan disimpan bersama '
                        'pembaruan status pengaduan.',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: const Color(0xFF888888),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _isSaving
                              ? null
                              : _simpanPembaruan,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 17,
                                  height: 17,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_outlined),
                          label: Text(
                            _isSaving
                                ? 'Menyimpan...'
                                : 'Simpan Pembaruan',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFFB8794A),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                const Color(0xFFB8794A)
                                    .withValues(alpha: 0.6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}