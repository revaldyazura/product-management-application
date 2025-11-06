import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:product_management_application/models/product_model.dart';
import 'package:http_parser/http_parser.dart';
import 'package:product_management_application/utils/image_utils.dart';
import 'auth_controller.dart';

class ProductController {
  /// Fetch products with pagination.
  /// Returns a map with keys:
  /// - 'data': List<ProductModel>
  /// - 'pagination': { 'size': int, 'totalElements': int, 'totalPages': int, 'currentPage': int }
  static Future<Map<String, dynamic>> getProducts({
    int page = 1,
    int size = 10,
    String? name,
    String? status,
  }) async {
    final queryParameters = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
    };
    if (name != null && name.isNotEmpty) {
      queryParameters['name'] = name;
    }
    if (status != null && status.isNotEmpty) {
      queryParameters['status'] = status;
    }

    final uri = Uri(
      scheme: 'http',
      host: '10.0.2.2',
      port: 8000,
      path: '/product/controller/api/v1/products',
      queryParameters: queryParameters,
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);

      final List<dynamic> rawData = (body['data'] is List) ? List<dynamic>.from(body['data']) : [];
      final List<ProductModel> products = rawData.map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList();

      // Parse pagination_info if present
      Map<String, dynamic> pagination = {};
      if (body.containsKey('pagination_info') && body['pagination_info'] is Map) {
        final Map<String, dynamic> p = Map<String, dynamic>.from(body['pagination_info']);
        int parseInt(dynamic v) {
          if (v == null) return 0;
          if (v is int) return v;
          return int.tryParse(v.toString()) ?? 0;
        }

        pagination = {
          'size': parseInt(p['size']),
          'totalElements': parseInt(p['totalElements']),
          'totalPages': parseInt(p['totalPages']),
          'currentPage': parseInt(p['currentPage']),
        };
      }

      return {'data': products, 'pagination': pagination};
    }

  

    String message = 'Gagal memuat produk (${response.statusCode})';
    try {
      final Map<String, dynamic> body = jsonDecode(response.body);
      if (body.containsKey('message')) message = body['message'].toString();
    } catch (_) {}
    throw Exception(message);
  }

  /// Create a single product by calling the bulk create endpoint with a one-item list.
  /// Returns the created product as a ProductModel.
  static Future<ProductModel> createProduct(Map<String, dynamic> product) async {
    final uri = Uri(
      scheme: 'http',
      host: '10.0.2.2',
      port: 8000,
      path: '/product/controller/api/v1/products',
    );

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode([product]),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      final List<dynamic> rawData = (body['data'] is List) ? List<dynamic>.from(body['data']) : [];
      if (rawData.isEmpty) throw Exception('Empty response from create product');
      final Map<String, dynamic> created = Map<String, dynamic>.from(rawData.first as Map);
      return ProductModel.fromJson(created);
    }

    String message = 'Gagal membuat produk (${response.statusCode})';
    try {
      final Map<String, dynamic> body = jsonDecode(response.body);
      if (body.containsKey('message')) message = body['message'].toString();
    } catch (_) {}
    throw Exception(message);
  }

  /// Update product by productId with provided payload. Returns updated ProductModel.
  static Future<ProductModel> updateProduct(String productId, Map<String, dynamic> payload) async {
    final uri = Uri(
      scheme: 'http',
      host: '10.0.2.2',
      port: 8000,
      path: '/product/controller/api/v1/$productId',
    );

    final response = await http.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200) {
      try {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return ProductModel.fromJson(body);
      } catch (_) {
        throw Exception('Invalid response from update product');
      }
    }

    String message = 'Gagal memperbarui produk (${response.statusCode})';
    try {
      final Map<String, dynamic> body = jsonDecode(response.body);
      if (body.containsKey('detail')) message = body['detail'].toString();
      if (body.containsKey('message')) message = body['message'].toString();
    } catch (_) {}
    throw Exception(message);
  }

  /// Delete a product by id. Returns on success, throws on failure.
  static Future<void> deleteProduct(String productId) async {
    final uri = Uri(
      scheme: 'http',
      host: '10.0.2.2',
      port: 8000,
      path: '/product/controller/api/v1/$productId',
    );
    final token = await AuthController().getAccessToken();
    final headers = <String, String>{'Accept': 'application/json'};
    if (token != null && token.isNotEmpty) headers['Authorization'] = 'Bearer $token';

    final response = await http.delete(uri, headers: headers);
    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }

    String message = 'Gagal menghapus produk (${response.statusCode})';
    try {
      final Map<String, dynamic> body = jsonDecode(response.body);
      if (body.containsKey('detail')) message = body['detail'].toString();
      if (body.containsKey('message')) message = body['message'].toString();
    } catch (_) {}
    throw Exception(message);
  }

  /// Upload a product image for the given productId. Returns the image_url returned by the server.
  static Future<String> uploadProductImage(String productId, File file) async {
    final uri = Uri(
      scheme: 'http',
      host: '10.0.2.2',
      port: 8000,
      path: '/product/controller/api/v1/$productId/image',
    );
    final token = await AuthController().getAccessToken();

    final request = http.MultipartRequest('POST', uri);
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers['Accept'] = 'application/json';

    // Try to infer mime type from file extension; fall back to octet-stream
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
    final resp = await http.Response.fromStream(streamed);

    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      try {
        final Map<String, dynamic> body = jsonDecode(resp.body);
        if (body.containsKey('image_url')) return body['image_url'].toString();
      } catch (_) {}
      return '';
    }

    throw Exception('Gagal mengunggah gambar produk (${resp.statusCode})');
  }

  /// Convenience: create product then upload image if provided. Returns ProductModel of created product (with updated image_url if upload succeeded).
  static Future<ProductModel> createProductWithImage(Map<String, dynamic> product, {File? image}) async {
    // Create product
    final created = await createProduct(product);

    // Upload image if provided
    if (image != null) {
      final imageUrl = await uploadProductImage(created.id, image);
      if (imageUrl.isNotEmpty) {
        // Merge image_url into the original response by creating a new map
        final merged = {
          'product_id': created.id,
          'name': created.name,
          'category': created.category,
          'description': created.description,
          'stock': created.stock,
          'unit_price': created.price,
          'low_stock': created.lowStock,
          'image_url': imageUrl,
          'created_at': created.createdAt.toIso8601String(),
          'updated_at': created.updatedAt.toIso8601String(),
          'status': created.status,
        };
        return ProductModel.fromJson(merged);
      }
    }

    return created;
  }
}
