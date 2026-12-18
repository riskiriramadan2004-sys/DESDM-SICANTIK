
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/services/api_service.dart';
import '../../models/layanan/layanan_model.dart';
import '../../models/layanan/pengajuan_layanan_model.dart';

class LayananApiService {
  static String get _baseUrl => ApiService.baseUrl;

  // HEADER API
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

  // DECODE RESPONSE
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

  // 1. DAFTAR LAYANAN
  static Future<List<LayananModel>> getDaftarLayanan() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/layanan'),
      headers: await _headers(),
    );

    final result = _decodeResponse(response);
    final data = result['data'] as List<dynamic>? ?? [];

    return data
        .map(
          (item) => LayananModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  // 2. DETAIL LAYANAN
  static Future<LayananModel> getDetailLayanan(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/layanan/$id'),
      headers: await _headers(),
    );

    final result = _decodeResponse(response);

    return LayananModel.fromJson(
      Map<String, dynamic>.from(result['data']),
    );
  }

  // 3. KIRIM PENGAJUAN LAYANAN
  static Future<Map<String, dynamic>> kirimPengajuan({
    required int layananId,
    required String jenisPemohon,
    required String namaLengkap,
    String? namaInstansi,
    required String nomorHp,
    required String alamat,
    required String keperluan,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/pengajuan-layanan'),
      headers: await _headers(withJson: true),
      body: jsonEncode({
        'layanan_id': layananId,
        'jenis_pemohon': jenisPemohon,
        'nama_lengkap': namaLengkap,
        'nama_instansi': namaInstansi,
        'nomor_hp': nomorHp,
        'alamat': alamat,
        'keperluan': keperluan,
      }),
    );

    return _decodeResponse(response);
  }

  // 4. DAFTAR PENGAJUAN ADMIN
  static Future<List<PengajuanLayananModel>>
      getDaftarPengajuan({int page = 1}) async {
    final uri = Uri.parse(
      '$_baseUrl/admin/pengajuan-layanan',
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
          (item) => PengajuanLayananModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  // 5. DETAIL PENGAJUAN ADMIN
  static Future<PengajuanLayananModel> getDetailPengajuan(
    int id,
  ) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/admin/pengajuan-layanan/$id'),
      headers: await _headers(),
    );

    final result = _decodeResponse(response);

    return PengajuanLayananModel.fromJson(
      Map<String, dynamic>.from(result['data']),
    );
  }

  // 6. UPDATE STATUS PENGAJUAN
  static Future<PengajuanLayananModel> updatePengajuan({
    required int id,
    required String status,
    String? keterangan,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/admin/pengajuan-layanan/$id'),
      headers: await _headers(withJson: true),
      body: jsonEncode({
        'status': status,
        'keterangan': keterangan,
      }),
    );

    final result = _decodeResponse(response);

    return PengajuanLayananModel.fromJson(
      Map<String, dynamic>.from(result['data']),
    );
  }

// 7. MONITORING LAYANAN
static Future<List<PengajuanLayananModel>> monitoringLayanan({
  int page = 1,
  String? nomorPengajuan,
  int? layananId,
  String? status,
  String? tanggalMulai,
  String? tanggalAkhir,
}) async {
  final queryParameters = <String, String>{
    'page': page.toString(),
  };

  if (nomorPengajuan != null && nomorPengajuan.isNotEmpty) {
    queryParameters['nomor_pengajuan'] = nomorPengajuan;
  }

  if (layananId != null) {
    queryParameters['layanan_id'] = layananId.toString();
  }

  if (status != null && status.isNotEmpty) {
    queryParameters['status'] = status;
  }

  if (tanggalMulai != null && tanggalMulai.isNotEmpty) {
    queryParameters['tanggal_mulai'] = tanggalMulai;
  }

  if (tanggalAkhir != null && tanggalAkhir.isNotEmpty) {
    queryParameters['tanggal_akhir'] = tanggalAkhir;
  }

  final uri = Uri.parse(
    '$_baseUrl/admin/monitoring/layanan',
  ).replace(queryParameters: queryParameters);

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
        (item) => PengajuanLayananModel.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
      .toList();
}
// 8. DAFTAR MASTER LAYANAN ADMIN
static Future<List<LayananModel>> getMasterLayanan({
  int page = 1,
}) async {
  final uri = Uri.parse(
    '$_baseUrl/admin/layanan',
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
        (item) => LayananModel.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
      .toList();
}
// 9. DAFTAR BIDANG LAYANAN ADMIN
static Future<List<BidangLayananModel>> getBidangLayanan() async {
  final response = await http.get(
    Uri.parse('$_baseUrl/admin/layanan/bidang'),
    headers: await _headers(),
  );

  final result = _decodeResponse(response);
  final data = result['data'] as List<dynamic>? ?? [];

  return data
      .map(
        (item) => BidangLayananModel.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
      .toList();
}
// 10. TAMBAH MASTER LAYANAN
static Future<LayananModel> tambahMasterLayanan({
  required int bidangLayananId,
  required String nomorLayanan,
  required String nama,
  String? deskripsi,
  bool status = true,
}) async {
  final response = await http.post(
    Uri.parse('$_baseUrl/admin/layanan'),
    headers: await _headers(withJson: true),
    body: jsonEncode({
      'bidang_layanan_id': bidangLayananId,
      'nomor_layanan': nomorLayanan,
      'nama': nama,
      'deskripsi': deskripsi,
      'status': status,
    }),
  );

  final result = _decodeResponse(response);

  return LayananModel.fromJson(
    Map<String, dynamic>.from(result['data']),
  );
}
// 11. EDIT MASTER LAYANAN
static Future<LayananModel> updateMasterLayanan({
  required int id,
  required int bidangLayananId,
  required String nomorLayanan,
  required String nama,
  String? deskripsi,
  required bool status,
}) async {
  final response = await http.put(
    Uri.parse('$_baseUrl/admin/layanan/$id'),
    headers: await _headers(withJson: true),
    body: jsonEncode({
      'bidang_layanan_id': bidangLayananId,
      'nomor_layanan': nomorLayanan,
      'nama': nama,
      'deskripsi': deskripsi,
      'status': status,
    }),
  );

  final result = _decodeResponse(response);

  return LayananModel.fromJson(
    Map<String, dynamic>.from(result['data']),
  );
}
// 12. HAPUS MASTER LAYANAN
static Future<void> hapusMasterLayanan(int id) async {
  final response = await http.delete(
    Uri.parse('$_baseUrl/admin/layanan/$id'),
    headers: await _headers(),
  );

  _decodeResponse(response);
}
}