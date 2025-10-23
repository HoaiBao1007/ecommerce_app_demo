// lib/features/product/widgets/product_card.dart
import 'package:ecommerce_app_demo/features/models/product_model.dart';
import 'package:flutter/material.dart';
import '../models/product_model.dart'; // Đảm bảo import này đúng

// Nếu bạn muốn dùng NumberFormat phức tạp hơn, bỏ comment dòng sau và thêm intl vào pubspec.yaml
// import 'package:intl/intl.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Định dạng giá tiền đơn giản
    final displayPrice = product.price
        .toStringAsFixed(0) // Bỏ phần thập phân nếu không cần (ví dụ: .00)
        .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]}.') + // Thêm dấu chấm phân cách hàng nghìn
        ' ₫'; // Thêm ký hiệu tiền tệ

    Widget imageWidget;
    if (product.imageUrl != null && product.imageUrl!.isNotEmpty) {
      // Kiểm tra xem URL có hợp lệ không (rất cơ bản)
      bool isValidUrl = Uri.tryParse(product.imageUrl!)?.hasAbsolutePath ?? false;

      if (isValidUrl) {
        imageWidget = Image.network(
          product.imageUrl!,
          fit: BoxFit.cover,
          loadingBuilder: (BuildContext context, Widget child,
              ImageChunkEvent? loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          },
          errorBuilder:
              (BuildContext context, Object exception, StackTrace? stackTrace) {
            // In lỗi chi tiết ra console để debug
            print('Image Network Error (ProductCard): URL=${product.imageUrl}, Exception: $exception, StackTrace: $stackTrace');
            return Container(
              color: Colors.grey[200],
              child: const Center(
                child: Icon(Icons.broken_image_outlined, size: 50, color: Colors.grey),
              ),
            );
          },
        );
      } else {
        // URL không hợp lệ
        print('Image Error (ProductCard): Invalid URL format - ${product.imageUrl}');
        imageWidget = Container(
          color: Colors.grey[200],
          child: const Center(
            child: Icon(Icons.error_outline, size: 50, color: Colors.grey),
          ),
        );
      }
    } else {
      // Không có imageUrl
      imageWidget = Container(
        color: Colors.grey[200],
        child: const Center(
          child: Icon(Icons.image_not_supported_outlined, size: 50, color: Colors.grey),
        ),
      );
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              // AspectRatio giữ tỷ lệ cho hình ảnh, tránh bị co giãn không đều
              // Bạn có thể điều chỉnh tỷ lệ này cho phù hợp với thiết kế
              child: AspectRatio(
                aspectRatio: 1 / 1, // Ví dụ: ảnh vuông, hoặc 4/3, 16/9
                child: Hero(
                  tag: 'product_image_${product.id}',
                  child: imageWidget,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith( // titleSmall có thể phù hợp hơn cho card
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  if (product.categoryName != null &&
                      product.categoryName!.isNotEmpty)
                    Text(
                      product.categoryName!,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey[700]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 6),
                  Text(
                    displayPrice,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith( // titleMedium cho giá nổi bật hơn
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}