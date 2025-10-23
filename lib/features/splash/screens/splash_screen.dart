// lib/features/splash/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// THAY "ecommerce_app_demo" BẰNG TÊN PROJECT CỦA BẠN
import 'package:ecommerce_app_demo/routes/app_router.dart';
import 'package:ecommerce_app_demo/features/auth/providers/auth_provider.dart';
// import 'package:ecommerce_app_demo/features/cart/providers/cart_provider.dart'; // TẠM THỜI COMMENT/XÓA

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            final currentRouteName = ModalRoute.of(context)?.settings.name;
            if (authProvider.status == AuthStatus.authenticated) {
              // KHÔNG CẦN GỌI initializeCart nữa
              // Provider.of<CartProvider>(context, listen: false)
              //     .initializeCart(authToken: authProvider.token)
              //     .then((_) {
              if (mounted && currentRouteName != AppRouter.mainRoute) {
                Navigator.of(context).pushReplacementNamed(AppRouter.mainRoute);
              }
              // }).catchError((error) {
              //   print("SplashScreen: Error initializing cart after auto login: $error");
              //   if (mounted && currentRouteName != AppRouter.mainRoute) {
              //      Navigator.of(context).pushReplacementNamed(AppRouter.mainRoute);
              //   }
              // });
            } else if (authProvider.status == AuthStatus.unauthenticated ||
                authProvider.status == AuthStatus.error) {
              if (currentRouteName != AppRouter.loginRoute) {
                Navigator.of(context).pushReplacementNamed(AppRouter.loginRoute);
              }
            }
          }
        });
        return const Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [CircularProgressIndicator(), SizedBox(height: 20), Text('Đang tải...')],
            ),
          ),
        );
      },
    );
  }
}