class ProductModel {
  final String id;
  final String image;
  final String name;
  final String category;
  final int stock;
  final int lowStock;
  final double price;
  final String status;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductModel({
    required this.id,
    required this.image,
    required this.name,
    required this.category,
    required this.stock,
    required this.lowStock,
    required this.price,
    required this.status,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  // Backwards-compatible accessors used across the codebase
  double get harga => price;
  double get rating => 0.0; // API doesn't provide rating; default 0.0
  int get soldCount => 0; // API doesn't provide sold count; default 0

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // Helpers to parse numeric and datetime values robustly
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is double) return v.toInt();
      if (v is String) return int.tryParse(v) ?? 0;
      if (v is num) return v.toInt();
      return 0;
    }

    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      if (v is String) return double.tryParse(v) ?? 0.0;
      if (v is num) return v.toDouble();
      return 0.0;
    }

    DateTime parseDateTime(dynamic v) {
      if (v == null) return DateTime.fromMillisecondsSinceEpoch(0);
      if (v is DateTime) return v;
      if (v is String) return DateTime.tryParse(v) ?? DateTime.fromMillisecondsSinceEpoch(0);
      return DateTime.fromMillisecondsSinceEpoch(0);
    }

    return ProductModel(
      id: (json['product_id'] ?? '').toString(),
      image: (json['image_url'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      stock: parseInt(json['stock']),
      // API uses `low_stock` (snake_case)
      lowStock: parseInt(json['low_stock'] ),
      price: parseDouble(json['unit_price']),
      status: (json['status'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      createdAt: parseDateTime(json['created_at']),
      updatedAt: parseDateTime(json['updated_at']),
    );
  }
}
