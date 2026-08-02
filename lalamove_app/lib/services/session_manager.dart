import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';

/// Xử lý tập trung khi token hết hạn/không hợp lệ (HTTP 401/403 từ backend).
/// Xoá session cũ và tự động đưa người dùng về màn hình đăng nhập, tránh lặp
/// lại các lỗi "Invalid or expired token" ở nhiều API khác nhau.
class SessionManager {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static bool _isHandling = false;

  static bool isAuthError(int statusCode) =>
      statusCode == 401 || statusCode == 403;

  static void showSnackBar({
    required String message,
    Color backgroundColor = AppColors.primary,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlayContext = navigatorKey.currentState?.overlay?.context;
    if (overlayContext == null) return;
    ScaffoldMessenger.of(overlayContext).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: duration,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static Future<void> handleSessionExpired() async {
    if (_isHandling) return;
    _isHandling = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(StorageKeys.tokenKey);
      await prefs.remove(StorageKeys.userKey);

      final navigator = navigatorKey.currentState;
      if (navigator == null) return;

      final overlayContext = navigator.overlay?.context;
      if (overlayContext != null) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(overlayContext).showSnackBar(
          const SnackBar(
            content: Text('Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại'),
            backgroundColor: AppColors.warning,
          ),
        );
      }

      navigator.pushNamedAndRemoveUntil('/login', (route) => false);
    } finally {
      _isHandling = false;
    }
  }
}
