
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import 'detail_layanan_screen.dart';

class DaftarLayananScreen extends StatefulWidget {
  const DaftarLayananScreen({super.key});

  @override
  State<DaftarLayananScreen> createState() =>
      _DaftarLayananScreenState();
}

class _DaftarLayananScreenState
    extends State<DaftarLayananScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  List<dynamic> _layanan = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedBidang = 'Semua';

  List<String> get _daftarBidang {
    final bidang = _layanan
        .map((item) =>
            item['bidang_layanan']?['nama']?.toString())
        .where((nama) => nama != null && nama.isNotEmpty)
        .cast<String>()
        .toSet()
        .toList();

    return ['Semua', ...bidang];
  }

  List<dynamic> get _filteredLayanan {
    final keyword = _searchController.text.toLowerCase();

    return _layanan.where((item) {
      final nama =
          (item['nama'] ?? '').toString().toLowerCase();

      final nomor =
          (item['nomor_layanan'] ?? '').toString().toLowerCase();

      final bidang =
          (item['bidang_layanan']?['nama'] ?? '')
              .toString();

      final cocokPencarian =
          nama.contains(keyword) || nomor.contains(keyword);

      final cocokBidang = _selectedBidang == 'Semua' ||
          bidang == _selectedBidang;

      return cocokPencarian && cocokBidang;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadLayanan();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLayanan() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await ApiService.getDaftarLayanan();

    if (!mounted) return;

    setState(() {
      _isLoading = false;

      if (result['success'] == true) {
        _layanan = result['data'] ?? [];
      } else {
        _errorMessage = result['message'];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.copper,
                onRefresh: _loadLayanan,
                child: _buildContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 25),
      decoration: const BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.miscellaneous_services_rounded,
                  color: AppColors.white,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SICANTIK',
                      style: GoogleFonts.poppins(
                        color: AppColors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      'Layanan Masyarakat',
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Text(
            'Layanan ESDM',
            style: GoogleFonts.poppins(
              color: AppColors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Temukan layanan yang Anda butuhkan '
            'dengan mudah dan praktis.',
            style: GoogleFonts.poppins(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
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
        padding: const EdgeInsets.all(25),
        children: [
          const SizedBox(height: 100),
          const Icon(
            Icons.cloud_off_rounded,
            color: AppColors.muted,
            size: 55,
          ),
          const SizedBox(height: 15),
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 15),
          Center(
            child: ElevatedButton(
              onPressed: _loadLayanan,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.copper,
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba Lagi'),
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
      children: [
        _buildSearch(),
        const SizedBox(height: 22),
        _buildSectionTitle(),
        const SizedBox(height: 13),
        _buildFilter(),
        const SizedBox(height: 20),
        if (_filteredLayanan.isEmpty)
          _buildEmptyState()
        else
          ..._filteredLayanan.map(_buildLayananCard),
      ],
    );
  }

  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      style: GoogleFonts.poppins(fontSize: 12),
      decoration: InputDecoration(
        hintText: 'Cari nama atau nomor layanan...',
        hintStyle: GoogleFonts.poppins(
          fontSize: 11,
          color: AppColors.muted,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.copper,
        ),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.copper),
        ),
      ),
    );
  }

  Widget _buildSectionTitle() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Daftar Layanan',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Text(
          '${_filteredLayanan.length} Layanan',
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: AppColors.copperDark,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _daftarBidang.map((bidang) {
          final selected = _selectedBidang == bidang;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                bidang,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? AppColors.white
                      : AppColors.textSecondary,
                ),
              ),
              selected: selected,
              selectedColor: AppColors.navy,
              backgroundColor: AppColors.white,
              side: BorderSide(
                color: selected
                    ? AppColors.navy
                    : AppColors.line,
              ),
              onSelected: (_) {
                setState(() {
                  _selectedBidang = bidang;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLayananCard(dynamic item) {
    final nama = item['nama']?.toString() ?? 'Layanan';
    final nomor =
        item['nomor_layanan']?.toString() ?? '-';
    final deskripsi =
        item['deskripsi']?.toString() ??
        'Informasi layanan belum tersedia.';
    final bidang =
        item['bidang_layanan']?['nama']?.toString() ??
        'Umum';

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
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
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.softCopper,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: AppColors.copperDark,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nomor,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColors.copperDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      nama,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: AppColors.soft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              bidang,
              style: GoogleFonts.poppins(
                fontSize: 9,
                color: AppColors.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            deskripsi,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 11,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
            
          const SizedBox(height: 14),
          const Divider(color: AppColors.line),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailLayananScreen(
                      layanan: Map<String, dynamic>.from(item),
                    ),
                  ),
                );
              },
              icon: const Icon(
                Icons.arrow_forward_rounded,
                size: 16,
              ),
              label: Text(
                'Lihat Detail',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.copperDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 55),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 50,
            color: AppColors.muted,
          ),
          const SizedBox(height: 12),
          Text(
            'Layanan tidak ditemukan',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Coba gunakan kata kunci atau bidang lain.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
