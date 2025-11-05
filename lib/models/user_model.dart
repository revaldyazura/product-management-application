class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String avatar;
  // final DateTime? createdAt;
  // final DateTime? updatedAt;
  final String status;
  final List<String> roles;
  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.avatar,
    // this.createdAt,
    // this.updatedAt,
    required this.status,
    required this.roles,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDateTime(dynamic v) {
      if (v == null) return DateTime.fromMillisecondsSinceEpoch(0);
      if (v is DateTime) return v;
      if (v is String) return DateTime.tryParse(v) ?? DateTime.fromMillisecondsSinceEpoch(0);
      return DateTime.fromMillisecondsSinceEpoch(0);
    }

    List<String> parseRoles(dynamic v) {
      if (v == null) return [];
      if (v is List) {
        return v.map((e) => e.toString()).toList();
      }
      return [];
    }

    return UserModel(
      id: json['user_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      avatar: json['avatar_url']?.toString() ?? '',
      // createdAt: parseDateTime(json['created_at']),
      // updatedAt: parseDateTime(json['updated_at']),
      status: json['status']?.toString() ?? '',
      roles: parseRoles(json['roles']),
    );
  }
}