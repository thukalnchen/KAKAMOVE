import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/auth_provider.dart';
import '../../../providers/language_provider.dart';
import '../../../services/app_settings_store.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';
import 'business_profile_screen.dart';
import 'change_password_screen.dart';
import 'emergency_contact_screen.dart';
import 'language_screen.dart';
import 'notification_settings_screen.dart';
import 'passkeys_screen.dart';
import 'security_screen.dart';

/// "Cài đặt khác" mở từ Drawer.
class OtherSettingsScreen extends StatefulWidget {
  const OtherSettingsScreen({super.key});

  @override
  State<OtherSettingsScreen> createState() => _OtherSettingsScreenState();
}

class _OtherSettingsScreenState extends State<OtherSettingsScreen> {
  String _maskEmail(String email) {
    if (email.isEmpty) return '';
    final atIndex = email.indexOf('@');
    if (atIndex <= 1) return email;
    final local = email.substring(0, atIndex);
    final domain = email.substring(atIndex);
    final masked = '${local[0]}${'*' * (local.length - 1)}';
    return '$masked$domain';
  }

  Future<void> _openReceiptEmailSheet(String? currentEmail) async {
    final controller = TextEditingController(
      text: AppSettingsStore.receiptEmail ?? currentEmail ?? '',
    );
    bool setAsLoginEmail = true;

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(sheetContext, 'Cập nhật email nhận biên lai điện tử',
                    'Update e-receipt email'),
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.dark),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                onChanged: (_) => setSheetState(() {}),
                decoration: InputDecoration(
                  suffixIcon: controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18, color: AppColors.grey),
                          onPressed: () {
                            controller.clear();
                            setSheetState(() {});
                          },
                        )
                      : null,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: setAsLoginEmail,
                      activeColor: AppColors.primary,
                      onChanged: (v) => setSheetState(() => setAsLoginEmail = v ?? true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tr(sheetContext, 'Đặt làm email đăng nhập', 'Set as login email'),
                      style: const TextStyle(fontSize: 14, color: AppColors.dark),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: controller.text.trim().isNotEmpty
                      ? () => Navigator.pop(sheetContext, controller.text.trim())
                      : null,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: const Color(0xFFF0F0F0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    tr(sheetContext, 'Cập nhật email', 'Update email'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (result != null && result.isNotEmpty && mounted) {
      setState(() => AppSettingsStore.receiptEmail = result);
    }
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(context, 'Tính năng đang được phát triển', 'Feature coming soon'),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr(dialogContext, 'Xác nhận đăng xuất', 'Confirm logout')),
        content: Text(
          tr(dialogContext, 'Bạn có chắc chắn muốn đăng xuất?',
              'Are you sure you want to log out?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr(dialogContext, 'Hủy', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr(dialogContext, 'Đăng xuất', 'Log out')),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final authProvider = context.read<AuthProvider>();
      await authProvider.logout();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final languageName =
        context.watch<LanguageProvider>().isVietnamese ? 'Tiếng Việt' : 'English';
    final receiptEmail = AppSettingsStore.receiptEmail ?? user?.email ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.dark,
        centerTitle: true,
        title: Text(
          tr(context, 'Cài đặt khác', 'Other settings'),
          style: const TextStyle(
              color: AppColors.dark, fontWeight: FontWeight.w600, fontSize: 17),
        ),
      ),
      body: ListView(
        children: [
          _sectionHeader(tr(context, 'Tài khoản', 'Account')),
          _card([
            _menuTile(
              title: tr(context, 'Thiết lập mật khẩu đăng nhập', 'Set login password'),
              subtitle: tr(
                context,
                'Bạn hãy bấm vào đây để thay đổi mật khẩu',
                'Tap here to change your password',
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
              ),
            ),
            _divider(),
            _menuTile(
              title: 'Passkeys',
              subtitle: tr(
                context,
                'Thiết lập hoặc quản lý passkeys của bạn để đăng nhập an toàn và liền mạch hơn',
                'Set up or manage passkeys for safer, smoother sign-in',
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PasskeysScreen()),
              ),
            ),
            _divider(),
            _menuTile(
              title: tr(context, 'Liên hệ khẩn cấp', 'Emergency contacts'),
              subtitle: tr(
                context,
                'Chọn người thân để nhận cảnh báo khẩn cấp qua SMS',
                'Choose a contact to receive emergency SMS alerts',
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EmergencyContactScreen()),
              ),
            ),
            _divider(),
            _menuTile(
              title: tr(
                context,
                'Thêm Hồ sơ Doanh nghiệp Miễn phí',
                'Add a free Business Profile',
              ),
              subtitle: tr(
                context,
                'Quyền truy cập vào báo cáo hàng tháng, bảng phân tích, dùng chung tài khoản thanh toán và nhiều tính năng khác.',
                'Access monthly reports, analytics, shared payment accounts and more.',
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BusinessProfileScreen()),
              ),
            ),
          ]),
          _sectionHeader(tr(context, 'Thiết lập', 'Settings')),
          _card([
            _switchTile(
              title: tr(context, 'Gửi Biên Lai Qua Email', 'Email receipts'),
              subtitle: receiptEmail.isNotEmpty ? _maskEmail(receiptEmail) : null,
              value: AppSettingsStore.sendReceiptEnabled,
              onChanged: (v) => setState(() => AppSettingsStore.sendReceiptEnabled = v),
              onTap: () => _openReceiptEmailSheet(user?.email),
            ),
            _divider(),
            _switchTile(
              title: tr(context, 'Kiểm chứng đơn giao hàng', 'Delivery verification'),
              subtitle: tr(
                context,
                'Nhận chữ ký hoặc hình ảnh kiểm chứng khi giao hàng',
                'Get a signature or photo proof on delivery',
              ),
              value: AppSettingsStore.deliveryVerificationEnabled,
              onChanged: (v) =>
                  setState(() => AppSettingsStore.deliveryVerificationEnabled = v),
            ),
            _divider(),
            _menuTile(
              title: tr(context, 'Ngôn ngữ', 'Language'),
              subtitle: languageName,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LanguageScreen()),
              ),
            ),
            _divider(),
            _menuTile(
              title: tr(context, 'Thông báo', 'Notifications'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
              ),
            ),
          ]),
          _sectionHeader(tr(context, 'Về Lalamove', 'About Lalamove')),
          _card([
            _menuTile(
              title: tr(context, 'BẢO MẬT', 'SECURITY'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SecurityScreen()),
              ),
            ),
            _divider(),
            _menuTile(
              title: tr(context, 'Bảng Giá Niêm Yết', 'Price list'),
              onTap: _showComingSoon,
            ),
            _divider(),
            _menuTile(
              title: tr(context, 'Về Lalamove', 'About Lalamove'),
              subtitle: 'v 1.0.0',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Lalamove',
                applicationVersion: '1.0.0',
              ),
            ),
          ]),
          const SizedBox(height: 24),
          Center(
            child: TextButton(
              onPressed: _logout,
              child: Text(
                tr(context, 'Đăng xuất', 'Log out'),
                style: const TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 13, color: AppColors.grey, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      color: Colors.white,
      child: Column(children: children),
    );
  }

  Widget _divider() => const Divider(height: 1, indent: 20, endIndent: 20);

  Widget _menuTile({
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, color: AppColors.dark)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12.5, color: Colors.grey[500], height: 1.3),
                    ),
                  ],
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.chevron_right, color: AppColors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _switchTile({
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, color: AppColors.dark)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontSize: 12.5, color: Colors.grey[500])),
                  ],
                ],
              ),
            ),
            Switch(
              value: value,
              activeThumbColor: AppColors.primary,
              onChanged: onChanged,
            ),
            if (onTap != null) const Icon(Icons.chevron_right, color: AppColors.grey),
          ],
        ),
      ),
    );
  }
}
