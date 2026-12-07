
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../models/informasi/information_model.dart';

class DetailInformasiScreen extends StatelessWidget {
  final InformationModel information;

  const DetailInformasiScreen({
    super.key,
    required this.information,
  });

  @override
  Widget build(BuildContext context) {
    final publishedAt = information.publishedAt;

    final formattedDate = publishedAt != null
        ? '${publishedAt.day.toString().padLeft(2, '0')}/'
            '${publishedAt.month.toString().padLeft(2, '0')}/'
            '${publishedAt.year}'
        : '-';

    return Scaffold(
      backgroundColor: AppColors.warmWhite,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(context),
            ),
            SliverToBoxAdapter(
              child: _buildContent(formattedDate),
            ),
          ],
        ),
      ),
    );
  }

  // HEADER DAN GAMBAR INFORMASI
  Widget _buildHeader(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          height: 280,
          width: double.infinity,
          child: information.image != null &&
                  information.image!.isNotEmpty
              ? Image.network(
                  information.image!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildImagePlaceholder();
                  },
                )
              : _buildImagePlaceholder(),
        ),

        // Lapisan gelap agar tombol kembali terlihat jelas.
        Container(
          height: 280,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.45),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.25),
              ],
            ),
          ),
        ),

        Positioned(
          top: 12,
          left: 16,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.navy.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(14),
            ),
            child: IconButton(
              onPressed: () {
                context.pop();
              },
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.white,
              ),
              tooltip: 'Kembali',
            ),
          ),
        ),

        Positioned(
          bottom: 18,
          left: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: AppColors.copper,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              information.category?.name ?? 'Informasi',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // KONTEN DETAIL INFORMASI
  Widget _buildContent(String formattedDate) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TANGGAL PUBLIKASI
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: AppColors.copper,
              ),
              const SizedBox(width: 8),
              Text(
                formattedDate,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // JUDUL INFORMASI
          Text(
            information.title,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 23,
              height: 1.35,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 18),

          // GARIS PEMBATAS
          Container(
            width: 55,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.copper,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          const SizedBox(height: 22),

          // ISI BERITA
          Text(
            information.content,
            textAlign: TextAlign.justify,
            style: const TextStyle(
              color: AppColors.charcoal,
              fontSize: 15,
              height: 1.8,
            ),
          ),

          const SizedBox(height: 30),

          // CATATAN SIMULASI
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.softCopper,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.copper.withValues(alpha: 0.25),
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.copperDark,
                  size: 21,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Konten ini merupakan data simulasi untuk '
                    'keperluan pengembangan aplikasi SICANTIK, '
                    'bukan pengumuman resmi.',
                    style: TextStyle(
                      color: AppColors.copperDark,
                      fontSize: 12,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // GAMBAR PENGGANTI JIKA GAMBAR GAGAL DIMUAT
  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.navy,
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          size: 65,
          color: AppColors.lightCopper,
        ),
      ),
    );
  }
}
