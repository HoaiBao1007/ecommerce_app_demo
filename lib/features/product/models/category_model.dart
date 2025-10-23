// lib/features/product/models/category_model.dart
class CategoryModel {
  final int id;
  final String name;
  final String? description; // Có thể null hoặc không có trong mọi response
  final String? createdAt;    // Định dạng ngày tháng có thể cần parse
  final String? updatedAt;
  final bool? active;

  CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.active,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      active: json['active'] as bool?,
    );
  }

  Map<String, dynamic> toJson() { // Dùng khi tạo/sửa category
    return {
      'id': id, // Thường id không gửi khi tạo mới
      'name': name,
      'description': description,
      // createdAt, updatedAt, active thường do server quản lý khi tạo/sửa
    };
  }
}