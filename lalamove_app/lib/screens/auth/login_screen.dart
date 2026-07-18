import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/remember_me_service.dart';
import '../../utils/constants.dart';
import '../../l10n/app_localizations.dart';
import '../customer/home/home_screen.dart' as customer_home;
import '../intake/home/home_screen.dart' as intake_home;
import '../admin/admin_management_screen.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _rememberMeService = RememberMeService();
  bool _obscurePassword = true;
  bool _biometricAvailable = false;
  bool _rememberMe = false;
  String _biometricType = 'Sinh trắc học';

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to ensure widget is fully built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkBiometricAvailability();
      _loadRememberedCredentials();
    });
  }

  Future<void> _loadRememberedCredentials() async {
    final credentials = await _rememberMeService.getCredentials();
    if (credentials != null && mounted) {
      setState(() {
        _emailController.text = credentials['email']!;
        _passwordController.text = credentials['password']!;
        _rememberMe = true;
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _checkBiometricAvailability() async {
    if (!mounted) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final supported = await authProvider.isBiometricSupported();
    final enabled = await authProvider.isBiometricEnabled();
    
    if (!mounted) return;
    
    if (supported && enabled) {
      final biometricName = await authProvider.getBiometricTypeName();
      if (!mounted) return;
      
      setState(() {
        _biometricAvailable = true;
        _biometricType = biometricName;
      });
    }
  }

  Future<void> _handleBiometricLogin() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    final success = await authProvider.loginWithBiometric();

    if (!mounted) return;

    if (success && authProvider.user != null) {
      _navigateToHome(authProvider);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Xác thực thất bại'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _promptEnableBiometric() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // Check if device supports
    final supported = await authProvider.isBiometricSupported();
    if (!supported) return;

    // Check if already enabled
    final enabled = await authProvider.isBiometricEnabled();
    if (enabled) return;

    // Get biometric type name
    final biometricName = await authProvider.getBiometricTypeName();

    // Show dialog
    if (!mounted) return;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.fingerprint, color: AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
            const Text('Đăng nhập nhanh'),
          ],
        ),
        content: Text(
          'Bật đăng nhập bằng $biometricName để đăng nhập nhanh hơn lần sau?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Để sau'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Bật ngay'),
          ),
        ],
      ),
    );

    if (result == true) {
      final success = await authProvider.enableBiometric(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Đã bật đăng nhập bằng $biometricName'),
            backgroundColor: AppColors.success,
          ),
        );
        if (!mounted) return;
        setState(() {
          _biometricAvailable = true;
          _biometricType = biometricName;
        });
      }
    }
  }

  void _navigateToHome(AuthProvider authProvider) {
    if (!mounted) return;
    
    Widget targetScreen;
    final role = authProvider.user!.role;
    
    switch (role) {
      case UserRole.customer:
        targetScreen = const customer_home.HomeScreen();
        break;
      case UserRole.intakeStaff:
        targetScreen = const intake_home.HomeScreen();
        break;
      case UserRole.admin:
        targetScreen = const AdminManagementScreen();
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Role "$role" chưa được hỗ trợ'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
    }
    
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => targetScreen),
    );
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    final success = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;

    if (success && authProvider.user != null) {
      // Save or clear remembered credentials based on checkbox state
      if (_rememberMe) {
        await _rememberMeService.save(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await _rememberMeService.clear();
      }

      // Prompt to enable biometric if not already enabled
      await _promptEnableBiometric();
      
      // Navigate to home
      _navigateToHome(authProvider);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Đăng nhập thất bại'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.local_shipping,
                      size: 56,
                      color: AppColors.white,
                    ),
                  ),
                  
                  const SizedBox(height: AppSpacing.xl),
                  
                  // Title
                  Text(
                    l10n?.login ?? 'Đăng nhập',
                    style: AppTextStyles.heading1,
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: AppSpacing.sm),
                  
                  Text(
                    l10n?.welcomeBack ?? 'Chào mừng trở lại!',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: AppSpacing.xl),
                  
                  // Email field
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: l10n?.email ?? 'Email',
                      hintText: l10n?.emailHint ?? 'Nhập email của bạn',
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return l10n?.emailRequired ?? 'Vui lòng nhập email';
                      }
                      if (!value.contains('@')) {
                        return l10n?.emailInvalid ?? 'Email không hợp lệ';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: AppSpacing.md),
                  
                  // Password field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: l10n?.password ?? 'Mật khẩu',
                      hintText: l10n?.passwordHint ?? 'Nhập mật khẩu',
                      prefixIcon: const Icon(Icons.lock_outlined),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return l10n?.passwordRequired ?? 'Vui lòng nhập mật khẩu';
                      }
                      if (value.length < 6) {
                        return l10n?.passwordTooShort ?? 'Mật khẩu phải có ít nhất 6 ký tự';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: AppSpacing.sm),

                  // Remember me checkbox + Forgot password link
                  Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: _rememberMe,
                          activeColor: AppColors.primary,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          onChanged: (value) {
                            setState(() => _rememberMe = value ?? false);
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _rememberMe = !_rememberMe);
                          },
                          child: Text(
                            'Nhớ tài khoản & mật khẩu',
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ForgotPasswordScreen(),
                            ),
                          );
                        },
                        child: Text(
                          l10n?.forgotPassword ?? 'Quên mật khẩu?',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.md),
                  
                  // Login button
                  Consumer<AuthProvider>(
                    builder: (context, auth, _) {
                      return SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          onPressed: auth.isLoading ? null : _handleLogin,
                          child: auth.isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: AppColors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(l10n?.login ?? 'Đăng nhập'),
                        ),
                      );
                    },
                  ),
                  
                  // Biometric login button
                  if (_biometricAvailable) ...[
                    const SizedBox(height: AppSpacing.md),
                    
                    Row(
                      children: [
                        Expanded(child: Divider(color: AppColors.greyLight)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          child: Text(
                            l10n?.or?.toUpperCase() ?? 'HOẶC',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: AppColors.greyLight)),
                      ],
                    ),
                    
                    const SizedBox(height: AppSpacing.md),
                    
                    Consumer<AuthProvider>(
                      builder: (context, auth, _) {
                        return OutlinedButton(
                          onPressed: auth.isLoading ? null : _handleBiometricLogin,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                            side: BorderSide(color: AppColors.primary, width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.fingerprint,
                                size: 28,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                '${l10n?.loginWith ?? "Đăng nhập bằng"} $_biometricType',
                                style: AppTextStyles.button.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                  
                  const SizedBox(height: AppSpacing.md),
                  
                  // Register link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${l10n?.noAccount ?? "Chưa có tài khoản?"} ',
                        style: AppTextStyles.bodyMedium,
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegisterScreen(),
                            ),
                          );
                        },
                        child: Text(l10n?.register ?? 'Đăng ký ngay'),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: AppSpacing.xl),
                  
                  // Demo accounts info
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: AppColors.info.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 20,
                              color: AppColors.info,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              l10n?.isVietnamese == true ? 'Tài khoản demo' : 'Demo Accounts',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.info,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _buildDemoAccount(
                          l10n?.isVietnamese == true ? '👤 Khách hàng' : '👤 Customer',
                          'user@customer.com',
                        ),
                        _buildDemoAccount(
                          l10n?.isVietnamese == true ? '📦 Nhân viên kho' : '📦 Warehouse Staff',
                          'staff@intake.com',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDemoAccount(String label, String email) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Text(
        '$label: $email',
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
