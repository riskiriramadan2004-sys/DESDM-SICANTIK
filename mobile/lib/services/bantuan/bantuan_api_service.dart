import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

import '../../core/services/api_service.dart';
import '../../models/bantuan/bantuan_model.dart';

class BantuanApiService {
  static String get _baseUrl => ApiService.baseUrl;

  // =====================================================
  // HEADER API
  // =====================================================

  static Future<Map<String, String>> _headers({
    bool withJson = false,
  }) async {
    final token = await ApiService.getToken();

    return {
      'Accept': 'application/json',
      if (withJson) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // =====================================================
  // DECODE RESPONSE
  // =====================================================

  static Map<String, dynamic> _decodeResponse(
    http.Response response,
  ) {
    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format respons server tidak valid.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] == false) {
      throw Exception(
        decoded['message'] ?? 'Terjadi kesalahan pada server.',
      );
    }

    return decoded;
  }

  // =====================================================
  // MEMBUAT MULTIPART FILE
  // =====================================================

  static Future<http.MultipartFile> _buatMultipartFile({
    required String fieldName,
    required PlatformFile file,
  }) async {
    // Membaca isi file sebagai bytes.
    // Kompatibel dengan Flutter Web.
    final bytes = await file.readAsBytes();

    if (bytes.isEmpty) {
      throw Exception(
        'Dokumen ${file.name} kosong atau tidak dapat dibaca.',
      );
    }

    return http.MultipartFile.fromBytes(
      fieldName,
      bytes,
      filename: file.name,
    );
  }

  // =====================================================
  // 1. KIRIM PENGAJUAN BANTUAN
  // =====================================================

  static Future<Map<String, dynamic>> kirimPengajuan({
    required Map<String, String> data,
    required PlatformFile dokumenKtp,
    required PlatformFile dokumenKk,
    PlatformFile? dokumenPendukung,
  }) async {
    final uri = Uri.parse('$_baseUrl/pengajuan-bantuan');

    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll(await _headers());

    request.fields.addAll(data);

    // Upload dokumen KTP.
    request.files.add(
      await _buatMultipartFile(
        fieldName: 'dokumen_ktp',
        file: dokumenKtp,
      ),
    );

    // Upload dokumen KK.
    request.files.add(
      await _buatMultipartFile(
        fieldName: 'dokumen_kk',
        file: dokumenKk,
      ),
    );

    // Upload dokumen pendukung jika tersedia.
    if (dokumenPendukung != null) {
      request.files.add(
        await _buatMultipartFile(
          fieldName: 'dokumen_pendukung',
          file: dokumenPendukung,
        ),
      );
    }

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(
      streamedResponse,
    );

    return _decodeResponse(response);
  }

  // =====================================================
  // 2. CEK STATUS PENGAJUAN
  // =====================================================

  static Future<BantuanModel> cekStatus({
    required String nomorPengajuan,
    required String nik,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/pengajuan-bantuan/cek-status'),
      headers: await _headers(withJson: true),
      body: jsonEncode({
        'nomor_pengajuan': nomorPengajuan,
        'nik': nik,
      }),
    );

    final result = _decodeResponse(response);

    return BantuanModel.fromJson(
      Map<String, dynamic>.from(result['data']),
    );
  }

  // =====================================================
  // 3. DAFTAR PENGAJUAN BANTUAN ADMIN
  // =====================================================

  static Future<List<BantuanModel>> getDaftarPengajuan({
    int page = 1,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/admin/pengajuan-bantuan',
    ).replace(
      queryParameters: {
        'page': page.toString(),
      },
    );

    final response = await http.get(
      uri,
      headers: await _headers(),
    );

    final result = _decodeResponse(response);
    final data = result['data'];

    final List<dynamic> items = data is Map
        ? (data['data'] as List<dynamic>? ?? [])
        : (data as List<dynamic>? ?? []);

    return items
        .map(
          (item) => BantuanModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  // =====================================================
  // 4. DETAIL PENGAJUAN BANTUAN ADMIN
  // =====================================================

  static Future<BantuanModel> getDetailPengajuan(
    int id,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/admin/pengajuan-bantuan/$id',
      ),
      headers: await _headers(),
    );

    final result = _decodeResponse(response);

    return BantuanModel.fromJson(
      Map<String, dynamic>.from(result['data']),
    );
  }

