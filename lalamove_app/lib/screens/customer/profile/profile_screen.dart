import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../providers/auth_provider.dart';
import '../../../services/profile_extra_store.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';
import 'business_field_screen.dart';
import 'email_update_screen.dart';
import 'phone_verification_screen.dart';

/// Màn hình "Thông tin cá nhân" mở từ Drawer (nhấn vào avatar/tên ở header).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _lastName = '';
  String _firstName = '';

  @override
  void initState() {
    super.initState();
    _loadNameParts();
  }

  void _loadNameParts() {
    final fullName =
        (context.read<AuthProvider>().user?.name ?? '').trim();
    if (fullName.isEmpty) {
      _lastName = '';
      _firstName = '';
      return;
    }
    final parts = fullName.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      _firstName = parts.first;
      _lastName = '';
    } else {
      _firstName = parts.last;
      _lastName = parts.sublist(0, parts.length - 1).join(' ');
    }
  }

  String _notUpdatedLabel(BuildContext context) =>
      tr(context, 'Chưa cập nhật', 'Not updated');

  String _maskPhone(BuildContext context, String phone) {
    if (phone.isEmpty) return _notUpdatedLabel(context);
    if (phone.length <= 7) return phone;
    final prefix = phone.substring(0, 5);
    final suffix = phone.substring(phone.length - 2);
    final stars = '*' * (phone.length - 7);
    return '$prefix$stars$suffix';
  }

  String _maskEmail(BuildContext context, String email) {
    if (email.isEmpty) return _notUpdatedLabel(context);
    final atIndex = email.indexOf('@');
    if (atIndex <= 1) return email;
    final local = email.substring(0, atIndex);
    final domain = email.substring(atIndex);
    final masked = '${local[0]}${'*' * (local.length - 1)}';
    return '$masked$domain';
  }

  Future<void> _editName({required bool isFirstName}) async {
    final title = isFirstName
        ? tr(context, 'Tên', 'First name')
        : tr(context, 'Họ', 'Last name');
    final current = isFirstName ? _firstName : _lastName;
    final controller = TextEditingController(text: current);

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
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
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, controller.text.trim()),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    tr(context, 'Cập nhật', 'Update'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (result == null || result.isEmpty || result == current) return;
    if (!mounted) return;

    setState(() {
      if (isFirstName) {
        _firstName = result;
      } else {
        _lastName = result;
      }
    });

    final authProvider = context.read<AuthProvider>();
    final fullName = [_lastName, _firstName]
        .where((s) => s.isNotEmpty)
        .join(' ');
    final ok = await authProvider.updateProfile(
      fullName,
      phone: authProvider.user?.phone,
      address: authProvider.user?.address,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? tr(context, 'Cập nhật thành công', 'Updated successfully')
              : tr(context, 'Cập nhật thất bại, thử lại sau', 'Update failed, please try again later'),
        ),
        backgroundColor: ok ? AppColors.success : AppColors.danger,
      ),
    );
  }

  Future<void> _openAvatarSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(sheetContext, 'Tải ảnh lên', 'Upload photo'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickAvatar(ImageSource.camera);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.camera_alt_outlined, color: AppColors.dark),
                      const SizedBox(width: 16),
                      Text(
                        tr(sheetContext, 'Chụp ảnh', 'Take photo'),
                        style: const TextStyle(fontSize: 15, color: AppColors.dark),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              InkWell(
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickAvatar(ImageSource.gallery);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.image_outlined, color: AppColors.dark),
                      const SizedBox(width: 16),
                      Text(
                        tr(sheetContext, 'Chọn từ album', 'Choose from gallery'),
                        style: const TextStyle(fontSize: 15, color: AppColors.dark),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickAvatar(ImageSource source) async {
    try {
      final XFile? file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => ProfileExtraStore.avatarBytes = bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(context, 'Không thể chọn ảnh, thử lại sau', 'Unable to select photo, please try again later'),
          ),
        ),
      );
    }
  }

  Future<void> _openPhoneVerification(String phone) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PhoneVerificationScreen(phone: phone),
      ),
    );
  }

  Future<void> _openEmailUpdate(String email) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EmailUpdateScreen(currentEmail: email),
      ),
    );
  }

  Future<void> _openBusinessField() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BusinessFieldScreen()),
    );
    if (result != null && mounted) {
      setState(() => ProfileExtraStore.businessField = result);
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, 'Xác nhận đăng xuất', 'Confirm sign out')),
        content: Text(tr(context, 'Bạn có chắc chắn muốn đăng xuất?', 'Are you sure you want to sign out?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr(context, 'Hủy', 'Cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr(context, 'Đăng xuất', 'Sign out')),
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

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.dark,
        centerTitle: true,
        title: Text(
          tr(context, 'Thông tin cá nhân', 'Personal information'),
          style: const TextStyle(
            color: AppColors.dark,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
      ),
      body: user == null
          ? Center(
              child: Text(
                tr(context, 'Không tìm thấy thông tin người dùng', 'User information not found'),
              ),
            )
          : ListView(
              children: [
                const SizedBox(height: 8),
                _buildAvatarRow(),
                const Divider(height: 1),
                _buildSimpleRow(
                  label: tr(context, 'Tên', 'First name'),
                  value: _firstName.isNotEmpty ? _firstName : _notUpdatedLabel(context),
                  onTap: () => _editName(isFirstName: true),
                ),
                const Divider(height: 1),
                _buildSimpleRow(
                  label: tr(context, 'Họ', 'Last name'),
                  value: _lastName.isNotEmpty ? _lastName : _notUpdatedLabel(context),
                  onTap: () => _editName(isFirstName: false),
                ),
                const Divider(height: 1),
                _buildPhoneRow(user.phone),
                const Divider(height: 1),
                _buildEmailRow(user.email),
                const Divider(height: 1),
                _buildSimpleRow(
                  label: tr(context, 'Lĩnh vực', 'Industry'),
                  value: BusinessFieldScreen.labelFor(context, ProfileExtraStore.businessField),
                  onTap: _openBusinessField,
                ),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _logout,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: const BorderSide(color: AppColors.danger),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        tr(context, 'Đăng xuất', 'Sign out'),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }

  Widget _buildAvatarRow() {
    return InkWell(
      onTap: _openAvatarSheet,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                tr(context, 'Hình đại diện', 'Profile photo'),
                style: const TextStyle(fontSize: 15, color: AppColors.dark),
              ),
            ),
            CircleAvatar(
              radius: 26,
              backgroundColor: const Color(0xFFE5E7EB),
              backgroundImage: ProfileExtraStore.avatarBytes != null
                  ? MemoryImage(ProfileExtraStore.avatarBytes!)
                  : null,
              child: ProfileExtraStore.avatarBytes == null
                  ? const Icon(Icons.person, color: Color(0xFF9CA3AF), size: 28)
                  : null,
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: AppColors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleRow({
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 15, color: AppColors.dark),
              ),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 15, color: AppColors.dark),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, color: AppColors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneRow(String phone) {
    return InkWell(
      onTap: () => _openPhoneVerification(phone),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified, size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        tr(context, 'Đã xác thực', 'Verified'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(context, 'Số di động', 'Mobile number'),
                    style: const TextStyle(fontSize: 15, color: AppColors.dark),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                _maskPhone(context, phone),
                style: const TextStyle(fontSize: 15, color: AppColors.dark),
              ),
            ),
            const SizedBox(width: 6),
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.chevron_right, color: AppColors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailRow(String email) {
    return InkWell(
      onTap: () => _openEmailUpdate(email),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr(context, 'E-mail', 'Email'),
                    style: const TextStyle(fontSize: 15, color: AppColors.dark),
                  ),
                ),
                Text(
                  _maskEmail(context, email),
                  style: const TextStyle(fontSize: 15, color: AppColors.dark),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right, color: AppColors.grey),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                context,
                'Để đăng nhập vào tài khoản của bạn và nhận bản tin.',
                'Used to sign in to your account and receive newsletters.',
              ),
              style: TextStyle(fontSize: 12.5, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }
}
