// lib/app.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import provider
import 'features/auth/providers/auth_provider.dart'; // Import AuthProvider
import 'features/splash/screens/splash_screen.dart'; // Import Splash Screen
import 'features/auth/screens/login_screen.dart'; // Import Login Screen
import 'features/home/screens/home_screen.dart'; // Import Home Screen
import 'routes/app_router.dart'; // Import AppRouter

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-commerce Demo',
      debugShowCheckedModeBanner: false, // Tắt banner debug
      theme: ThemeData(
        primarySwatch: Colors.teal, // Màu chủ đạo cơ bản
        visualDensity: VisualDensity.adaptivePlatformDensity,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal, // Màu nền nút
            foregroundColor: Colors.white, // Màu chữ nút
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            textStyle: const TextStyle(fontSize: 16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: const BorderSide(color: Colors.teal, width: 2.0),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        ),
      ),
      // home: SplashScreen(), // Chúng ta sẽ dùng onGenerateRoute để xử lý logic khởi đầu
      onGenerateRoute: AppRouter.generateRoute,
      initialRoute: AppRouter.splashRoute, // Route khởi đầu là splash screen
    );
  }
}