
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // KONFIGURASI IP ANDROID
  // Default tetap menggunakan IP lama milik teman.
  // IP dapat diganti melalui --dart-define saat menjalankan aplikasi.
  static const String _androidHost = String.fromEnvironment(
    'API_HOST',
    defaultValue: '192.168.1.22',
  );

  // OTOMATIS MEMILIH ALAMAT API
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api';
    }

    return 'http://$_androidHost:8000/api';
  }

  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  // LOGIN ADMIN
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          result['success'] == true) {
        final token = result['data']['token'];
        final user = Map<String, dynamic>.from(
          result['data']['user'],
        );

        final prefs = await SharedPreferences.getInstance();

        await prefs.setString(_tokenKey, token);
        await prefs.setString(_userKey, jsonEncode(user));

        return {
          'success': true,
          'message': result['message'],
          'user': user,
        };
      }

      return {
        'success': false,
        'message': result['message'] ??
            'Email, password, atau hak akses tidak valid.',
      };
    } catch (e) {
      debugPrint('LOGIN API ERROR: $e');

      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server Laravel.',
      };
    }
  }

  // MENGAMBIL TOKEN
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // MENGAMBIL DATA USER TERSIMPAN
  static Future<Map<String, dynamic>?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);

    if (userJson == null) {
      return null;
    }

    return Map<String, dynamic>.from(
      jsonDecode(userJson),
    );
  }

  // MEMERIKSA USER KE SERVER LARAVEL
  static Future<Map<String, dynamic>?> getUser() async {
    try {
      final token = await getToken();

      if (token == null) {
        return null;
      }

      final response = await http.get(
        Uri.parse('$baseUrl/user'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        final user = Map<String, dynamic>.from(
          result['data'],
        );

        final prefs = await SharedPreferences.getInstance();

        await prefs.setString(
          _userKey,
          jsonEncode(user),
        );

        return user;
      }

      if (response.statusCode == 401) {
        await clearSession();
      }

      return null;
    } catch (e) {
      debugPrint('GET USER API ERROR: $e');
      return null;
    }
  }

  // MENGHAPUS SESSION LOKAL
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  // LOGOUT ADMIN
  static Future<bool> logout() async {
    try {
      final token = await getToken();

      if (token == null) {
        await clearSession();
        return true;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        await clearSession();
        return true;
      }

      return false;
    } catch (e) {
      debugPrint('LOGOUT API ERROR: $e');
      return false;
    }
  }
}
