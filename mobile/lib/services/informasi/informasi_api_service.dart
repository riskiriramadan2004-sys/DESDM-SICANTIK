
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/services/api_service.dart';

class InformasiApiService {
  static const String _publicEndpoint = '/informasi';
  static const String _adminEndpoint = '/admin/informasi';

  // HEADER UNTUK API PUBLIK
  static Map<String, String> get _publicHeaders => {
        'Accept': 'application/json',
      };

  // HEADER UNTUK API ADMIN
  static Future<Map<String, String>> _adminHeaders() async {
    final token = await ApiService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Sesi login tidak ditemukan. Silakan login kembali.');
    }

    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // MEMBACA RESPONS JSON
  static Map<String, dynamic> _decodeResponse(
    http.Response response,
  ) {
    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format respons server tidak valid.');
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return decoded;
    }

    final message = decoded['message']?.toString() ??
        'Terjadi kesalahan pada server.';

    if (response.statusCode == 401) {
      throw Exception('Sesi login berakhir. Silakan login kembali.');
    }

    if (response.statusCode == 403) {
      throw Exception('Anda tidak memiliki hak akses.');
    }

    if (response.statusCode == 422) {
      final errors = decoded['errors'];

      if (errors is Map) {
        final firstError = errors.values.first;

        if (firstError is List && firstError.isNotEmpty) {
          throw Exception(firstError.first.toString());
        }
      }
    }

    throw Exception(message);
  }

  // 1. MENGAMBIL DAFTAR INFORMASI PUBLIK
  static Future<Map<String, dynamic>> getInformasi({
    int page = 1,
  }) async {
    final uri = Uri.parse(
      '${ApiService.baseUrl}$_publicEndpoint',
    ).replace(
      queryParameters: {'page': page.toString()},
    );

    final response = await http.get(
      uri,
      headers: _publicHeaders,
    );

    return _decodeResponse(response);
  }

  // 2. MENGAMBIL KATEGORI PUBLIK
  static Future<Map<String, dynamic>> getKategori() async {
    final uri = Uri.parse(
      '${ApiService.baseUrl}$_publicEndpoint/kategori',
    );

    final response = await http.get(
      uri,
      headers: _publicHeaders,
    );

    return _decodeResponse(response);
  }

  // 3. MENGAMBIL DETAIL INFORMASI BERDASARKAN SLUG
  static Future<Map<String, dynamic>> getDetail(
    String slug,
  ) async {
    final uri = Uri.parse(
      '${ApiService.baseUrl}$_publicEndpoint/${Uri.encodeComponent(slug)}',
    );

    final response = await http.get(
      uri,
      headers: _publicHeaders,
    );

    return _decodeResponse(response);
  }

  // 4. MENGAMBIL DAFTAR INFORMASI ADMIN
  static Future<Map<String, dynamic>> getAdminInformasi({
    int page = 1,
    String? search,
    String? status,
  }) async {
    final headers = await _adminHeaders();

    final queryParameters = <String, String>{
      'page': page.toString(),
    };

    if (search != null && search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    if (status != null && status.isNotEmpty) {
      queryParameters['status'] = status;
    }

    final uri = Uri.parse(
      '${ApiService.baseUrl}$_adminEndpoint',
    ).replace(
      queryParameters: queryParameters,
    );

    final response = await http.get(
      uri,
      headers: headers,
    );

    return _decodeResponse(response);
  }

  // 5. MENGHAPUS INFORMASI ADMIN
  static Future<Map<String, dynamic>> deleteInformasi(
    int id,
  ) async {
    final headers = await _adminHeaders();

    final uri = Uri.parse(
      '${ApiService.baseUrl}$_adminEndpoint/$id',
    );

    final response = await http.delete(
      uri,
      headers: headers,
    );

    return _decodeResponse(response);
  }
}
