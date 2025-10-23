// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart'; // Widget MyApp

// THAY "ecommerce_app_demo" BẰNG TÊN PROJECT CỦA BẠN NẾU KHÁC
import 'package:ecommerce_app_demo/features/auth/providers/auth_provider.dart';
import 'package:ecommerce_app_demo/features/product/providers/product_provider.dart';
// import 'package:ecommerce_app_demo/features/cart/providers/cart_provider.dart'; // TẠM THỜI COMMENT/XÓA DÒNG NÀY

void main() {
  // WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        // ChangeNotifierProvider(create: (_) => CartProvider()), // TẠM THỜI COMMENT/XÓA DÒNG NÀY
      ],
      child: const MyApp(),
    ),
  );
}