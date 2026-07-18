import 'package:flutter/material.dart';

import '../../../utils/constants.dart';
import '../../../utils/tr.dart';
import 'simple_text_screen.dart';

const String _kTermsContent = '''
Bằng việc sử dụng ứng dụng Lalamove, bạn đồng ý tuân thủ các điều khoản và
điều kiện được quy định. Chúng tôi có thể cập nhật thỏa thuận này theo thời
gian để phù hợp với các quy định pháp luật và cải thiện trải nghiệm người
dùng. Vui lòng đọc kỹ trước khi tiếp tục sử dụng dịch vụ.

Nội dung chi tiết sẽ được cập nhật đầy đủ trong phiên bản tiếp theo.
''';

const String _kTermsContentEn = '''
By using the Lalamove app, you agree to comply with the terms and conditions
set forth herein. We may update this agreement over time to comply with
applicable laws and improve your experience. Please read carefully before
continuing to use the service.

Full details will be updated in a future release.
''';

const String _kPrivacyContent = '''
Chúng tôi tôn trọng và bảo vệ quyền riêng tư của bạn. Thông tin cá nhân được
thu thập chỉ nhằm mục đích cung cấp và cải thiện dịch vụ giao hàng, không
chia sẻ cho bên thứ ba khi không có sự đồng ý của bạn, trừ trường hợp pháp
luật yêu cầu.

Nội dung chi tiết sẽ được cập nhật đầy đủ trong phiên bản tiếp theo.
''';

const String _kPrivacyContentEn = '''
We respect and protect your privacy. Personal information is collected only
to provide and improve delivery services and is not shared with third parties
without your consent, except where required by law.

Full details will be updated in a future release.
''';

/// Màn hình "BẢO MẬT" trong Cài đặt khác.
class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr(dialogContext, 'Xóa tài khoản', 'Delete account')),
        content: Text(
          tr(
            dialogContext,
            'Bạn có chắc chắn muốn xóa tài khoản? Hành động này không thể hoàn tác.',
            'Are you sure you want to delete your account? This action cannot be undone.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr(dialogContext, 'Hủy', 'Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              tr(dialogContext, 'Xóa', 'Delete'),
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(context, 'Tính năng xóa tài khoản đang được phát triển', 'Account deletion is coming soon'),
          ),
        ),
      );
    }
  }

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
          tr(context, 'BẢO MẬT', 'SECURITY'),
          style: const TextStyle(color: AppColors.dark, fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      body: ListView(
        children: [
          const Divider(height: 1),
          ListTile(
            title: Text(tr(context, 'Thỏa thuận người dùng', 'User agreement')),
            trailing: const Icon(Icons.chevron_right, color: AppColors.grey),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SimpleTextScreen(
                  title: tr(context, 'Thỏa thuận người dùng', 'User agreement'),
                  content: tr(context, _kTermsContent, _kTermsContentEn),
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            title: Text(tr(context, 'Chính Sách Quyền Riêng Tư', 'Privacy policy')),
            trailing: const Icon(Icons.chevron_right, color: AppColors.grey),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SimpleTextScreen(
                  title: tr(context, 'Chính Sách Quyền Riêng Tư', 'Privacy policy'),
                  content: tr(context, _kPrivacyContent, _kPrivacyContentEn),
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            title: Text(
              tr(context, 'Xóa Tài Khoản', 'Delete account'),
              style: const TextStyle(color: AppColors.danger),
            ),
            trailing: const Icon(Icons.chevron_right, color: AppColors.danger),
            onTap: () => _confirmDeleteAccount(context),
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }
}
