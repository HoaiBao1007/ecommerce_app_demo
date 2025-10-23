// lib/features/product/screens/product_detail_screen.dart
import 'package:ecommerce_app_demo/features/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app_demo/features/product/providers/product_provider.dart';
import 'package:ecommerce_app_demo/features/product/models/product_model.dart';
import 'package:ecommerce_app_demo/core/constants/api_constants.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1; // Số lượng sản phẩm muốn mua

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false)
          .fetchProductById(widget.productId);
    });
  }

  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.') +
        ' ₫';
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final ProductModel? product = productProvider.selectedProduct;
    final DataStatus status = productProvider.productStatus;
    final String? errorMessage = productProvider.productErrorMessage;

    ThemeData theme = Theme.of(context); // Lấy theme hiện tại

    return Scaffold(
      appBar: AppBar(
        title: Text(product?.name ?? 'Chi tiết sản phẩm'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () { /* TODO: Implement share */ },
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border_outlined), // TODO: Thay đổi icon nếu đã thích
            onPressed: () { /* TODO: Implement add to wishlist */ },
          ),
        ],
      ),
      body: Builder(
        builder: (BuildContext context) {
          if (status == DataStatus.loading && product == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (status == DataStatus.error && product == null) {
            return Center(child: Text('Lỗi: ${errorMessage ?? "Không thể tải dữ liệu."}'));
          }
          if (product == null) {
            return const Center(child: Text('Không tìm thấy sản phẩm.'));
          }

          String fullImageUrl = "";
          if (product.imageUrl != null && product.imageUrl!.isNotEmpty) {
            if (product.imageUrl!.startsWith('http://') || product.imageUrl!.startsWith('https://')) {
              fullImageUrl = product.imageUrl!;
            } else {
              String relativePath = product.imageUrl!;
              if (relativePath.startsWith('/')) {
                fullImageUrl = ApiConstants.imageBaseUrl + relativePath;
              } else {
                fullImageUrl = '${ApiConstants.imageBaseUrl}/$relativePath';
              }
            }
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // 1. Ảnh Sản Phẩm
                Container(
                  height: MediaQuery.of(context).size.width * 0.8, // Chiều cao bằng 80% chiều rộng màn hình
                  width: double.infinity,
                  color: Colors.grey[200],
                  child: Hero(
                    tag: 'product_image_${product.id}',
                    child: fullImageUrl.isNotEmpty
                        ? Image.network(
                      fullImageUrl,
                      fit: BoxFit.contain, // Contain để thấy rõ sản phẩm
                      loadingBuilder: (context, child, progress) =>
                      progress == null ? child : const Center(child: CircularProgressIndicator()),
                      errorBuilder: (context, error, stack) {
                        print('Image Error (Detail): URL=$fullImageUrl, Error: $error');
                        return const Icon(Icons.broken_image_outlined, size: 100, color: Colors.grey);
                      },
                    )
                        : const Icon(Icons.image_not_supported_outlined, size: 100, color: Colors.grey),
                  ),
                ),

                // 2. Thông tin cơ bản: Tên, Giá, Đánh giá (placeholder)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatPrice(product.price),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: theme.colorScheme.primary, // Sử dụng màu từ theme
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row( // Placeholder cho đánh giá và đã bán
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 18),
                          const Icon(Icons.star, color: Colors.amber, size: 18),
                          const Icon(Icons.star, color: Colors.amber, size: 18),
                          const Icon(Icons.star_half, color: Colors.amber, size: 18),
                          const Icon(Icons.star_border, color: Colors.amber, size: 18),
                          const SizedBox(width: 8),
                          Text("4.5", style: theme.textTheme.bodyMedium),
                          const SizedBox(width: 4),
                          Text("(120 đánh giá)", style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[700])),
                          const Spacer(),
                          Text("Đã bán: ${product.stockQuantity < 50 ? '100+' : '50+'}", style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[700])),
                        ],
                      ),
                    ],
                  ),
                ),
                Divider(thickness: 8, color: Colors.grey[200]),

                // 3. Lựa chọn số lượng
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Số lượng:", style: theme.textTheme.titleMedium),
                      Container(
                        decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(8)
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline, size: 20),
                              onPressed: () {
                                if (_quantity > 1) setState(() => _quantity--);
                              },
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12.0),
                              child: Text('$_quantity', style: theme.textTheme.titleMedium),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline, size: 20),
                              onPressed: () {
                                // TODO: Kiểm tra với product.stockQuantity
                                if (_quantity < (product.stockQuantity > 0 ? product.stockQuantity : 10)) { // Giới hạn tạm thời là 10 nếu stockQuantity là 0 hoặc âm
                                  setState(() => _quantity++);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Đã đạt số lượng tối đa trong kho.'))
                                  );
                                }
                              },
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(thickness: 8, color: Colors.grey[200]),


                // 4. Mô tả Sản phẩm
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mô tả sản phẩm', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        product.description ?? 'Chưa có mô tả cho sản phẩm này.',
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.6, color: Colors.black.withOpacity(0.75)),
                      ),
                    ],
                  ),
                ),
                Divider(thickness: 8, color: Colors.grey[200]),

                // 5. Thông số kỹ thuật (Ví dụ)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Thông số chi tiết', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      _buildSpecificationRow("SKU:", product.sku),
                      _buildSpecificationRow("Trong kho:", "${product.stockQuantity} sản phẩm"),
                      if (product.categoryName != null)
                        _buildSpecificationRow("Danh mục:", product.categoryName!),
                      // Thêm các thông số khác nếu có
                    ],
                  ),
                ),

                const SizedBox(height: 100), // Khoảng trống để BottomAppBar không che nội dung
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: product == null ? const SizedBox.shrink() : BottomAppBar(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
        elevation: 8,
        child: Row(
          children: <Widget>[
            // IconButton( // Nút chat ví dụ
            //   icon: Icon(Icons.chat_bubble_outline, color: theme.primaryColor, size: 28),
            //   onPressed: () { /* TODO: Logic chat */ },
            //   tooltip: "Chat với người bán",
            // ),
            // const SizedBox(width: 8),
            Expanded(
              flex: 2, // Chiếm nhiều không gian hơn
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add_shopping_cart_outlined, size: 20),
                label: const Text('Thêm vào giỏ'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColorLight.withOpacity(0.8),
                  foregroundColor: theme.primaryColorDark,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  // TODO: Xử lý logic thêm vào giỏ hàng với số lượng _quantity
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Đã thêm ${product.name} (SL: $_quantity) vào giỏ (chưa triển khai)')),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3, // Chiếm nhiều không gian hơn
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary, // Màu chính
                  foregroundColor: theme.colorScheme.onPrimary, // Chữ trên màu chính
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () { /* TODO: Xử lý mua ngay */ },
                child: const Text('Mua ngay'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecificationRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(label, style: TextStyle(color: Colors.grey[700]))),
          Expanded(flex: 3, child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}