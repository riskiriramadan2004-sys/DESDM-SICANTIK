
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../models/informasi/information_model.dart';
import '../../data/informasi/dummy_informasi.dart';
import 'widgets/informasi_card.dart';
import 'widgets/informasi_category_chip.dart';

class InformasiScreen extends StatefulWidget {
  const InformasiScreen({super.key});

  @override
  State<InformasiScreen> createState() => _InformasiScreenState();
}

class _InformasiScreenState extends State<InformasiScreen> {
  String selectedCategory = 'Semua';

  final TextEditingController searchController =
      TextEditingController();

  String searchQuery = '';

  late final List<InformationModel> informationList;
  late final List<String> categories;

  @override
  void initState() {
    super.initState();

    // Mengambil data dummy lokal dari Flutter.
    informationList = dummyInformation;

    // Mengambil kategori dari data dummy.
    categories = [
      'Semua',
      ...dummyCategories.map((category) => category.name),
    ];

    // Memperbarui hasil pencarian ketika pengguna mengetik.
    searchController.addListener(() {
      setState(() {
        searchQuery = searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // FILTER INFORMASI BERDASARKAN KATEGORI DAN PENCARIAN
  List<InformationModel> get filteredInformation {
    return informationList.where((information) {
      // Filter kategori.
      final matchesCategory = selectedCategory == 'Semua' ||
          information.category?.name == selectedCategory;

      // Data yang akan diperiksa oleh pencarian.
      final title = information.title.toLowerCase();
      final category =
          (information.category?.name ?? '').toLowerCase();
      final excerpt = (information.excerpt ?? '').toLowerCase();
      final content = information.content.toLowerCase();

      // Filter pencarian.
      final matchesSearch = searchQuery.isEmpty ||
          title.contains(searchQuery) ||
          category.contains(searchQuery) ||
          excerpt.contains(searchQuery) ||
          content.contains(searchQuery);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  // MENGHAPUS KATA PENCARIAN
  void clearSearch() {
    searchController.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmWhite,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          color: AppColors.copper,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _buildHeader(),
              ),

              // KOLOM PENCARIAN
              SliverToBoxAdapter(
                child: _buildSearchField(),
              ),

              // KATEGORI INFORMASI
              SliverToBoxAdapter(
                child: _buildCategories(),
              ),

              // JUDUL DAFTAR INFORMASI
              SliverToBoxAdapter(
                child: _buildSectionTitle(),
              ),

              // DAFTAR INFORMASI
              _buildInformationList(),

              const SliverToBoxAdapter(
                child: SizedBox(height: 24),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // HEADER INFORMASI
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
      decoration: const BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tombol kembali ke beranda.
          IconButton(
            onPressed: () {
              context.go('/home');
            },
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.white,
              size: 25,
            ),
            tooltip: 'Kembali ke Beranda',
            padding: EdgeInsets.zero,
            alignment: Alignment.centerLeft,
          ),

          const SizedBox(height: 8),

          const Text(
            'INFORMASI ESDM',
            style: TextStyle(
              color: AppColors.lightCopper,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Informasi Terkini\nuntuk Masyarakat',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 26,
              height: 1.3,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Temukan berita, pengumuman, dan informasi '
            'terbaru seputar sektor energi dan sumber daya mineral.',
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.8),
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // KOLOM PENCARIAN INFORMASI
  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.navy.withValues(alpha: 0.10),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: searchController,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Cari berita atau informasi...',
            hintStyle: const TextStyle(
              color: AppColors.muted,
              fontSize: 13,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppColors.copper,
              size: 23,
            ),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    onPressed: clearSearch,
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.muted,
                    ),
                    tooltip: 'Hapus pencarian',
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          style: const TextStyle(
            color: AppColors.charcoal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  // KATEGORI INFORMASI
  Widget _buildCategories() {
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: SizedBox(
        height: 42,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];

            return InformasiCategoryChip(
              label: category,
              isSelected: selectedCategory == category,
              onTap: () {
                setState(() {
                  selectedCategory = category;
                });
              },
            );
          },
        ),
      ),
    );
  }

  // JUDUL DAFTAR INFORMASI
  Widget _buildSectionTitle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              searchQuery.isNotEmpty
                  ? 'Hasil Pencarian'
                  : 'Informasi Terbaru',
              style: const TextStyle(
                color: AppColors.charcoal,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '${filteredInformation.length} Informasi',
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // DAFTAR INFORMASI
  Widget _buildInformationList() {
    if (filteredInformation.isEmpty) {
      final isSearching = searchQuery.isNotEmpty;

      return SliverFillRemaining(
        hasScrollBody: false,
        child: _buildMessage(
          icon: isSearching
              ? Icons.search_off_rounded
              : Icons.article_outlined,
          title: isSearching
              ? 'Informasi Tidak Ditemukan'
              : 'Belum Ada Informasi',
          description: isSearching
              ? 'Maaf, informasi yang kamu cari tidak ditemukan. '
                  'Coba gunakan kata kunci lainnya.'
              : 'Informasi terbaru akan ditampilkan di sini.',
          showClearButton: isSearching,
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final information = filteredInformation[index];

            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: InformasiCard(
                title: information.title,
                category: information.category?.name ?? 'Informasi',
                description:
                    information.excerpt ?? information.content,
                date: information.publishedAt != null
                    ? '${information.publishedAt!.day.toString().padLeft(2, '0')}/'
                        '${information.publishedAt!.month.toString().padLeft(2, '0')}/'
                        '${information.publishedAt!.year}'
                    : '-',
                imageUrl: information.image,
                onTap: () {
                  context.push(
                    '/informasi/detail',
                    extra: information,
                  );
                },
              ),
            );
          },
          childCount: filteredInformation.length,
        ),
      ),
    );
  }

  // PESAN JIKA DATA KOSONG
  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String description,
    bool showClearButton = false,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 55,
              color: AppColors.muted.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.charcoal,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),

            if (showClearButton) ...[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: clearSearch,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Hapus Pencarian'),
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
            ],
          ],
        ),
      ),
    );
  }
}
