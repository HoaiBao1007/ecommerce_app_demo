// lib/features/product/models/product_model.dart

class ProductModel {
  final int id;
  final String sku;
  final String name;
  final String? description;
  final double price; // API trả về số, ví dụ 32990000.00
  final int stockQuantity;
  final String? imageUrl;
  final int categoryId;
  final String? categoryName; // API GET /products trả về trường này
  final String? createdAt;
  final String? updatedAt;
  final bool? active;

  ProductModel({
    required this.id,
    required this.sku,
    required this.name,
    this.description,
    required this.price,
    required this.stockQuantity,
    this.imageUrl,
    required this.categoryId,
    this.categoryName,
    this.createdAt,
    this.updatedAt,
    this.active,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      sku: json['sku'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(), // Đảm bảo parse đúng kiểu double
      stockQuantity: json['stockQuantity'] as int,
      imageUrl: json['imageUrl'] as String?,
      categoryId: json['categoryId'] as int,
      categoryName: json['categoryName'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      active: json['active'] as bool?,
    );
  }

  Map<String, dynamic> toJson() { // Dùng khi tạo/sửa product
    return {
      // 'id': id, // Thường không gửi id khi tạo mới
      'sku': sku,
      'name': name,
      'description': description,
      'price': price,
      'stockQuantity': stockQuantity,
      'imageUrl': imageUrl,
      'categoryId': categoryId,
      // categoryName, createdAt, updatedAt, active thường do server quản lý
    };
  }
}