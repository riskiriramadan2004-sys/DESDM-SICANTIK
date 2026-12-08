
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

import '../../core/services/api_service.dart';
import '../../models/pengaduan/pengaduan_model.dart';

class PengaduanApiService {
  static String get _baseUrl => ApiService.baseUrl;

  static Future<Map<String, String>> _headers() async {
    final token = await ApiService.getToken();

    return {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Mengirim pengaduan masyarakat beserta foto dan dokumen.
  static Future<Map<String, dynamic>> kirimPengaduan({
    required String namaLengkap,
    required String nomorHp,
    required String kategori,
    required String judul,
    required String isiPengaduan,
    PlatformFile? foto,
    PlatformFile? dokumen,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/pengaduan'),
    );

    request.headers.addAll(await _headers());

    request.fields.addAll({
      'nama_lengkap': namaLengkap,
      'nomor_hp': nomorHp,
      'kategori': kategori,
      'judul': judul,
      'isi_pengaduan': isiPengaduan,
    });

    if (foto != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'foto',
          await foto.readAsBytes(),
          filename: foto.name,
        ),
      );
    }

    if (dokumen != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'dokumen',
          await dokumen.readAsBytes(),
          filename: dokumen.name,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final result = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return Map<String, dynamic>.from(result);
    }

    throw Exception(
      result['message'] ?? 'Gagal mengirim pengaduan.',
    );
  }

  // Mengecek status pengaduan masyarakat.
  static Future<PengaduanModel> cekStatus({
    required String nomorPengaduan,
    required String nomorHp,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/pengaduan/cek-status'),
      headers: {
        ...await _headers(),
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'nomor_pengaduan': nomorPengaduan,
        'nomor_hp': nomorHp,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return PengaduanModel.fromJson(
        Map<String, dynamic>.from(result['data']),
      );
    }

    throw Exception(
      result['message'] ?? 'Pengaduan tidak ditemukan.',
    );
  }

  // Mengambil daftar pengaduan admin.
  static Future<List<PengaduanModel>> getDaftarPengaduan() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/admin/pengaduan'),
      headers: await _headers(),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final data = result['data']['data'] as List;

      return data
          .map(
            (item) => PengaduanModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil daftar pengaduan.',
    );
  }

  // Mengambil detail satu pengaduan berdasarkan ID.
  static Future<PengaduanModel> getDetailPengaduan(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/admin/pengaduan/$id'),
      headers: await _headers(),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return PengaduanModel.fromJson(
        Map<String, dynamic>.from(result['data']),
      );
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil detail pengaduan.',
    );
  }

  // Memperbarui status dan tanggapan admin.
  static Future<PengaduanModel> updatePengaduan({
    required int id,
    required String status,
    String? tanggapan,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/admin/pengaduan/$id'),
      headers: {
        ...await _headers(),
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'status': status,
        'tanggapan': tanggapan,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return PengaduanModel.fromJson(
        Map<String, dynamic>.from(result['data']),
      );
    }

    throw Exception(
      result['message'] ?? 'Gagal memperbarui pengaduan.',
    );
  }

  // Menghapus pengaduan dari halaman Monitoring.
  static Future<void> deletePengaduan({
    required int id,
  }) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/admin/pengaduan/$id'),
      headers: await _headers(),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return;
    }

    throw Exception(
      result['message'] ?? 'Gagal menghapus pengaduan.',
    );
  }

  // Monitoring pengaduan dengan filter.
  static Future<List<PengaduanModel>> monitoringPengaduan({
    String? nomorPengaduan,
    String? kategori,
    String? status,
    DateTime? tanggalMulai,
    DateTime? tanggalAkhir,
  }) async {
    final query = <String, String>{};

    if (nomorPengaduan != null &&
        nomorPengaduan.trim().isNotEmpty) {
      query['nomor_pengaduan'] = nomorPengaduan.trim();
    }

    if (kategori != null && kategori.trim().isNotEmpty) {
      query['kategori'] = kategori.trim();
    }

    if (status != null && status.isNotEmpty) {
      query['status'] = status;
    }

    if (tanggalMulai != null) {
      query['tanggal_mulai'] =
          tanggalMulai.toIso8601String().split('T').first;
    }

    if (tanggalAkhir != null) {
      query['tanggal_akhir'] =
          tanggalAkhir.toIso8601String().split('T').first;
    }

    final uri = Uri.parse(
      '$_baseUrl/admin/monitoring/pengaduan',
    ).replace(
      queryParameters: query.isEmpty ? null : query,
    );

    final response = await http.get(
      uri,
      headers: await _headers(),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final data = result['data']['data'] as List;

      return data
          .map(
            (item) => PengaduanModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil data monitoring.',
    );
  }
}
