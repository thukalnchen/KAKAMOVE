import 'package:flutter/material.dart';

import '../../../utils/constants.dart';
import '../../../utils/tr.dart';

/// Màn hình "Xác nhận số điện thoại" khi người dùng muốn đổi số di động.
/// Chưa nối OTP thật ở backend nên "Lấy mã xác minh"/"Xác nhận" chỉ mô phỏng.
class PhoneVerificationScreen extends StatefulWidget {
  final String phone;

  const PhoneVerificationScreen({super.key, required this.phone});

  @override
  State<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
  final TextEditingController _codeController = TextEditingController();

  bool get _canConfirm => _codeController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _sendCode() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(context, 'Đã gửi mã xác minh tới ${widget.phone}',
              'Verification code sent to ${widget.phone}'),
        ),
      ),
    );
  }

  void _confirm() {
    if (!_canConfirm) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(context, 'Tính năng đổi số điện thoại đang được phát triển',
              'The phone number change feature is under development'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const borderColor = Color(0xFFE5E5E5);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.dark,
        centerTitle: true,
        title: Text(
          tr(context, 'Xác nhận số điện thoại', 'Verify phone number'),
          style: const TextStyle(
            color: AppColors.dark,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFFF5F5F7),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Text(
                  tr(context, 'Số điện thoại', 'Phone number'),
                  style: const TextStyle(fontSize: 14, color: AppColors.grey),
                ),
                const Spacer(),
                Text(
                  widget.phone,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: tr(context, 'Xác nhận mã của bạn', 'Enter your verification code'),
                    hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: borderColor),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: _sendCode,
                  child: Text(
                    tr(context, 'Lấy mã xác minh', 'Get verification code'),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _canConfirm ? _confirm : null,
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: const Color(0xFFF0F0F0),
                      foregroundColor: Colors.white,
                      disabledForegroundColor: const Color(0xFFA8A8A8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      tr(context, 'Xác nhận', 'Confirm'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  tr(
                    context,
                    'Sau khi cập nhật, mọi thông tin tài khoản vẫn không thay '
                        'đổi ngoại trừ số điện thoại. Số di động hiện tại sẽ trở '
                        'nên không hợp lệ và bạn cần đăng nhập bằng số mới',
                    'After updating, all account information stays the same except '
                        'your phone number. Your current mobile number will no longer '
                        'be valid and you will need to sign in with the new number',
                  ),
                  style: TextStyle(fontSize: 12.5, color: Colors.grey[500], height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
