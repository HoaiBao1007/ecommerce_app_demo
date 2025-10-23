// lib/features/notifications/screens/notifications_screen.dart
import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông Báo'),
        automaticallyImplyLeading: false,
      ),
      body: const Center(
        child: Text('Đây là trang Thông Báo'),
      ),
    );
  }
}