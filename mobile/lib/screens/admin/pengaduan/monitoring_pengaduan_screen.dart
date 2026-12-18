
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../models/pengaduan/pengaduan_model.dart';
import '../../../services/pengaduan/pengaduan_api_service.dart';

class MonitoringPengaduanScreen extends StatefulWidget {
  const MonitoringPengaduanScreen({super.key});

  @override
  State<MonitoringPengaduanScreen> createState() =>
      _MonitoringPengaduanScreenState();
}

class _MonitoringPengaduanScreenState
    extends State<MonitoringPengaduanScreen> {
  final nomorController = TextEditingController();
  final kategoriController = TextEditingController();

  List<PengaduanModel> dataPengaduan = [];

  bool isLoading = false;
  String? errorMessage;
  int? deletingId;

  String status = '';
  DateTime? tanggalMulai;
  DateTime? tanggalAkhir;

  @override
  void initState() {
    super.initState();
    muatData();
  }

  @override
  void dispose() {
    nomorController.dispose();
    kategoriController.dispose();
    super.dispose();
  }

  Future<void> muatData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result =
          await PengaduanApiService.monitoringPengaduan(
        nomorPengaduan: nomorController.text.trim(),
        kategori: kategoriController.text.trim(),
        status: status,
        tanggalMulai: tanggalMulai,
        tanggalAkhir: tanggalAkhir,
      );

      if (!mounted) return;

      setState(() {
        dataPengaduan = result;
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

  Future<void> pilihTanggal(bool mulai) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: mulai
          ? tanggalMulai ?? DateTime.now()
          : tanggalAkhir ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked == null) return;

    setState(() {
      if (mulai) {
        tanggalMulai = picked;
      } else {
        tanggalAkhir = picked;
      }
    });
  }

  String formatTanggal(DateTime? date) {
    if (date == null) return 'Pilih tanggal';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Color warnaStatus(String value) {
    switch (value.toLowerCase()) {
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

  void resetFilter() {
    nomorController.clear();
    kategoriController.clear();

    setState(() {
      status = '';
      tanggalMulai = null;
      tanggalAkhir = null;
    });

    muatData();
  }

  void bukaDetail(PengaduanModel data) {
    if (data.id == null) return;

    context.push('/admin/pengaduan/detail/${data.id}');
  }

  // Konfirmasi dan proses penghapusan pengaduan.
  Future<void> hapusPengaduan(PengaduanModel data) async {
    if (data.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID pengaduan tidak ditemukan.'),
        ),
      );
      return;
    }

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Hapus Pengaduan?',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF292F36),
          ),
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus pengaduan '
          '${data.nomorPengaduan}?\n\n'
          'Data yang sudah dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            icon: const Icon(Icons.delete_outline),
            label: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    setState(() {
      deletingId = data.id;
    });

    try {
      await PengaduanApiService.deletePengaduan(
        id: data.id!,
      );

      if (!mounted) return;

      setState(() {
        dataPengaduan.removeWhere(
          (item) => item.id == data.id,
        );
        deletingId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengaduan berhasil dihapus.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        deletingId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus pengaduan: $e'),
          backgroundColor: Colors.red,
        ),
      );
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
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Monitoring Pengaduan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: isLoading ? null : muatData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildFilterCard(),
          const SizedBox(height: 22),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Hasil Monitoring',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF292F36),
                  ),
                ),
              ),
              Text(
                '${dataPengaduan.length} data',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(35),
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFC66B32),
                ),
              ),
            )
          else if (errorMessage != null)
            _buildError()
          else if (dataPengaduan.isEmpty)
            _buildEmpty()
          else
            ...dataPengaduan.map(_buildItem),
        ],
      ),
    );
  }

  Widget _buildFilterCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFE8E8E5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter Pengaduan',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF292F36),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: nomorController,
            decoration: InputDecoration(
              labelText: 'Nomor Pengaduan',
              hintText: 'Masukkan nomor pengaduan',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: kategoriController,
            decoration: InputDecoration(
              labelText: 'Kategori',
              hintText: 'Masukkan kategori pengaduan',
              prefixIcon: const Icon(Icons.category_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: status,
            decoration: InputDecoration(
              labelText: 'Status Pengaduan',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: '',
                child: Text('Semua Status'),
              ),
              DropdownMenuItem(
                value: 'Baru',
                child: Text('Baru'),
              ),
              DropdownMenuItem(
                value: 'Diproses',
                child: Text('Diproses'),
              ),
              DropdownMenuItem(
                value: 'Selesai',
                child: Text('Selesai'),
              ),
            ],
            onChanged: (value) {
              setState(() {
                status = value ?? '';
              });
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Rentang Tanggal',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF292F36),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => pilihTanggal(true),
                  icon: const Icon(
                    Icons.calendar_today,
                    size: 15,
                  ),
                  label: Text(
                    formatTanggal(tanggalMulai),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => pilihTanggal(false),
                  icon: const Icon(
                    Icons.calendar_today,
                    size: 15,
                  ),
                  label: Text(
                    formatTanggal(tanggalAkhir),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : muatData,
                  icon: const Icon(Icons.search),
                  label: const Text('Terapkan Filter'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC66B32),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: resetFilter,
                child: const Text('Reset'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItem(PengaduanModel data) {
    final color = warnaStatus(data.status);
    final sedangDihapus = deletingId == data.id;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(
          color: Color(0xFFE8E8E5),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        title: Text(
          data.nomorPengaduan ?? '-',
          style: const TextStyle(
            color: Color(0xFFC66B32),
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.judul,
                style: const TextStyle(
                  color: Color(0xFF292F36),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 5),
              Text('${data.namaLengkap} • ${data.kategori}'),
              const SizedBox(height: 8),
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
                  data.status,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Hapus pengaduan',
              onPressed: sedangDihapus
                  ? null
                  : () => hapusPengaduan(data),
              icon: sedangDihapus
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.red,
                      ),
                    )
                  : const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 15,
              color: Color(0xFFC66B32),
            ),
          ],
        ),
        onTap: () => bukaDetail(data),
      ),
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            size: 45,
            color: Colors.red,
          ),
          const SizedBox(height: 10),
          Text(
            errorMessage!,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: muatData,
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return const Padding(
      padding: EdgeInsets.all(35),
      child: Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 50,
            color: Colors.grey,
          ),
          SizedBox(height: 10),
          Text(
            'Tidak ada data pengaduan yang sesuai.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
