import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/auth_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';

/// "Thiết lập mật khẩu đăng nhập" — do người dùng đã xác thực qua JWT nên
/// chỉ cần nhập mật khẩu mới, không cần nhập lại mật khẩu cũ.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  bool _obscure = true;
  bool _isSubmitting = false;

  bool get _hasMinLength =>
      _passwordController.text.length >= 8 && _passwordController.text.length <= 32;
  bool get _hasDigit => RegExp(r'[0-9]').hasMatch(_passwordController.text);
  bool get _hasLetterOrSymbol =>
      RegExp(r'[^0-9\s]').hasMatch(_passwordController.text);

  bool get _isValid =>
      _passwordController.text.isNotEmpty &&
      _hasMinLength &&
      _hasDigit &&
      _hasLetterOrSymbol;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_isValid || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    final authProvider = context.read<AuthProvider>();
    final ok = await authProvider.changePassword(_passwordController.text);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(context, 'Đổi mật khẩu thành công', 'Password updated successfully')),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? tr(context, 'Đổi mật khẩu thất bại', 'Failed to update password')),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Widget _buildRequirement(String text, bool met) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Icon(
              Icons.circle,
              size: 6,
              color: met ? AppColors.success : AppColors.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: met ? AppColors.success : AppColors.grey,
              ),
            ),
          ),
        ],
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
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(context, 'Nhập mật khẩu mới', 'Enter new password'),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _passwordController,
              obscureText: _obscure,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: tr(context, 'Mật khẩu', 'Password'),
                hintStyle: const TextStyle(color: AppColors.grey, fontSize: 15),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: AppColors.grey,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFE5E5E5)),
                ),
                border: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFE5E5E5)),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.primary),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildRequirement(tr(context, '8-32 kí tự', '8–32 characters'), _hasMinLength),
            _buildRequirement(tr(context, 'Ít nhất 1 chữ số (0-9)', 'At least 1 number (0–9)'), _hasDigit),
            _buildRequirement(
              tr(context, 'Ít nhất 1 chữ cái hoặc kí tự đặc biệt (a-z, A-Z, !@#...)', 'At least 1 letter or symbol (a-z, A-Z, !@#...)'),
              _hasLetterOrSymbol,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isValid && !_isSubmitting ? _submit : null,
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
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Text(
                        tr(context, 'Đặt lại mật khẩu', 'Reset password'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
