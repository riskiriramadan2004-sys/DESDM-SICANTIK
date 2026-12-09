
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../models/layanan/pengajuan_layanan_model.dart';
import '../../../services/layanan/layanan_api_service.dart';
import 'package:go_router/go_router.dart';

class MonitoringLayananScreen extends StatefulWidget {
  const MonitoringLayananScreen({super.key});

  @override
  State<MonitoringLayananScreen> createState() =>
      _MonitoringLayananScreenState();
}

class _MonitoringLayananScreenState
    extends State<MonitoringLayananScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  List<PengajuanLayananModel> _dataPengajuan = [];

  bool _isLoading = true;
  String? _errorMessage;
  String _selectedStatus = '';

  final List<String> _statusOptions = [
    '',
    'Menunggu Verifikasi',
    'Diverifikasi',
    'Disetujui',
    'Ditolak',
  ];

  @override
  void initState() {
    super.initState();
    _loadMonitoring();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

Future<void> _loadMonitoring() async {
  setState(() {
    _isLoading = true;
    _errorMessage = null;
  });

  try {
    final result = await LayananApiService.monitoringLayanan(
      nomorPengajuan: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
      status: _selectedStatus.isEmpty
          ? null
          : _selectedStatus,
    );

    if (!mounted) return;

    setState(() {
      _dataPengajuan = result;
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


Widget _buildFilter() {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Filter Pengajuan',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Cari nomor pengajuan...',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onSubmitted: (_) => _loadMonitoring(),
        ),

        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          initialValue: _selectedStatus,
          decoration: InputDecoration(
            labelText: 'Status Pengajuan',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          items: _statusOptions.map((status) {
            return DropdownMenuItem<String>(
              value: status,
              child: Text(
                status.isEmpty ? 'Semua Status' : status,
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedStatus = value ?? '';
            });
            _loadMonitoring();
          },
        ),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _loadMonitoring,
            icon: const Icon(Icons.filter_list),
            label: const Text('Terapkan Filter'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.navy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildItem(PengajuanLayananModel data) {
  return Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                data.nomorPengajuan ?? '-',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
            ),
            _buildStatus(data.status ?? '-'),
          ],
        ),
        const SizedBox(height: 12),

        _buildInfo(
          Icons.miscellaneous_services,
          'Layanan',
          data.layanan?.nama ?? '-',
        ),
        _buildInfo(
          Icons.person_outline,
          'Pemohon',
          data.namaLengkap ?? '-',
        ),
        _buildInfo(
          Icons.phone_outlined,
          'Nomor HP',
          data.nomorHp ?? '-',
        ),
        _buildInfo(
          Icons.calendar_today_outlined,
          'Tanggal Pengajuan',
          data.createdAt ?? '-',
        ),

        const SizedBox(height: 12),

        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton.icon(
            onPressed: () {
              context.push(
                '/admin/layanan/detail/${data.id}',
              );
            },
            icon: const Icon(Icons.visibility_outlined),
            label: const Text('Lihat Detail'),
          ),
        ),
      ],
    ),
  );
}

Widget _buildStatus(String status) {
  Color warna;

  switch (status) {
    case 'Disetujui':
      warna = Colors.green;
      break;
    case 'Ditolak':
      warna = Colors.red;
      break;
    case 'Diverifikasi':
      warna = Colors.blue;
      break;
    default:
      warna = Colors.orange;
  }

  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 6,
    ),
    decoration: BoxDecoration(
      color: warna.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      status,
      style: GoogleFonts.poppins(
        color: warna,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

Widget _buildInfo(IconData icon, String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: AppColors.navy,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(
          'Monitoring Layanan',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.navy,
        elevation: 0,
      ),
body: RefreshIndicator(
  onRefresh: _loadMonitoring,
  child: ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _buildFilter(),
      const SizedBox(height: 16),

      if (_isLoading)
        const Center(
          child: CircularProgressIndicator(),
        )
      else if (_errorMessage != null)
        Center(
          child: Text(_errorMessage!),
        )
      else if (_dataPengajuan.isEmpty)
        const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Belum ada data pengajuan layanan.'),
          ),
        )
      else
        ..._dataPengajuan.map(
          (data) => _buildItem(data),
        ),
    ],
  ),
),
    );
  }
}
