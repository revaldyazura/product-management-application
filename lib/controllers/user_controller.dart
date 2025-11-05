import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:product_management_application/models/user_model.dart';
import 'package:product_management_application/utils/image_utils.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';
import 'auth_controller.dart';

class UserController {
  static Future<List<UserModel>> getUsers({int page = 1, int size = 10, String name = ''}) async {
    final queryParameters = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
      'name': name,
    };

    final uri = Uri(
      scheme: 'http',
      host: '10.0.2.2',
      port: 8000,
      path: '/user/controller/api/v1/users',
      queryParameters: queryParameters,
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);

      // API returns { data: [...], pagination_info: { ... } }
      final List<dynamic> data = (body['data'] is List)
          ? List<dynamic>.from(body['data'])
          : [];

      return data
          .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // If not 200, try to surface a helpful message from the body if present
    String message = 'Gagal memuat pengguna (${response.statusCode})';
    try {
      final Map<String, dynamic> body = jsonDecode(response.body);
      if (body.containsKey('message')) message = body['message'].toString();
    } catch (_) {}
    throw Exception(message);
  }

  static Future<UserModel> updateUser({
    required String userId,
    String? name,
    String? email,
    String? phone,
    String? status,
    List<String>? roles,
  }) async {
    final uri = Uri(
      scheme: 'http',
      host: '10.0.2.2',
      port: 8000,
      path: '/user/controller/api/v1/$userId',
    );

    final Map<String, dynamic> payload = {};
    if (name != null) payload['name'] = name;
    if (email != null) payload['email'] = email;
    if (phone != null) payload['phone'] = phone;
    if (status != null) payload['status'] = status;
    if (roles != null) payload['roles'] = roles;

    final response = await http.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      return UserModel.fromJson(body);
    }

    String message = 'Gagal memperbarui pengguna (${response.statusCode})';
    try {
      final Map<String, dynamic> body = jsonDecode(response.body);
      if (body.containsKey('detail')) message = body['detail'].toString();
      if (body.containsKey('message')) message = body['message'].toString();
    } catch (_) {}
    throw Exception(message);
  }

  static Future<String> uploadAvatar({
    required String userId,
    required XFile file,
  }) async {
    final uri = Uri(
      scheme: 'http',
      host: '10.0.2.2',
      port: 8000,
      path: '/user/controller/api/v1/$userId/avatar',
    );

    final token = await AuthController().getAccessToken();

    final request = http.MultipartRequest('POST', uri);
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers['Accept'] = 'application/json';

  String mime = mimeFromPath(file.path);
    final mediaType = MediaType.parse(mime);

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        file.path,
        contentType: mediaType,
      ),
    );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      return body['avatar_url']?.toString() ?? '';
    }

    String message = 'Gagal mengunggah avatar (${response.statusCode})';
    try {
      final Map<String, dynamic> body = jsonDecode(response.body);
      if (body.containsKey('detail')) message = body['detail'].toString();
      if (body.containsKey('message')) message = body['message'].toString();
    } catch (_) {}
    throw Exception(message);
  }

  /// Delete a user by id. Returns on success, throws on failure.
  static Future<void> deleteUser(String userId) async {
    final uri = Uri(
      scheme: 'http',
      host: '10.0.2.2',
      port: 8000,
      path: '/user/controller/api/v1/$userId',
    );

    final token = await AuthController().getAccessToken();
    final headers = <String, String>{'Accept': 'application/json'};
    if (token != null && token.isNotEmpty) headers['Authorization'] = 'Bearer $token';

    final response = await http.delete(uri, headers: headers);
    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }

    String message = 'Gagal menghapus pengguna (${response.statusCode})';
    try {
      final Map<String, dynamic> body = jsonDecode(response.body);
      if (body.containsKey('detail')) message = body['detail'].toString();
      if (body.containsKey('message')) message = body['message'].toString();
    } catch (_) {}
    throw Exception(message);
  }
}
