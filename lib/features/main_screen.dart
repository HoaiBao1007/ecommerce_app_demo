// lib/features/main_screen.dart
import 'package:flutter/material.dart';
import 'home/screens/home_screen.dart'; // Trang chủ hiện tại của bạn
import 'categories/screens/categories_screen.dart';
import 'notifications/screens/notifications_screen.dart';
import 'profile/screens/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0; // Index của tab đang được chọn

  // Danh sách các trang (widget) tương ứng với các tab
  static List<Widget> _widgetOptions = <Widget>[
    const HomeScreen(), // Tab 0: Trang chủ (sản phẩm)
    const CategoriesScreen(), // Tab 1: Danh mục
    const NotificationsScreen(), // Tab 2: Thông báo
    ProfileScreen(), // Tab 3: Tài khoản
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar sẽ được quản lý bởi từng màn hình con (_widgetOptions[_selectedIndex])
      // nếu mỗi màn hình con có AppBar riêng. Hoặc bạn có thể có một AppBar chung ở đây.
      // Hiện tại, các màn hình con (Categories, Notifications, Profile) đã có AppBar riêng.
      // HomeScreen cũng sẽ có AppBar riêng (sẽ tùy chỉnh sau).
      body: IndexedStack( // IndexedStack giữ trạng thái của các tab khi chuyển đổi
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home), // Icon khi được chọn
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category_outlined),
            activeIcon: Icon(Icons.category),
            label: 'Danh mục',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none_outlined),
            activeIcon: Icon(Icons.notifications),
            label: 'Thông báo',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Tôi',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).primaryColor, // Màu của item được chọn
        unselectedItemColor: Colors.grey[600], // Màu của item không được chọn
        showUnselectedLabels: true, // Hiển thị label cho cả item không được chọn
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed, // Để hiển thị tất cả label nếu có nhiều item
        // backgroundColor: Colors.white, // Bạn có thể tùy chỉnh màu nền
        elevation: 5.0, // Độ nổi của thanh
      ),
    );
  }
}