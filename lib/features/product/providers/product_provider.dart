// lib/features/product/providers/product_provider.dart
import 'package:ecommerce_app_demo/features/models/product_model.dart';
import 'package:flutter/material.dart'; // Cần cho ChangeNotifier

// THAY "ecommerce_app_demo" BẰNG TÊN PROJECT CHÍNH XÁC CỦA BẠN TRONG pubspec.yaml
import 'package:ecommerce_app_demo/core/services/api_service.dart';
import 'package:ecommerce_app_demo/features/product/models/product_model.dart';
import 'package:ecommerce_app_demo/features/product/models/category_model.dart';

// Định nghĩa enum DataStatus ngay tại đây
enum DataStatus {
  initial,
  loading,
  loaded,
  error,
}

class ProductProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  DataStatus _productStatus = DataStatus.initial;
  List<ProductModel> _products = [];
  String? _productErrorMessage;
  ProductModel? _selectedProduct;

  DataStatus _categoryStatus = DataStatus.initial;
  List<CategoryModel> _categories = [];
  String? _categoryErrorMessage;

  String? _currentKeyword;
  int? _currentCategoryId;

  DataStatus get productStatus => _productStatus;
  List<ProductModel> get products => _products;
  String? get productErrorMessage => _productErrorMessage;
  ProductModel? get selectedProduct => _selectedProduct;

  DataStatus get categoryStatus => _categoryStatus;
  List<CategoryModel> get categories => _categories;
  String? get categoryErrorMessage => _categoryErrorMessage;

  String? get currentKeyword => _currentKeyword;
  int? get currentCategoryId => _currentCategoryId;

  ProductProvider() {
    print('ProductProvider initialized'); // Debug
  }

  Future<void> fetchProducts({String? keyword, int? categoryId, bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _productStatus == DataStatus.loading &&
        _products.isNotEmpty &&
        keyword == _currentKeyword &&
        categoryId == _currentCategoryId) {
      print('ProductProvider: fetchProducts - returning due to same params and loading/not empty');
      return;
    }

    print('ProductProvider: fetching products - keyword: $keyword, categoryId: $categoryId, forceRefresh: $forceRefresh');
    _productStatus = DataStatus.loading;
    if (keyword != _currentKeyword || categoryId != _currentCategoryId || forceRefresh || _products.isEmpty) {
      _products = [];
    }
    _productErrorMessage = null;
    notifyListeners();

    _currentKeyword = keyword;
    _currentCategoryId = categoryId;

    try {
      _products = await _apiService.getProducts(keyword: keyword, categoryId: categoryId);
      _productStatus = DataStatus.loaded;
      print('ProductProvider: products loaded - count: ${_products.length}');
    } catch (e) {
      _productErrorMessage = e.toString();
      _productStatus = DataStatus.error;
      _products = [];
      print('ProductProvider: error fetching products - $e');
    }
    notifyListeners();
  }

  Future<void> fetchProductById(int productId) async {
    print('ProductProvider: fetching product by id - $productId');
    _productStatus = DataStatus.loading;
    _productErrorMessage = null;
    _selectedProduct = null;
    notifyListeners();
    try {
      _selectedProduct = await _apiService.getProductById(productId);
      _productStatus = DataStatus.loaded; // Có thể cần status riêng cho selectedProduct
      print('ProductProvider: product detail loaded - ${_selectedProduct?.name}');
    } catch (e) {
      _productErrorMessage = e.toString();
      _productStatus = DataStatus.error;
      print('ProductProvider: error fetching product detail - $e');
    }
    notifyListeners();
  }

  Future<void> fetchCategories() async {
    if (_categoryStatus == DataStatus.loading && _categories.isNotEmpty) {
      print('ProductProvider: fetchCategories - returning due to loading/not empty');
      return;
    }
    print('ProductProvider: fetching categories');
    _categoryStatus = DataStatus.loading;
    _categoryErrorMessage = null;
    notifyListeners();
    try {
      _categories = await _apiService.getCategories();
      _categoryStatus = DataStatus.loaded;
      print('ProductProvider: categories loaded - count: ${_categories.length}');
    } catch (e) {
      _categoryErrorMessage = e.toString();
      _categoryStatus = DataStatus.error;
      _categories = [];
      print('ProductProvider: error fetching categories - $e');
    }
    notifyListeners();
  }

  Future<void> clearSearchAndFetchAllProducts() async {
    print('ProductProvider: clearing search and fetching all products');
    await fetchProducts(keyword: null, categoryId: null, forceRefresh: true);
  }

  void clearProductsAndCategories() {
    print('ProductProvider: clearing products and categories');
    _products = [];
    _selectedProduct = null;
    _productStatus = DataStatus.initial;
    _productErrorMessage = null;
    _currentKeyword = null;
    _currentCategoryId = null;

    _categories = [];
    _categoryStatus = DataStatus.initial;
    _categoryErrorMessage = null;
    notifyListeners();
  }
}