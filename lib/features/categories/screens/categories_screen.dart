// lib/features/categories/screens/categories_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ĐẢM BẢO TÊN PROJECT "ecommerce_app_demo" LÀ CHÍNH XÁC THEO pubspec.yaml CỦA BẠN
import 'package:ecommerce_app_demo/features/product/providers/product_provider.dart';
import 'package:ecommerce_app_demo/features/product/models/category_model.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  @override
  void initState() {
    super.initState();
    // Tải danh mục khi màn hình được khởi tạo lần đầu nếu chưa có dữ liệu và không đang tải
    // Sử dụng addPostFrameCallback để tránh lỗi gọi setState hoặc Provider trong initState
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      if (productProvider.categories.isEmpty &&
          productProvider.categoryStatus != DataStatus.loading) { // DataStatus sẽ được nhận diện nếu ProductProvider import đúng
        productProvider.fetchCategories();
      }
    });
  }

  void _onCategorySelected(CategoryModel category, ProductProvider provider) {
    final String? currentKeyword = provider.currentKeyword; // ProductProvider được dùng ở đây

    provider.fetchProducts( // ProductProvider được dùng ở đây
      keyword: currentKeyword,
      categoryId: category.id,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã lọc sản phẩm theo: ${category.name}')),
    );
    // TODO: Có thể bạn muốn tự động chuyển người dùng về Tab Trang chủ
    // Ví dụ: Provider.of<YourTabNavigationProvider>(context, listen: false).goToTab(0);
  }

  void _showAllProducts(ProductProvider provider) {
    final String? currentKeyword = provider.currentKeyword; // ProductProvider được dùng ở đây
    provider.fetchProducts( // ProductProvider được dùng ở đây
      keyword: currentKeyword,
      categoryId: null,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Hiển thị tất cả sản phẩm')),
    );
    // TODO: Có thể bạn muốn tự động chuyển người dùng về Tab Trang chủ
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh Mục Sản Phẩm'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Consumer<ProductProvider>( // ProductProvider được dùng ở đây
        builder: (context, productProvider, child) {
          // Gán vào biến cục bộ để giúp analyzer và làm code rõ ràng hơn
          final DataStatus currentCategoryStatus = productProvider.categoryStatus; // DataStatus được dùng ở đây
          final List<CategoryModel> categories = productProvider.categories; // CategoryModel được dùng ở đây
          final String? errorMessage = productProvider.categoryErrorMessage;
          final int? currentCategoryId = productProvider.currentCategoryId;

          if (currentCategoryStatus == DataStatus.loading && categories.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (currentCategoryStatus == DataStatus.error) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Lỗi tải danh mục: ${errorMessage ?? "Không xác định"}'),
                    const SizedBox(height: 10),
                    ElevatedButton(
                        onPressed: () => productProvider.fetchCategories(), // ProductProvider được dùng ở đây
                        child: const Text('Thử lại'))
                  ],
                ),
              ),
            );
          }

          if (categories.isEmpty && currentCategoryStatus == DataStatus.loaded) {
            return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Không có danh mục nào.'),
                )
            );
          }

          return ListView.separated(
            itemCount: categories.length + 1, // +1 cho mục "Tất cả sản phẩm"
            separatorBuilder: (context, index) => const Divider(height: 1, indent: 16, endIndent: 16),
            itemBuilder: (context, index) {
              if (index == 0) {
                return ListTile(
                  title: const Text('Tất cả sản phẩm', style: TextStyle(fontWeight: FontWeight.bold)),
                  selected: currentCategoryId == null,
                  onTap: () => _showAllProducts(productProvider), // ProductProvider được dùng ở đây
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                );
              }
              final category = categories[index - 1];
              return ListTile(
                title: Text(category.name),
                selected: currentCategoryId == category.id,
                trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                onTap: () => _onCategorySelected(category, productProvider), // ProductProvider được dùng ở đây
                contentPadding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              );
            },
          );
        },
      ),
    );
  }
}