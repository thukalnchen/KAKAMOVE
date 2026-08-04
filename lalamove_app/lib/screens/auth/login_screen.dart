import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/remember_me_service.dart';
import '../../utils/constants.dart';
import '../../utils/tr.dart';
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
          content: Text(
            authProvider.errorMessage ??
                tr(context, 'Xác thực thất bại', 'Authentication failed'),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _promptEnableBiometric() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final supported = await authProvider.isBiometricSupported();
    if (!supported) return;

    final enabled = await authProvider.isBiometricEnabled();
    if (enabled) return;

    final biometricName = await authProvider.getBiometricTypeName();

    if (!mounted) return;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.fingerprint, color: AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
            Text(tr(context, 'Đăng nhập nhanh', 'Quick login')),
          ],
        ),
        content: Text(
          tr(
            context,
            'Bật đăng nhập bằng $biometricName để đăng nhập nhanh hơn lần sau?',
            'Enable $biometricName login for faster access next time?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr(context, 'Để sau', 'Later')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr(context, 'Bật ngay', 'Enable')),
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
            content: Text(
              tr(
                context,
                'Đã bật đăng nhập bằng $biometricName',
                '$biometricName login enabled',
              ),
            ),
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
        final message = role == 'shipper' || role == UserRole.driver
            ? tr(
                context,
                'Đây là app khách hàng/nhân viên. Tài xế vui lòng đăng nhập app Shipper (app_giaohang).',
                'This app is for customers and staff. Drivers should use the Shipper app (app_giaohang).',
              )
            : tr(context, 'Role "$role" chưa được hỗ trợ',
                'Role "$role" is not supported');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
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
      if (_rememberMe) {
        await _rememberMeService.save(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await _rememberMeService.clear();
      }

      await _promptEnableBiometric();
      _navigateToHome(authProvider);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage ??
                tr(context, 'Đăng nhập thất bại', 'Login failed'),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.primary.withOpacity(0.85)),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFFFF8F4),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      hintStyle: TextStyle(color: AppColors.textHint.withOpacity(0.9)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.primary.withOpacity(0.12)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.primary.withOpacity(0.12)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error, width: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF8),
      body: Stack(
        children: [
          // Atmosphere background
          Positioned(
            top: -size.height * 0.12,
            left: -size.width * 0.2,
            right: -size.width * 0.2,
            child: Container(
              height: size.height * 0.48,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF26522),
                    Color(0xFFE85A1A),
                    Color(0xFFD45419),
                  ],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(48),
                  bottomRight: Radius.circular(48),
                ),
              ),
            ),
          ),
          Positioned(
            top: size.height * 0.08,
            right: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            top: size.height * 0.18,
            left: -30,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      // Brand hero
                      Text(
                        'Lalamove',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.18),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr(
                          context,
                          'Giao hàng nhanh · An toàn · Tiện lợi',
                          'Fast · Safe · Convenient delivery',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.92),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Form card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF26522).withOpacity(0.14),
                              blurRadius: 32,
                              offset: const Offset(0, 16),
                            ),
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n?.login ??
                                    tr(context, 'Đăng nhập', 'Log in'),
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.dark,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n?.welcomeBack ??
                                    tr(context, 'Chào mừng trở lại!',
                                        'Welcome back!'),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 24),

                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: _fieldDecoration(
                                  label: l10n?.email ?? 'Email',
                                  hint: l10n?.emailHint ??
                                      tr(context, 'Nhập email của bạn',
                                          'Enter your email'),
                                  icon: Icons.mail_outline_rounded,
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return l10n?.emailRequired ??
                                        tr(context, 'Vui lòng nhập email',
                                            'Please enter email');
                                  }
                                  if (!value.contains('@')) {
                                    return l10n?.emailInvalid ??
                                        tr(context, 'Email không hợp lệ',
                                            'Invalid email');
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),

                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                decoration: _fieldDecoration(
                                  label: l10n?.password ??
                                      tr(context, 'Mật khẩu', 'Password'),
                                  hint: l10n?.passwordHint ??
                                      tr(context, 'Nhập mật khẩu',
                                          'Enter password'),
                                  icon: Icons.lock_outline_rounded,
                                  suffix: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: AppColors.grey,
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
                                    return l10n?.passwordRequired ??
                                        tr(context, 'Vui lòng nhập mật khẩu',
                                            'Please enter password');
                                  }
                                  if (value.length < 6) {
                                    return l10n?.passwordTooShort ??
                                        tr(
                                          context,
                                          'Mật khẩu phải có ít nhất 6 ký tự',
                                          'Password must be at least 6 characters',
                                        );
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: Checkbox(
                                      value: _rememberMe,
                                      activeColor: AppColors.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      onChanged: (value) {
                                        setState(
                                            () => _rememberMe = value ?? false);
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(
                                            () => _rememberMe = !_rememberMe);
                                      },
                                      child: Text(
                                        tr(
                                          context,
                                          'Nhớ tài khoản',
                                          'Remember me',
                                        ),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const ForgotPasswordScreen(),
                                        ),
                                      );
                                    },
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      l10n?.forgotPassword ??
                                          tr(context, 'Quên mật khẩu?',
                                              'Forgot password?'),
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              Consumer<AuthProvider>(
                                builder: (context, auth, _) {
                                  return SizedBox(
                                    height: 54,
                                    child: ElevatedButton(
                                      onPressed:
                                          auth.isLoading ? null : _handleLogin,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shadowColor: AppColors.primary
                                            .withOpacity(0.35),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      child: auth.isLoading
                                          ? const SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2.2,
                                              ),
                                            )
                                          : Text(
                                              l10n?.login ??
                                                  tr(context, 'Đăng nhập',
                                                      'Log in'),
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                    ),
                                  );
                                },
                              ),

                              if (_biometricAvailable) ...[
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(
                                        color: AppColors.greyLight
                                            .withOpacity(0.9),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                      child: Text(
                                        (l10n?.or ?? 'HOẶC').toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textSecondary,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(
                                        color: AppColors.greyLight
                                            .withOpacity(0.9),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Consumer<AuthProvider>(
                                  builder: (context, auth, _) {
                                    return OutlinedButton(
                                      onPressed: auth.isLoading
                                          ? null
                                          : _handleBiometricLogin,
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14),
                                        side: BorderSide(
                                          color: AppColors.primary
                                              .withOpacity(0.35),
                                          width: 1.4,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.fingerprint,
                                            size: 26,
                                            color: AppColors.primary,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${l10n?.loginWith ?? tr(context, "Đăng nhập bằng", "Log in with")} $_biometricType',
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],

                              const SizedBox(height: 18),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${l10n?.noAccount ?? tr(context, "Chưa có tài khoản?", "No account yet?")} ',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 14,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const RegisterScreen(),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      l10n?.register ??
                                          tr(context, 'Đăng ký ngay',
                                              'Sign up'),
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
