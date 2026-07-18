import 'package:flutter/material.dart';

import '../../../utils/constants.dart';

/// Màn hình văn bản tĩnh dùng chung (Thỏa thuận người dùng, Chính sách quyền
/// riêng tư...).
class SimpleTextScreen extends StatelessWidget {
  final String title;
  final String content;

  const SimpleTextScreen({super.key, required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.dark,
        centerTitle: true,
        title: Text(
          title,
          style: const TextStyle(color: AppColors.dark, fontWeight: FontWeight.w600, fontSize: 17),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Text(
          content,
          style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.6),
        ),
      ),
    );
  }
}
