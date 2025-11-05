import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthController {
  // Sesuaikan baseUrl jika diperlukan. Untuk emulator Android gunakan 10.0.2.2
  final String baseUrl = "http://10.0.2.2:8000/auth/controller/api/v1";

  final http.Client _client = http.Client();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static const _kAccess = 'access_token';

  /// Login ke FastAPI endpoint yang menerima OAuth2PasswordRequestForm
  /// FastAPI di repo Anda mendefinisikan route: POST /api/v1/login
  /// OAuth2PasswordRequestForm mengharapkan form-urlencoded (username, password)
  Future<bool> login(String email, String password) async {
    try {
      final uri = Uri.parse('$baseUrl/login');

      // Mengirim body sebagai form-urlencoded (Map<String,String>) sehingga
      // FastAPI OAuth2PasswordRequestForm dapat menerima username & password
      final response = await _client.post(
        uri,
        headers: {
          // http.post akan men-set content-type secara otomatis ketika body Map
          // tetapi men-set explicit tidak berbahaya
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {'username': email, 'password': password},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // sesuai kode FastAPI: {"access_token": access_token, "token_type": "bearer"}
        final access = data['access_token'] as String?;
        if (access != null && access.isNotEmpty) {
          await _secureStorage.write(key: _kAccess, value: access);
          print('Login success, access token saved');
          return true;
        }
        print('Login success but no access_token in response: $data');
        return false;
      } else {
        print('Login failed (${response.statusCode}): ${response.body}');
        return false;
      }
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  Future<String?> getAccessToken() async =>
      await _secureStorage.read(key: _kAccess);

  /// Return whether an access token exists in secure storage.
  /// This mirrors the `initTokenFromStorage` boolean used in the React example.
  Future<bool> initTokenFromStorage() async {
    final t = await getAccessToken();
    return t != null && t.isNotEmpty;
  }

  /// Fetch the current authenticated user from the backend.
  /// Expects the backend route: GET <baseUrl>/me and a JSON user object on success.
  Future<Map<String, dynamic>> getMe() async {
    try {
      final token = await getAccessToken();
      final headers = <String, String>{'Accept': 'application/json'};
      if (token != null && token.isNotEmpty)
        headers['Authorization'] = 'Bearer $token';

      final uri = Uri.parse('$baseUrl/me');
      final response = await _client.get(uri, headers: headers);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        return decoded;
      }

      String message = 'Gagal memuat data pengguna (${response.statusCode})';
      try {
        final Map<String, dynamic> body = jsonDecode(response.body);
        if (body.containsKey('detail')) message = body['detail'].toString();
        if (body.containsKey('message')) message = body['message'].toString();
      } catch (_) {}
      throw Exception(message);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    // Jika server mendukung revoke endpoint, panggil di sini.
    final uri = Uri.parse('$baseUrl/logout');
    final token = _secureStorage.read(key: _kAccess);
    try {
      final response = await _client.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode != 200) {
        print(
          'Logout request failed (${response.statusCode}): ${response.body}',
        );
      }
      await _secureStorage.delete(key: _kAccess);
    } catch (error) {
      print(error);
    }
  }

  /// Contoh helper untuk menambahkan Authorization: Bearer <token>
  Future<http.Response> authorizedGet(String path) async {
    final token = await getAccessToken();
    final headers = <String, String>{};
    if (token != null) headers['Authorization'] = 'Bearer $token';
    return await _client.get(Uri.parse('$baseUrl$path'), headers: headers);
  }

  /// Register a new user (calls POST /register)
  /// Returns decoded JSON on success (status 201) or throws Exception on failure
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String status = 'aktif',
    List<String>? roles,
  }) async {
    final uri = Uri.parse('$baseUrl/register');
    final body = {
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'status': status,
      'roles': roles ?? ['user'],
    };
    try {
      final response = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 201 || response.statusCode == 200) {
        return data;
      } else {
        final msg = data['detail'] ?? response.body;
        throw Exception('Register failed (${response.statusCode}): $msg');
      }
    } catch (e) {
      rethrow;
    }
  }
}