  // =====================================================
  // 5. UPDATE STATUS PENGAJUAN BANTUAN
  // =====================================================

  static Future<BantuanModel> updatePengajuan({
    required int id,
    required String status,
    String? catatanPetugas,
  }) async {
    final response = await http.put(
      Uri.parse(
        '$_baseUrl/admin/pengajuan-bantuan/$id',
      ),
      headers: await _headers(withJson: true),
      body: jsonEncode({
        'status': status,
        'catatan_petugas': catatanPetugas,
      }),
    );

    final result = _decodeResponse(response);

    return BantuanModel.fromJson(
      Map<String, dynamic>.from(result['data']),
    );
  }

  // =====================================================
  // 6. HAPUS PENGAJUAN BANTUAN ADMIN
  // =====================================================

  static Future<Map<String, dynamic>> hapusPengajuan(
    int id,
  ) async {
    final response = await http.delete(
      Uri.parse(
        '$_baseUrl/admin/pengajuan-bantuan/$id',
      ),
      headers: await _headers(),
    );

    return _decodeResponse(response);
  }

  // =====================================================
  // 7. MONITORING PENGAJUAN BANTUAN
  // =====================================================

  static Future<List<BantuanModel>> monitoringBantuan({
    int page = 1,
    String? nomorPengajuan,
    String? status,
    String? tanggalMulai,
    String? tanggalAkhir,
  }) async {
    final queryParameters = <String, String>{
      'page': page.toString(),

      if (nomorPengajuan != null &&
          nomorPengajuan.trim().isNotEmpty)
        'nomor_pengajuan': nomorPengajuan.trim(),

      if (status != null && status.trim().isNotEmpty)
        'status': status.trim(),

      if (tanggalMulai != null && tanggalMulai.isNotEmpty)
        'tanggal_mulai': tanggalMulai,

      if (tanggalAkhir != null && tanggalAkhir.isNotEmpty)
        'tanggal_akhir': tanggalAkhir,
    };

    final uri = Uri.parse(
      '$_baseUrl/admin/monitoring/bantuan',
    ).replace(
      queryParameters: queryParameters,
    );

    final response = await http.get(
      uri,
      headers: await _headers(),
    );

    final result = _decodeResponse(response);
    final data = result['data'];

    final List<dynamic> items = data is Map
        ? (data['data'] as List<dynamic>? ?? [])
        : (data as List<dynamic>? ?? []);

    return items
        .map(
          (item) => BantuanModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  // =====================================================
  // 8. DETAIL MONITORING BANTUAN
  // =====================================================

  static Future<BantuanModel> getDetailMonitoring(
    int id,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/admin/monitoring/bantuan/$id',
      ),
      headers: await _headers(),
    );

    final result = _decodeResponse(response);

    return BantuanModel.fromJson(
      Map<String, dynamic>.from(result['data']),
    );
  }

  // =====================================================
  // 9. PREVIEW DOKUMEN PENGAJUAN BANTUAN
  // =====================================================

  static Future<http.Response> getDokumenPengajuan({
    required int id,
    required String jenis,
  }) async {
    // Jenis dokumen yang diperbolehkan.
    const jenisDokumen = [
      'ktp',
      'kk',
      'pendukung',
    ];

    if (!jenisDokumen.contains(jenis)) {
      throw Exception('Jenis dokumen tidak valid.');
    }

    final uri = Uri.parse(
      '$_baseUrl/admin/pengajuan-bantuan/$id/dokumen/$jenis',
    );

    final headers = await _headers();

    // Meminta file PDF atau gambar.
    headers['Accept'] = 'application/pdf,image/jpeg,image/png';

    final response = await http.get(
      uri,
      headers: headers,
    );

    if (response.statusCode != 200) {
      String message = 'Gagal mengambil dokumen.';

      try {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          message = decoded['message']?.toString() ?? message;
        }
      } catch (_) {
        // Respons server bukan JSON.
      }

      throw Exception(message);
    }

    // Mengembalikan respons beserta bytes dokumen.
    return response;
  }
}
