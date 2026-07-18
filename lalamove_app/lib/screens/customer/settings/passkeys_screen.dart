import 'package:flutter/material.dart';

import '../../../utils/constants.dart';
import '../../../utils/tr.dart';

/// Giới thiệu tính năng Passkey — chưa có backend WebAuthn nên nút chỉ hiện
/// thông báo "đang phát triển".
class PasskeysScreen extends StatelessWidget {
  const PasskeysScreen({super.key});

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr(context, 'Tính năng Passkey đang được phát triển', 'Passkey is coming soon')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.dark,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildIllustration(),
            const SizedBox(height: 28),
            Text(
              tr(context, 'Bạn cảm thấy mệt mỏi vì phải nhớ mật khẩu?', 'Tired of remembering passwords?'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              tr(
                context,
                'Chuyển sang Passkey bảo mật tài khoản để đăng nhập bằng khuôn '
                'mặt hoặc dấu vân tay. Bạn không cần ghi nhớ mật khẩu. Chỉ mất '
                'vài giây để thiết lập.',
                'Switch to Passkey for secure sign-in with your face or fingerprint. '
                'No password to remember. Setup takes just a few seconds.',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.4),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => _showComingSoon(context),
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  tr(context, 'Thiết lập Passkey', 'Set up Passkey'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    return SizedBox(
      width: 160,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 6,
            bottom: 0,
            child: _buildPersonIcon(const Color(0xFFF6A623)),
          ),
          Positioned(
            right: 6,
            bottom: 0,
            child: _buildPersonIcon(const Color(0xFFEF4444)),
          ),
          Positioned(
            top: 0,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFF6B4FBB),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.shield, color: Colors.white, size: 30),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonIcon(Color color) {
    return Container(
      width: 52,
      height: 90,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.topCenter,
      padding: const EdgeInsets.only(top: 10),
      child: const Icon(Icons.smartphone, color: Colors.white, size: 22),
    );
  }
}
