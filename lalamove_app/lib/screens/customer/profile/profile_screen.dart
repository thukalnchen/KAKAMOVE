import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/language_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/constants.dart';
import '../../common/language_settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  bool _isEditing = false;
  bool _biometricSupported = false;
  bool _biometricEnabled = false;
  String _biometricType = 'Sinh trắc học';
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController();
    _phoneController = TextEditingController();
    _addressController = TextEditingController();
    _loadUserData();
    // Use addPostFrameCallback to ensure widget is fully built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkBiometricStatus();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _checkBiometricStatus() async {
    if (!mounted || _disposed) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final supported = await authProvider.isBiometricSupported();
    final enabled = await authProvider.isBiometricEnabled();
    final typeName = await authProvider.getBiometricTypeName();
    
    if (!mounted || _disposed) return;
    
    setState(() {
      _biometricSupported = supported;
      _biometricEnabled = enabled;
      _biometricType = typeName;
    });
  }

  Future<void> _toggleBiometric(bool value) async {
    if (!mounted || _disposed) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    if (value) {
      // Enable biometric - need to prompt for password
      final password = await _showPasswordDialog();
      if (password == null || !mounted || _disposed) return;
      
      final email = authProvider.user!['email'];
      final success = await authProvider.enableBiometric(
        email: email,
        password: password,
      );
      
      if (!mounted || _disposed) return;
      
      if (success) {
        setState(() {
          _biometricEnabled = true;
        });
        Fluttertoast.showToast(
          msg: '✅ Đã bật đăng nhập bằng $_biometricType',
          backgroundColor: AppColors.success,
          textColor: Colors.white,
        );
      } else {
        Fluttertoast.showToast(
          msg: authProvider.errorMessage ?? 'Không thể bật xác thực sinh trắc học',
          backgroundColor: AppColors.danger,
          textColor: Colors.white,
        );
      }
    } else {
      // Disable biometric
      await authProvider.disableBiometric();
      
      if (!mounted) return;
      
      setState(() {
        _biometricEnabled = false;
      });
      Fluttertoast.showToast(
        msg: 'Đã tắt đăng nhập bằng $_biometricType',
        backgroundColor: AppColors.warning,
        textColor: Colors.white,
      );
    }
  }

  Future<String?> _showPasswordDialog() async {
    String? result;
    
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final passwordController = TextEditingController();
        
        return AlertDialog(
          title: const Text('Xác nhận mật khẩu'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Nhập mật khẩu để bật đăng nhập bằng $_biometricType',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                passwordController.dispose();
                Navigator.pop(dialogContext);
              },
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                final password = passwordController.text;
                passwordController.dispose();
                if (password.isNotEmpty) {
                  result = password;
                }
                Navigator.pop(dialogContext);
              },
              child: const Text('Xác nhận'),
            ),
          ],
        );
      },
    );
    
    return result;
  }

  void _loadUserData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user != null) {
      _fullNameController.text = authProvider.user!['full_name'] ?? '';
      _phoneController.text = authProvider.user!['phone'] ?? '';
      _addressController.text = authProvider.user!['address'] ?? '';
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (!mounted || _disposed) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.updateProfile(
      _fullNameController.text.trim(),
      phone: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
      address: _addressController.text.trim().isNotEmpty ? _addressController.text.trim() : null,
    );

    if (!mounted || _disposed) return;

    if (success) {
      Fluttertoast.showToast(
        msg: 'Cập nhật hồ sơ thành công',
        backgroundColor: AppColors.success,
        textColor: Colors.white,
      );
      if (!mounted || _disposed) return;
      setState(() {
        _isEditing = false;
      });
    } else {
      Fluttertoast.showToast(
        msg: authProvider.error ?? 'Cập nhật thất bại',
        backgroundColor: AppColors.danger,
        textColor: Colors.white,
      );
    }
  }

  Future<void> _logout() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n?.isVietnamese == true ? 'Xác nhận đăng xuất' : 'Confirm Logout'),
        content: Text(l10n?.logoutConfirm ?? 'Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n?.cancel ?? 'Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n?.logout ?? 'Đăng xuất'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.logout();
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.profile ?? 'Hồ sơ'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                if (!mounted || _disposed) return;
                setState(() {
                  _isEditing = true;
                });
              },
            ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          if (authProvider.user == null) {
            return Center(
              child: Text(l10n?.isVietnamese == true 
                ? 'Không tìm thấy thông tin người dùng' 
                : 'User information not found'),
            );
          }

          final user = authProvider.user!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile Header
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            (user['full_name'] ?? 'U').substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user['full_name'] ?? 'Người dùng',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user['email'] ?? '',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            user['role'] ?? 'customer',
                            style: const TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Profile Form
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n?.myAccount ?? 'Thông tin cá nhân',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          TextFormField(
                            controller: _fullNameController,
                            enabled: _isEditing,
                            decoration: InputDecoration(
                              labelText: l10n?.fullName ?? 'Họ và tên',
                              prefixIcon: const Icon(Icons.person),
                            ),
                            validator: (value) => AppValidators.required(value, l10n?.fullName ?? 'Họ và tên'),
                          ),
                          const SizedBox(height: 16),
                          
                          TextFormField(
                            controller: TextEditingController(text: user['email'] ?? ''),
                            enabled: false,
                            decoration: InputDecoration(
                              labelText: l10n?.email ?? 'Email',
                              prefixIcon: const Icon(Icons.email),
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          TextFormField(
                            controller: _phoneController,
                            enabled: _isEditing,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: l10n?.phone ?? 'Số điện thoại',
                              prefixIcon: const Icon(Icons.phone),
                            ),
                            validator: AppValidators.phone,
                          ),
                          const SizedBox(height: 16),
                          
                          TextFormField(
                            controller: _addressController,
                            enabled: _isEditing,
                            decoration: InputDecoration(
                              labelText: l10n?.address ?? 'Địa chỉ',
                              prefixIcon: const Icon(Icons.location_on),
                            ),
                            maxLines: 2,
                          ),
                          
                          if (_isEditing) ...[
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () {
                                      if (!mounted || _disposed) return;
                                      setState(() {
                                        _isEditing = false;
                                      });
                                      _loadUserData(); // Reset form
                                    },
                                    child: Text(l10n?.cancel ?? 'Hủy'),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Consumer<AuthProvider>(
                                    builder: (context, authProvider, child) {
                                      return ElevatedButton(
                                        onPressed: authProvider.isLoading ? null : _updateProfile,
                                        child: authProvider.isLoading
                                            ? const SizedBox(
                                                height: 20,
                                                width: 20,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                                ),
                                              )
                                            : Text(l10n?.save ?? 'Lưu'),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Account Actions
                Card(
                  child: Column(
                    children: [
                      // Language setting
                      Consumer<LanguageProvider>(
                        builder: (context, languageProvider, child) {
                          final l10n = AppLocalizations.of(context);
                          return ListTile(
                            leading: const Icon(Icons.language, color: AppColors.primary),
                            title: Text(l10n?.language ?? 'Ngôn ngữ'),
                            subtitle: Text(languageProvider.currentLanguageName),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  languageProvider.currentLanguageFlag,
                                  style: const TextStyle(fontSize: 20),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward_ios, size: 16),
                              ],
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LanguageSettingsScreen(),
                                ),
                              );
                            },
                          );
                        },
                      ),
                      const Divider(height: 1),
                      
                      // Biometric setting (only if supported)
                      if (_biometricSupported) ...[
                        SwitchListTile(
                          secondary: Icon(
                            Icons.fingerprint,
                            color: _biometricEnabled ? AppColors.primary : AppColors.grey,
                          ),
                          title: Text('Đăng nhập bằng $_biometricType'),
                          subtitle: Text(
                            _biometricEnabled
                                ? 'Đang bật - Đăng nhập nhanh với $_biometricType'
                                : 'Bật để đăng nhập nhanh hơn',
                          ),
                          value: _biometricEnabled,
                          onChanged: _toggleBiometric,
                          activeColor: AppColors.primary,
                        ),
                        const Divider(height: 1),
                      ],
                      ListTile(
                        leading: const Icon(Icons.history, color: AppColors.primary),
                        title: Text(l10n?.orderHistory ?? 'Lịch sử đơn hàng'),
                        subtitle: Text(l10n?.isVietnamese == true ? 'Xem tất cả đơn hàng đã đặt' : 'View all your orders'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.pushNamed(context, '/orders');
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.help_outline, color: AppColors.warning),
                        title: Text(l10n?.helpCenter ?? 'Trợ giúp'),
                        subtitle: Text(l10n?.isVietnamese == true ? 'Câu hỏi thường gặp và hỗ trợ' : 'FAQs and support'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Fluttertoast.showToast(
                            msg: l10n?.isVietnamese == true ? 'Tính năng trợ giúp sẽ được thêm sau' : 'Help feature coming soon',
                            backgroundColor: AppColors.warning,
                            textColor: Colors.white,
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.info_outline, color: AppColors.grey),
                        title: Text(l10n?.aboutUs ?? 'Về ứng dụng'),
                        subtitle: Text(l10n?.isVietnamese == true ? 'Thông tin phiên bản và nhà phát triển' : 'Version info and developer'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          showAboutDialog(
                            context: context,
                            applicationName: l10n?.appName ?? 'Lalamove',
                            applicationVersion: '1.0.0',
                            applicationLegalese: '© 2024 Food Delivery App',
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.logout, color: AppColors.danger),
                        title: Text(l10n?.logout ?? 'Đăng xuất'),
                        subtitle: Text(l10n?.isVietnamese == true ? 'Đăng xuất khỏi tài khoản' : 'Sign out of your account'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: _logout,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

