
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../data/informasi/dummy_informasi.dart';
import '../../models/informasi/information_model.dart';

class AdminInformasiScreen extends StatefulWidget {
  const AdminInformasiScreen({super.key});

  @override
  State<AdminInformasiScreen> createState() =>
      _AdminInformasiScreenState();
}

class _AdminInformasiScreenState
    extends State<AdminInformasiScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String _selectedStatus = 'Semua';
  String _selectedCategory = 'Semua Kategori';

  late List<InformationModel> _informationList;

  @override
  void initState() {
    super.initState();
    _informationList = dummyInformation;
    _searchController.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _searchController.removeListener(_refresh);
    _searchController.dispose();
    super.dispose();
  }

  List<InformationModel> get _filteredInformation {
    final keyword = _searchController.text.toLowerCase().trim();

    final selectedCategory = dummyCategories
        .where((item) => item.name == _selectedCategory)
        .firstOrNull;

    return _informationList.where((information) {
      final matchesSearch =
          information.title.toLowerCase().contains(keyword) ||
          (information.category?.name.toLowerCase().contains(
                keyword,
              ) ??
              false);

      final matchesStatus = _selectedStatus == 'Semua' ||
          information.status.toLowerCase() ==
              _selectedStatus.toLowerCase();

      final matchesCategory =
          _selectedCategory == 'Semua Kategori' ||
          information.categoryId == selectedCategory?.id;

      return matchesSearch && matchesStatus && matchesCategory;
    }).toList();
  }

  int get _publishedCount => _informationList
      .where((item) => item.status.toLowerCase() == 'published')
      .length;

  int get _draftCount => _informationList
      .where((item) => item.status.toLowerCase() == 'draft')
      .length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 22),
              _buildStatistics(),
              const SizedBox(height: 26),
              _buildSectionHeader(),
              const SizedBox(height: 16),
              _buildSearchField(),
              const SizedBox(height: 12),
              _buildFilters(),
              const SizedBox(height: 18),
              _buildInformationList(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded, size: 18),
          label: const Text('Kembali ke Dashboard'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.navy,
            side: const BorderSide(color: AppColors.line),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Kelola Informasi',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.charcoal,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Kelola publikasi informasi yang ditampilkan kepada masyarakat.',
          style: GoogleFonts.inter(
            fontSize: 12,
            height: 1.5,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _showInformationForm(),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tambah Informasi'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.copper,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 650;
        final cardWidth = isWide
            ? (constraints.maxWidth - 24) / 3
            : (constraints.maxWidth - 12) / 2;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _statCard(
              width: cardWidth,
              title: 'Total Informasi',
              value: _informationList.length.toString(),
              icon: Icons.article_rounded,
              color: AppColors.navy,
            ),
            _statCard(
              width: cardWidth,
              title: 'Published',
              value: _publishedCount.toString(),
              icon: Icons.check_circle_rounded,
              color: AppColors.success,
            ),
            _statCard(
              width: cardWidth,
              title: 'Draft',
              value: _draftCount.toString(),
              icon: Icons.edit_note_rounded,
              color: AppColors.copper,
            ),
          ],
        );
      },
    );
  }

  Widget _statCard({
    required double width,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Daftar Informasi',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
        ),
        Text(
          '${_filteredInformation.length} data',
          style: GoogleFonts.inter(
            fontSize: 11,
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Cari judul informasi...',
        hintStyle: GoogleFonts.inter(
          fontSize: 12,
          color: AppColors.muted,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.muted,
        ),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                onPressed: _searchController.clear,
                icon: const Icon(Icons.close_rounded),
              )
            : null,
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(
            color: AppColors.copper,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _filterDropdown(
          value: _selectedStatus,
          items: const ['Semua', 'Published', 'Draft'],
          onChanged: (value) {
            setState(() => _selectedStatus = value!);
          },
        ),
        _filterDropdown(
          value: _selectedCategory,
          items: [
            'Semua Kategori',
            ...dummyCategories.map((item) => item.name),
          ],
          onChanged: (value) {
            setState(() => _selectedCategory = value!);
          },
        ),
      ],
    );
  }

  Widget _filterDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 19,
          ),
          style: GoogleFonts.inter(
            fontSize: 11,
            color: AppColors.charcoal,
            fontWeight: FontWeight.w600,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildInformationList() {
    if (_filteredInformation.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 42,
              color: AppColors.muted,
            ),
            const SizedBox(height: 12),
            Text(
              'Informasi tidak ditemukan',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Coba gunakan kata kunci atau filter lain.',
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

    return Column(
      children: _filteredInformation.map(_informationCard).toList(),
    );
  }

  Widget _informationCard(InformationModel information) {
    final isPublished =
        information.status.toLowerCase() == 'published';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.softCopper,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.article_rounded,
                  color: AppColors.copperDark,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      information.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                        color: AppColors.charcoal,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      information.category?.name ?? 'Tanpa kategori',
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
          const SizedBox(height: 13),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isPublished
                      ? AppColors.success.withValues(alpha: 0.10)
                      : AppColors.softCopper,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isPublished ? 'Published' : 'Draft',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isPublished
                        ? AppColors.success
                        : AppColors.copperDark,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                information.publishedAt == null
                    ? '-'
                    : '${information.publishedAt!.day}/'
                        '${information.publishedAt!.month}/'
                        '${information.publishedAt!.year}',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.line, height: 1),
          const SizedBox(height: 9),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 4,
            runSpacing: 4,
            children: [
              Text(
                'ID: ${information.id}',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: AppColors.muted,
                ),
              ),
              TextButton.icon(
                onPressed: () => _showInformationForm(
                  information: information,
                ),
                icon: const Icon(Icons.edit_outlined, size: 15),
                label: const Text('Edit'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.copperDark,
                  textStyle: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Hapus informasi',
                visualDensity: VisualDensity.compact,
                onPressed: () => _confirmDelete(information),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showInformationForm({
    InformationModel? information,
  }) async {
    final nextId = _informationList.isEmpty
        ? 1
        : _informationList
                .map((item) => item.id)
                .reduce((a, b) => a > b ? a : b) +
            1;

    final result = await showDialog<InformationModel>(
      context: context,
      builder: (dialogContext) {
        return _InformationFormDialog(
          information: information,
          nextId: nextId,
        );
      },
    );

    if (!mounted || result == null) return;

    setState(() {
      if (information != null) {
        final index = _informationList.indexWhere(
          (item) => item.id == information.id,
        );

        if (index != -1) {
          _informationList[index] = result;
        }
      } else {
        _informationList.insert(0, result);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          information != null
              ? 'Informasi berhasil diperbarui.'
              : 'Informasi berhasil ditambahkan.',
        ),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _confirmDelete(InformationModel information) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Informasi'),
          content: Text(
            'Apakah kamu yakin ingin menghapus '
            '"${information.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: AppColors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    setState(() {
      _informationList.removeWhere(
        (item) => item.id == information.id,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Informasi berhasil dihapus.'),
        backgroundColor: AppColors.success,
      ),
    );
  }
}

class _InformationFormDialog extends StatefulWidget {
  final InformationModel? information;
  final int nextId;

  const _InformationFormDialog({
    required this.information,
    required this.nextId,
  });

  @override
  State<_InformationFormDialog> createState() =>
      _InformationFormDialogState();
}

class _InformationFormDialogState
    extends State<_InformationFormDialog> {
  late final TextEditingController titleController;
  late final TextEditingController excerptController;
  late final TextEditingController contentController;
  late final TextEditingController imageController;

  final formKey = GlobalKey<FormState>();

  late int? selectedCategoryId;
  late String selectedStatus;

  bool get isEditing => widget.information != null;

  @override
  void initState() {
    super.initState();

    final information = widget.information;

    titleController = TextEditingController(
      text: information?.title ?? '',
    );
    excerptController = TextEditingController(
      text: information?.excerpt ?? '',
    );
    contentController = TextEditingController(
      text: information?.content ?? '',
    );
    imageController = TextEditingController(
      text: information?.image ?? '',
    );

    selectedCategoryId =
        information?.categoryId ?? dummyCategories.first.id;
    selectedStatus = information?.status ?? 'draft';
  }

  @override
  void dispose() {
    titleController.dispose();
    excerptController.dispose();
    contentController.dispose();
    imageController.dispose();
    super.dispose();
  }

  void _saveInformation() {
    if (!formKey.currentState!.validate()) return;

    final category = dummyCategories.firstWhere(
      (item) => item.id == selectedCategoryId,
    );

    final information = widget.information;

    final newInformation = InformationModel(
      id: information?.id ?? widget.nextId,
      categoryId: category.id,
      title: titleController.text.trim(),
      slug: titleController.text
          .toLowerCase()
          .trim()
          .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
          .replaceAll(RegExp(r'\s+'), '-'),
      excerpt: excerptController.text.trim().isEmpty
          ? null
          : excerptController.text.trim(),
      content: contentController.text.trim(),
      image: imageController.text.trim().isEmpty
          ? null
          : imageController.text.trim(),
      publishedAt: selectedStatus == 'published'
          ? (information?.publishedAt ?? DateTime.now())
          : null,
      status: selectedStatus,
      category: category,
    );

    Navigator.of(context).pop(newInformation);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      title: Text(
        isEditing ? 'Edit Informasi' : 'Tambah Informasi',
        style: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w800,
          color: AppColors.navy,
          fontSize: 18,
        ),
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _formLabel('Judul Informasi'),
                TextFormField(
                  controller: titleController,
                  decoration: _inputDecoration(
                    'Masukkan judul informasi',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                _formLabel('Kategori'),
                DropdownButtonFormField<int>(
                  initialValue: selectedCategoryId,
                  decoration: _inputDecoration('Pilih kategori'),
                  items: dummyCategories.map((category) {
                    return DropdownMenuItem<int>(
                      value: category.id,
                      child: Text(category.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCategoryId = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Kategori wajib dipilih';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                _formLabel('Ringkasan'),
                TextFormField(
                  controller: excerptController,
                  maxLines: 2,
                  decoration: _inputDecoration(
                    'Masukkan ringkasan informasi',
                  ),
                ),
                const SizedBox(height: 14),
                _formLabel('Isi Informasi'),
                TextFormField(
                  controller: contentController,
                  maxLines: 5,
                  decoration: _inputDecoration(
                    'Tuliskan isi informasi secara lengkap',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Isi informasi wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                _formLabel('URL Gambar (opsional)'),
                TextFormField(
                  controller: imageController,
                  decoration: _inputDecoration(
                    'https://contoh.com/gambar.jpg',
                  ),
                ),
                const SizedBox(height: 14),
                _formLabel('Status Publikasi'),
                DropdownButtonFormField<String>(
                  initialValue: selectedStatus,
                  decoration: _inputDecoration('Pilih status'),
                  items: const [
                    DropdownMenuItem(
                      value: 'draft',
                      child: Text('Draft'),
                    ),
                    DropdownMenuItem(
                      value: 'published',
                      child: Text('Published'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedStatus = value ?? 'draft';
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton.icon(
          onPressed: _saveInformation,
          icon: const Icon(Icons.save_rounded, size: 18),
          label: Text(
            isEditing ? 'Simpan Perubahan' : 'Simpan',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.copper,
            foregroundColor: AppColors.white,
          ),
        ),
      ],
    );
  }

  Widget _formLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.charcoal,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(
        fontSize: 12,
        color: AppColors.muted,
      ),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: AppColors.copper),
      ),
    );
  }
}
