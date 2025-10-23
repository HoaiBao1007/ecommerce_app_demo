// lib/features/home/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ĐẢM BẢO TÊN PROJECT "ecommerce_app_demo" LÀ CHÍNH XÁC THEO pubspec.yaml CỦA BẠN
// VÀ CÁC FILE NÀY TỒN TẠI Ở ĐÚNG VỊ TRÍ VỚI NỘI DUNG ĐÚNG
import 'package:ecommerce_app_demo/features/product/providers/product_provider.dart';
import 'package:ecommerce_app_demo/features/product/widgets/product_card.dart';
import 'package:ecommerce_app_demo/features/product/models/category_model.dart';
import 'package:ecommerce_app_demo/routes/app_router.dart'; // Cần cho điều hướng ProductDetailScreen

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      // Cập nhật UI cho nút clear nếu bạn muốn nó thay đổi real-time
      // Hoặc chỉ cần setState trong onChanged của TextField nếu cần thiết
      if (mounted) {
        setState(() {});
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      // Tải sản phẩm ban đầu
      if (productProvider.products.isEmpty && productProvider.productStatus != DataStatus.loading) {
        productProvider.fetchProducts();
      }
      // Tải danh mục cho Drawer
      if (productProvider.categories.isEmpty && productProvider.categoryStatus != DataStatus.loading) {
        productProvider.fetchCategories();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    Provider.of<ProductProvider>(context, listen: false).fetchProducts(
      keyword: query.isEmpty ? null : query,
      categoryId: Provider.of<ProductProvider>(context, listen: false).currentCategoryId,
    );
  }

  void _filterByCategory(int? categoryId, String categoryName) {
    final String currentKeyword = _searchController.text;
    Provider.of<ProductProvider>(context, listen: false).fetchProducts(
      keyword: currentKeyword.isEmpty ? null : currentKeyword,
      categoryId: categoryId,
    );
    Navigator.pop(context); // Đóng Drawer
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(categoryId == null ? 'Hiển thị tất cả sản phẩm' : 'Lọc theo: $categoryName')),
    );
  }

  void _clearSearchAndFilters() {
    _searchController.clear();
    Provider.of<ProductProvider>(context, listen: false).clearSearchAndFetchAllProducts();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã xóa bộ lọc và tìm kiếm')),
    );
    // Không cần setState ở đây vì _searchController.clear() sẽ kích hoạt listener (nếu bạn giữ nó)
    // hoặc onChanged của TextField sẽ gọi setState.
  }

  Widget _buildCategoryDrawer(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final DataStatus currentCategoryStatus = productProvider.categoryStatus;

    return ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[
        DrawerHeader(
          decoration: BoxDecoration(color: Theme.of(context).primaryColor),
          child: const Text('Danh Mục Sản Phẩm', style: TextStyle(color: Colors.white, fontSize: 24)),
        ),
        ListTile(
          title: const Text('Tất cả sản phẩm', style: TextStyle(fontWeight: FontWeight.bold)),
          selected: productProvider.currentCategoryId == null,
          onTap: () => _filterByCategory(null, "Tất cả sản phẩm"),
          contentPadding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
        ),
        const Divider(height: 1, indent: 16, endIndent: 16),
        if (currentCategoryStatus == DataStatus.loading && productProvider.categories.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator()))
        else if (currentCategoryStatus == DataStatus.error)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('Lỗi tải danh mục: ${productProvider.categoryErrorMessage ?? "N/A"}', style: const TextStyle(color: Colors.red)),
          )
        else if (productProvider.categories.isEmpty && currentCategoryStatus == DataStatus.loaded)
            const Center(child: Padding(padding: EdgeInsets.all(16.0), child: Text('Không có danh mục nào.')))
          else
            ...productProvider.categories.map((CategoryModel category) {
              return ListTile(
                title: Text(category.name),
                selected: productProvider.currentCategoryId == category.id,
                onTap: () => _filterByCategory(category.id, category.name),
                contentPadding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              );
            }).toList(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Icon menu (hamburger) sẽ tự động xuất hiện ở đây nếu Scaffold có Drawer
        // và automaticallyImplyLeading là true (mặc định)
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant, // Hoặc Colors.white
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Tìm sản phẩm...',
              prefixIcon: Icon(Icons.search, color: Theme.of(context).hintColor),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear, color: Colors.grey),
                onPressed: _clearSearchAndFilters,
              )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 15.0),
            ),
            onChanged: (value) {
              // Gọi setState để cập nhật suffixIcon (nút clear)
              if (mounted) {
                setState(() {});
              }
            },
            onSubmitted: (value) {
              _performSearch(value);
            },
            textInputAction: TextInputAction.search,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            tooltip: 'Giỏ hàng',
            onPressed: () {
              // TODO: Điều hướng đến màn hình Giỏ hàng
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Mở Giỏ hàng (chưa triển khai)')),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(child: _buildCategoryDrawer(context)),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, child) {
          Widget productContent;
          final DataStatus currentProductStatus = productProvider.productStatus;

          if (currentProductStatus == DataStatus.loading && productProvider.products.isEmpty) {
            productContent = const Center(child: CircularProgressIndicator());
          } else if (currentProductStatus == DataStatus.error) {
            productContent = Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Lỗi: ${productProvider.productErrorMessage ?? "Không thể tải sản phẩm"}'),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => productProvider.fetchProducts(
                          keyword: productProvider.currentKeyword,
                          categoryId: productProvider.currentCategoryId,
                          forceRefresh: true,
                        ),
                        child: const Text('Thử lại'),
                      )
                    ],
                  ),
                )
            );
          } else if (productProvider.products.isEmpty && currentProductStatus == DataStatus.loaded) {
            String emptyMessage = "Không có sản phẩm nào.";
            if (productProvider.currentKeyword != null && productProvider.currentKeyword!.isNotEmpty) {
              emptyMessage = "Không tìm thấy sản phẩm nào khớp với '${productProvider.currentKeyword}'.";
            } else if (productProvider.currentCategoryId != null) {
              final selectedCategory = productProvider.categories.firstWhere(
                      (cat) => cat.id == productProvider.currentCategoryId,
                  orElse: () => CategoryModel(id: 0, name: "đã chọn") // Fallback an toàn
              );
              emptyMessage = "Không có sản phẩm nào trong danh mục '${selectedCategory.name}'.";
            }
            productContent = Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(emptyMessage, textAlign: TextAlign.center),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => productProvider.fetchProducts(
                          keyword: productProvider.currentKeyword,
                          categoryId: productProvider.currentCategoryId,
                          forceRefresh: true,
                        ),
                        child: const Text('Tải lại'),
                      ),
                      if (productProvider.currentKeyword != null || productProvider.currentCategoryId != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: TextButton(
                            onPressed: _clearSearchAndFilters,
                            child: const Text('Hiển thị tất cả sản phẩm'),
                          ),
                        ),
                    ],
                  ),
                )
            );
          } else {
            // ĐẢM BẢO GRIDVIEW.BUILDER CÓ ĐỦ THAM SỐ
            productContent = GridView.builder(
              padding: const EdgeInsets.all(10.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65, // Điều chỉnh tỷ lệ này nếu cần để card hiển thị đẹp hơn
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: productProvider.products.length,
              itemBuilder: (context, index) {
                final product = productProvider.products[index];
                return ProductCard(
                  product: product,
                  onTap: () {
                    // Điều hướng đến ProductDetailScreen
                    Navigator.of(context).pushNamed(
                      AppRouter.productDetailRoute, // Đảm bảo route này đã được định nghĩa
                      arguments: product.id,        // Truyền ID sản phẩm
                    );
                  },
                );
              },
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              final pp = Provider.of<ProductProvider>(context, listen: false);
              await pp.fetchCategories(); // Tải lại danh mục cho Drawer
              await pp.fetchProducts(
                keyword: pp.currentKeyword, // Tải lại sản phẩm với filter/keyword hiện tại
                categoryId: pp.currentCategoryId,
                forceRefresh: true,
              );
            },
            child: productContent,
          );
        },
      ),
    );
  }
}