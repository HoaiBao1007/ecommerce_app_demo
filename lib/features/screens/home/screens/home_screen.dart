// lib/features/home/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../routes/app_router.dart';
import '../../../auth/providers/auth_provider.dart';
import 'package:ecommerce_app_demo/routes/app_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trang Chủ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Đăng xuất',
            onPressed: () async {
              await authProvider.logout();
              // Sau khi logout, AuthProvider sẽ cập nhật trạng thái
              // và SplashScreen (hoặc một listener ở App widget) sẽ điều hướng về Login
              // Hoặc có thể điều hướng trực tiếp:
              if (context.mounted) { // Kiểm tra widget còn trong tree không
                Navigator.of(context).pushNamedAndRemoveUntil(AppRouter.loginRoute, (route) => false);
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Chào mừng bạn đã đăng nhập!',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            Text(
              'Token của bạn (chỉ để demo): ${authProvider.token?.substring(0, authProvider.token != null && authProvider.token!.length > 30 ? 30 : (authProvider.token?.length ?? 0))}...',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            // TODO: Hiển thị danh sách sản phẩm ở đây sau này
          ],
        ),
      ),
    );
  }
}