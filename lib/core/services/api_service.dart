// lib/core/services/api_service.dart
import 'dart:convert';
import 'package:ecommerce_app_demo/features/models/product_model.dart';
import 'package:http/http.dart' as http;

// THAY "ecommerce_app_demo" BẰNG TÊN PROJECT CỦA BẠN
import 'package:ecommerce_app_demo/core/constants/api_constants.dart';
import 'package:ecommerce_app_demo/features/auth/models/register_request_model.dart';
import 'package:ecommerce_app_demo/features/auth/models/register_response_model.dart';
import 'package:ecommerce_app_demo/features/auth/models/login_request_model.dart';
import 'package:ecommerce_app_demo/features/auth/models/login_response_model.dart';
import 'package:ecommerce_app_demo/features/product/models/product_model.dart';
import 'package:ecommerce_app_demo/features/product/models/category_model.dart';
import 'package:ecommerce_app_demo/core/services/storage_service.dart';

class ApiService {
  final StorageService _storageService = StorageService();

  Future<Map<String, String>> _getHeaders({bool requiresAuth = false, String? providedToken}) async {
    final headers = {'Content-Type': 'application/json; charset=UTF-8'};
    if (requiresAuth) {
      String? authToken = providedToken ?? await _storageService.getAuthToken();
      if (authToken != null && authToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $authToken';
      } else {
        print('ApiService: Warning - Auth required but no token found.');
      }
    }
    return headers;
  }

  // --- AUTH METHODS ---
  Future<RegisterResponseModel> registerUser(RegisterRequestModel data) async {
    final Uri uri = Uri.parse(ApiConstants.userBaseUrl + ApiConstants.registerEndpoint);
    try {
      final response = await http.post(uri, headers: await _getHeaders(), body: jsonEncode(data.toJson()));
      if (response.statusCode == 200 || response.statusCode == 201) {
        return RegisterResponseModel.fromJson(jsonDecode(response.body));
      }
      throw Exception('Failed to register. Status: ${response.statusCode}, Body: ${response.body}');
    } catch (e) {
      throw Exception('Error during registration: ${e.toString()}');
    }
  }

  Future<LoginResponseModel> loginUser(LoginRequestModel data) async {
    final Uri uri = Uri.parse(ApiConstants.userBaseUrl + ApiConstants.loginEndpoint);
    try {
      final response = await http.post(uri, headers: await _getHeaders(), body: jsonEncode(data.toJson()));
      if (response.statusCode == 200) {
        return LoginResponseModel.fromJson(jsonDecode(response.body));
      }
      throw Exception('Failed to login. Status: ${response.statusCode}, Body: ${response.body}');
    } catch (e) {
      throw Exception('Error during login: ${e.toString()}');
    }
  }

  // --- PRODUCT METHODS ---
  Future<List<ProductModel>> getProducts({String? keyword, int? categoryId}) async {
    final Uri parsedProductBaseUrl = Uri.parse(ApiConstants.productBaseUrl);
    final String authority = parsedProductBaseUrl.authority;
    final String basePath = parsedProductBaseUrl.path;
    final String unencodedPath = basePath + ApiConstants.productsEndpoint;
    Map<String, String> queryParams = {};
    if (keyword != null && keyword.isNotEmpty) queryParams['keyword'] = keyword;
    if (categoryId != null) queryParams['categoryId'] = categoryId.toString();
    final Uri uri = Uri.http(authority, unencodedPath, queryParams.isEmpty ? null : queryParams);
    print('ApiService: Fetching products from: $uri');
    try {
      final response = await http.get(uri, headers: await _getHeaders());
      print('ApiService: Products response status: ${response.statusCode}');
      print('ApiService: Raw products response body: ${response.body}');
      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);
        if (decodedBody is Map<String, dynamic> && decodedBody.containsKey('content') && decodedBody['content'] is List) {
          return (decodedBody['content'] as List).map((item) => ProductModel.fromJson(item as Map<String, dynamic>)).toList();
        } else if (decodedBody is List) {
          return decodedBody.map((item) => ProductModel.fromJson(item as Map<String, dynamic>)).toList();
        }
        throw Exception('Products API returned unexpected data structure. Body: ${response.body}');
      }
      throw Exception('Failed to load products. Status: ${response.statusCode}, Body: ${response.body}');
    } catch (e) {
      throw Exception('Error fetching products: ${e.toString()}');
    }
  }

  Future<ProductModel> getProductById(int productId) async {
    final Uri uri = Uri.parse('${ApiConstants.productBaseUrl}${ApiConstants.productDetailEndpoint}$productId');
    try {
      final response = await http.get(uri, headers: await _getHeaders());
      if (response.statusCode == 200) {
        return ProductModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      }
      throw Exception('Failed to load product details. Status: ${response.statusCode}, Body: ${response.body}');
    } catch (e) {
      throw Exception('Error fetching product details: ${e.toString()}');
    }
  }

  // --- CATEGORY METHODS ---
  Future<List<CategoryModel>> getCategories() async {
    final Uri uri = Uri.parse(ApiConstants.productBaseUrl + ApiConstants.categoriesEndpoint);
    try {
      final response = await http.get(uri, headers: await _getHeaders());
      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);
        if (decodedBody is Map<String, dynamic> && decodedBody.containsKey('content') && decodedBody['content'] is List) {
          return (decodedBody['content'] as List).map((item) => CategoryModel.fromJson(item as Map<String, dynamic>)).toList();
        } else if (decodedBody is List) {
          return decodedBody.map((item) => CategoryModel.fromJson(item as Map<String, dynamic>)).toList();
        }
        throw Exception('Categories API returned unexpected data structure. Body: ${response.body}');
      }
      throw Exception('Failed to load categories. Status: ${response.statusCode}, Body: ${response.body}');
    } catch (e) {
      throw Exception('Error fetching categories: ${e.toString()}');
    }
  }
}