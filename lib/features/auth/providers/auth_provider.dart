// lib/features/auth/providers/auth_provider.dart
import 'package:flutter/material.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../models/login_request_model.dart';
import '../models/register_request_model.dart';
// Import LoginResponseModel if you need to access its structure here,
// though often the token is the main piece of data managed by AuthProvider directly.

enum AuthStatus {
  uninitialized,    // Trạng thái khởi tạo, chưa kiểm tra token
  authenticated,    // Đã xác thực
  unauthenticated,  // Chưa xác thực
  loading,          // Đang xử lý (đăng nhập, đăng ký)
  error,            // Có lỗi xảy ra
}

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  AuthStatus _status = AuthStatus.uninitialized;
  String? _token;
  String? _errorMessage;
  // You could also store user information here if needed after login/registration

  AuthStatus get status => _status;
  String? get token => _token;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  AuthProvider() {
    _tryAutoLogin(); // Tự động kiểm tra đăng nhập khi AuthProvider được khởi tạo
  }

  Future<void> _tryAutoLogin() async {
    _status = AuthStatus.loading;
    notifyListeners();

    final storedToken = await _storageService.getAuthToken();
    if (storedToken != null && storedToken.isNotEmpty) {
      // TODO: Optional - Validate token with backend (e.g., using introspect API)
      // For this demo, we'll assume a stored token is valid.
      // If you have an introspect API (like POST /user/auth/introspect),
      // you would call it here. If valid, set authenticated. If not, clear token and set unauthenticated.
      // For simplicity now:
      _token = storedToken;
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> register(RegisterRequestModel data) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      // API đăng ký của bạn trả về thông tin người dùng, không phải token
      // Chúng ta không lưu token ở bước này
      await _apiService.registerUser(data);
      _status = AuthStatus.unauthenticated; // Sau khi đăng ký, người dùng cần đăng nhập
      notifyListeners();
      return true; // Đăng ký thành công
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.error;
      notifyListeners();
      return false; // Đăng ký thất bại
    }
  }

  Future<bool> login(LoginRequestModel data) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final loginResponse = await _apiService.loginUser(data);
      if (loginResponse.result.token.isNotEmpty && loginResponse.result.authenticated) {
        _token = loginResponse.result.token;
        await _storageService.saveAuthToken(_token!);
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true; // Đăng nhập thành công
      } else {
        _errorMessage = 'Login failed: Invalid token or not authenticated.';
        _status = AuthStatus.error; // Hoặc unauthenticated nếu không có lỗi cụ thể từ server
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.error;
      notifyListeners();
      return false; // Đăng nhập thất bại
    }
  }

  Future<void> logout() async {
    _status = AuthStatus.loading;
    notifyListeners();

    // TODO: Optional - Call backend logout API if available and needed
    // final currentToken = await _storageService.getAuthToken();
    // if (currentToken != null) {
    //   try {
    //     // await _apiService.logoutUser(currentToken); // Giả sử có hàm này trong ApiService
    //   } catch (e) {
    //     // Handle error during API logout, but proceed with client-side logout
    //     print("Error calling backend logout: $e");
    //   }
    // }

    _token = null;
    await _storageService.deleteAuthToken();
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}