
import 'package:flutter/material.dart';
import '../../../models/layanan/layanan_model.dart';
import '../../../services/layanan/layanan_api_service.dart';

class TambahLayananScreen extends StatefulWidget {
  const TambahLayananScreen({super.key});

  @override
  State<TambahLayananScreen> createState() => _TambahLayananScreenState();
}

class _TambahLayananScreenState extends State<TambahLayananScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomorController = TextEditingController();
  final _namaController = TextEditingController();
  final _deskripsiController = TextEditingController();

  List<BidangLayananModel> _bidang = [];
  int? _bidangTerpilih;
  bool _status = true;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadBidang();
  }

  Future<void> _loadBidang() async {
    try {
      final data = await LayananApiService.getBidangLayanan();
      if (!mounted) return;

      setState(() {
        _bidang = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat bidang layanan: $e')),
      );
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_bidangTerpilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih bidang layanan terlebih dahulu.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await LayananApiService.tambahMasterLayanan(
        bidangLayananId: _bidangTerpilih!,
        nomorLayanan: _nomorController.text.trim(),
        nama: _namaController.text.trim(),
        deskripsi: _deskripsiController.text.trim(),
        status: _status,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Layanan berhasil ditambahkan.')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menambahkan layanan: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _nomorController.dispose();
    _namaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Layanan'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: _bidangTerpilih,
                    decoration: const InputDecoration(
                      labelText: 'Bidang Layanan',
                      border: OutlineInputBorder(),
                    ),
                    items: _bidang
                        .where((item) => item.id != null)
                        .map((item) => DropdownMenuItem<int>(
                              value: item.id!,
                              child: Text(item.nama ?? '-'),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() => _bidangTerpilih = value);
                    },
                    validator: (value) =>
                        value == null ? 'Pilih bidang layanan' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nomorController,
                    decoration: const InputDecoration(
                      labelText: 'Nomor Layanan',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nomor layanan wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _namaController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Layanan',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nama layanan wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _deskripsiController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Status Aktif'),
                    value: _status,
                    onChanged: (value) {
                      setState(() => _status = value);
                    },
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _saving ? null : _simpan,
                    child: _saving
                        ? const CircularProgressIndicator()
                        : const Text('Simpan Layanan'),
                  ),
                ],
              ),
            ),
    );
  }
}
