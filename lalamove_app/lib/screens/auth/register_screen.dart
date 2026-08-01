import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../utils/tr.dart';
import '../../l10n/app_localizations.dart';
import '../customer/home/home_screen.dart' as customer_home;

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final l10n = AppLocalizations.of(context);

    final success = await authProvider.register(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      fullName: _fullNameController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.registerSuccess ??
                tr(context, 'Đăng ký thành công!', 'Registration successful!'),
          ),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const customer_home.HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage ??
                (l10n?.registerFailed ??
                    tr(context, 'Đăng ký thất bại', 'Registration failed')),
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
    int maxLines = 1,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.primary.withOpacity(0.85)),
      suffixIcon: suffix,
      alignLabelWithHint: maxLines > 1,
      filled: true,
      fillColor: const Color(0xFFFFF8F4),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      hintStyle: TextStyle(color: AppColors.textHint.withOpacity(0.9)),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: maxLines > 1 ? 14 : 16,
      ),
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
          Positioned(
            top: -size.height * 0.18,
            left: -size.width * 0.2,
            right: -size.width * 0.2,
            child: Container(
              height: size.height * 0.42,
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
            top: size.height * 0.06,
            right: -36,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        color: Colors.white,
                      ),
                      Expanded(
                        child: Text(
                          'Lalamove',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        children: [
                          Text(
                            tr(
                              context,
                              'Tạo tài khoản để đặt giao hàng',
                              'Create an account to book deliveries',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.92),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 20),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFFF26522).withOpacity(0.14),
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
                                    l10n?.register ??
                                        tr(context, 'Đăng ký', 'Sign up'),
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.dark,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n?.createNewAccount ??
                                        tr(context, 'Tạo tài khoản mới',
                                            'Create a new account'),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 22),

                                  TextFormField(
                                    controller: _fullNameController,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: _fieldDecoration(
                                      label: l10n?.fullName ??
                                          tr(context, 'Họ và tên', 'Full name'),
                                      hint: l10n?.fullNameHint ??
                                          tr(context, 'Nhập họ và tên',
                                              'Enter your full name'),
                                      icon: Icons.person_outline_rounded,
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return tr(
                                          context,
                                          'Vui lòng nhập họ và tên',
                                          'Please enter your full name',
                                        );
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 12),

                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: _fieldDecoration(
                                      label: l10n?.email ?? 'Email',
                                      hint: l10n?.emailHint ??
                                          tr(context, 'Nhập email',
                                              'Enter email'),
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
                                  const SizedBox(height: 12),

                                  TextFormField(
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    decoration: _fieldDecoration(
                                      label: l10n?.phone ??
                                          tr(context, 'Số điện thoại',
                                              'Phone number'),
                                      hint: l10n?.phoneHint ??
                                          tr(context, 'Nhập số điện thoại',
                                              'Enter phone number'),
                                      icon: Icons.phone_outlined,
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return l10n?.phoneRequired ??
                                            tr(
                                              context,
                                              'Vui lòng nhập số điện thoại',
                                              'Please enter phone number',
                                            );
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 12),

                                  TextFormField(
                                    controller: _addressController,
                                    maxLines: 2,
                                    decoration: _fieldDecoration(
                                      label: l10n?.address ??
                                          tr(context, 'Địa chỉ', 'Address'),
                                      hint: l10n?.addressHint ??
                                          tr(context, 'Nhập địa chỉ',
                                              'Enter address'),
                                      icon: Icons.location_on_outlined,
                                      maxLines: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 12),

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
                                            _obscurePassword =
                                                !_obscurePassword;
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
                                  const SizedBox(height: 12),

                                  TextFormField(
                                    controller: _confirmPasswordController,
                                    obscureText: _obscureConfirmPassword,
                                    decoration: _fieldDecoration(
                                      label: l10n?.confirmPassword ??
                                          tr(context, 'Xác nhận mật khẩu',
                                              'Confirm password'),
                                      hint: tr(context, 'Nhập lại mật khẩu',
                                          'Re-enter password'),
                                      icon: Icons.lock_outline_rounded,
                                      suffix: IconButton(
                                        icon: Icon(
                                          _obscureConfirmPassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                          color: AppColors.grey,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscureConfirmPassword =
                                                !_obscureConfirmPassword;
                                          });
                                        },
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return tr(
                                          context,
                                          'Vui lòng xác nhận mật khẩu',
                                          'Please confirm your password',
                                        );
                                      }
                                      if (value != _passwordController.text) {
                                        return tr(
                                          context,
                                          'Mật khẩu không khớp',
                                          'Passwords do not match',
                                        );
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 22),

                                  Consumer<AuthProvider>(
                                    builder: (context, auth, _) {
                                      return SizedBox(
                                        height: 54,
                                        child: ElevatedButton(
                                          onPressed: auth.isLoading
                                              ? null
                                              : _handleRegister,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                          child: auth.isLoading
                                              ? const SizedBox(
                                                  width: 22,
                                                  height: 22,
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: Colors.white,
                                                    strokeWidth: 2.2,
                                                  ),
                                                )
                                              : Text(
                                                  l10n?.register ??
                                                      tr(context, 'Đăng ký',
                                                          'Sign up'),
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 16),

                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${l10n?.hasAccount ?? tr(context, "Đã có tài khoản?", "Already have an account?")} ',
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 14,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => Navigator.pop(context),
                                        child: Text(
                                          l10n?.login ??
                                              tr(context, 'Đăng nhập',
                                                  'Log in'),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
