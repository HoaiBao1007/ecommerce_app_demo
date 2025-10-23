// lib/routes/app_router.dart
import 'package:ecommerce_app_demo/features/screens/login_screen.dart';
import 'package:ecommerce_app_demo/features/screens/register_screen.dart';
import 'package:flutter/material.dart';

// Đảm bảo các import này đúng với tên project và vị trí file của bạn
import 'package:ecommerce_app_demo/features/splash/screens/splash_screen.dart';
import 'package:ecommerce_app_demo/features/auth/screens/login_screen.dart';
import 'package:ecommerce_app_demo/features/auth/screens/register_screen.dart';
import 'package:ecommerce_app_demo/features/main_screen.dart';
import 'package:ecommerce_app_demo/features/product/screens/product_detail_screen.dart';


class AppRouter {
  static const String splashRoute = '/';
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String mainRoute = '/main';
  static const String productDetailRoute = '/product-detail';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    // print('Navigating to route: ${settings.name}'); // Bỏ comment để debug route

    switch (settings.name) {
      case splashRoute:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case loginRoute:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case registerRoute:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case mainRoute:
        return MaterialPageRoute(builder: (_) => const MainScreen());
      case productDetailRoute:
        final productId = settings.arguments as int?;
        if (productId != null) {
          return MaterialPageRoute(
            builder: (_) => ProductDetailScreen(productId: productId),
          );
        }
        // Nếu không có productId, trả về màn hình lỗi
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Lỗi Sản Phẩm')),
            body: const Center(child: Text('Không có ID sản phẩm được cung cấp.')),
          ),
        );
      default:
      // SỬA LỖI Ở ĐÂY: Cung cấp lại hàm builder
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Lỗi Điều Hướng')),
            body: Center(
              child: Text('Không tìm thấy route cho: ${settings.name ?? "không xác định"}'),
            ),
          ),
        );
    }
  }
}