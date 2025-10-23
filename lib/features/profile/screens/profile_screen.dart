// lib/features/profile/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// THAY "ecommerce_app_demo" BẰNG TÊN PROJECT CỦA BẠN
import 'package:ecommerce_app_demo/features/auth/providers/auth_provider.dart';
import 'package:ecommerce_app_demo/routes/app_router.dart';
import 'package:ecommerce_app_demo/features/product/providers/product_provider.dart';
// import 'package:ecommerce_app_demo/features/cart/providers/cart_provider.dart'; // TẠM THỜI COMMENT/XÓA

class ProfileScreen extends StatelessWidget { /* ... */
  // ... (_buildProfileOption giữ nguyên) ...
  Widget _buildProfileOption(BuildContext context, {
    required IconData icon, required String title, required VoidCallback onTap, Color? iconColor,
  }) { return ListTile(leading: Icon(icon, color: iconColor ?? Theme.of(context).primaryColor), title: Text(title), trailing: const Icon(Icons.arrow_forward_ios, size: 16), onTap: onTap); }


  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: const Text('Tài Khoản Của Tôi'), centerTitle: true, automaticallyImplyLeading: false),
      body: ListView(
        children: <Widget>[
          // ... (Phần thông tin user, các _buildProfileOption khác giữ nguyên) ...
          Container(padding: const EdgeInsets.all(20.0), color: Theme.of(context).primaryColor.withOpacity(0.1), child: Row(children: [const CircleAvatar(radius: 35, backgroundColor: Colors.grey, child: Icon(Icons.person, size: 40, color: Colors.white)), const SizedBox(width: 15), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(authProvider.token != null ? "Người dùng ABC" : "Khách", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))])])), const Divider(height: 1),


          Padding(
            padding: const EdgeInsets.all(20.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Đăng Xuất'),
              onPressed: () async {
                // KHÔNG CẦN GỌI clearCartData nữa
                // Provider.of<CartProvider>(context, listen: false).clearCartData();
                Provider.of<ProductProvider>(context, listen: false).clearProductsAndCategories();
                await authProvider.logout();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(AppRouter.loginRoute, (route) => false);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent[100], foregroundColor: Colors.red[700], padding: const EdgeInsets.symmetric(vertical: 15)),
            ),
          ),
        ],
      ),
    );
  }
}