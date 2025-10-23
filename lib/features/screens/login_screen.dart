// lib/features/auth/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ĐẢM BẢO TÊN PROJECT "ecommerce_app_demo" LÀ CHÍNH XÁC THEO pubspec.yaml
import 'package:ecommerce_app_demo/features/auth/providers/auth_provider.dart';
import 'package:ecommerce_app_demo/features/auth/models/login_request_model.dart';
import 'package:ecommerce_app_demo/routes/app_router.dart';
// Tạm thời comment lại import CartProvider để giải quyết lỗi hiện tại trước
// import 'package:ecommerce_app_demo/features/cart/providers/cart_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  // PHƯƠNG THỨC BẮT BUỘC PHẢI CÓ CHO STATEFULWIDGET
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    // Đảm bảo _formKey.currentState không null trước khi gọi validate()
    if (_formKey.currentState?.validate() ?? false) {
      final username = _usernameController.text;
      final password = _passwordController.text;
      final requestModel = LoginRequestModel(username: username, password: password);

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.login(requestModel);

      if (mounted) { // Kiểm tra widget còn trong widget tree không
        if (success && authProvider.token != null) {
          // Tạm thời comment lại phần gọi CartProvider để tập trung sửa lỗi này
          // await Provider.of<CartProvider>(context, listen: false).initializeCart(authToken: authProvider.token);

          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRouter.mainRoute, // Điều hướng đến MainScreen (chứa BottomNav)
                (route) => false, // Xóa tất cả các route trước đó
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(authProvider.errorMessage ?? 'Đăng nhập thất bại. Vui lòng thử lại.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lắng nghe trạng thái loading từ AuthProvider
    final authProvider = Provider.of<AuthProvider>(context); // listen: true (default)

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đăng Nhập'),
        centerTitle: true,
        automaticallyImplyLeading: false, // Ẩn nút back nếu đây là màn hình đầu sau splash
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Chào mừng trở lại!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 30),
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Tên đăng nhập',
                    hintText: 'Nhập tên đăng nhập của bạn',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập tên đăng nhập';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu',
                    hintText: 'Nhập mật khẩu của bạn',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                  ),
                  obscureText: !_isPasswordVisible,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập mật khẩu';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),
                if (authProvider.status == AuthStatus.loading)
                  const Center(child: CircularProgressIndicator())
                else
                  ElevatedButton(
                    onPressed: _submitLogin, // Sửa thành gọi hàm _submitLogin
                    child: const Text('Đăng Nhập'),
                  ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Chưa có tài khoản?"),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushNamed(AppRouter.registerRoute);
                      },
                      child: const Text('Đăng ký ngay'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}