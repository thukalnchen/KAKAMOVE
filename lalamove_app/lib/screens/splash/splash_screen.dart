import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/constants.dart';
import '../auth/login_screen.dart';
import '../customer/home/home_screen.dart' as customer_home;
import '../intake/home/home_screen.dart' as intake_home;
import '../admin/admin_management_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const Duration _splashDuration = Duration(seconds: 2);
  static const _splashAsset = 'assets/images/splash_illustration.png';

  late final AnimationController _controller;
  late final Animation<double> _imageScale;
  late final Animation<double> _imageOpacity;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _imageScale = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _imageOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
    _initializeApp();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Splash tối thiểu 2s; chờ auth local xong (thường < 100ms).
    await Future.wait([
      authProvider.loadAuthData(),
      Future.delayed(_splashDuration),
    ]);

    if (!mounted) return;

    if (authProvider.isAuthenticated && authProvider.user != null) {
      // Không chặn navigation — socket/API notification có thể chậm vài giây.
      unawaited(_initNotificationsInBackground());
      _navigateToRoleScreen(authProvider.user!.role);
    } else {
      _navigateToLogin();
    }
  }

  Future<void> _initNotificationsInBackground() async {
    try {
      final notificationProvider =
          Provider.of<NotificationProvider>(context, listen: false);
      await notificationProvider
          .initializeNotifications()
          .timeout(const Duration(seconds: 4));
    } catch (_) {}
  }

  void _navigateToRoleScreen(String role) {
    Widget targetScreen;

    switch (role) {
      case UserRole.customer:
        targetScreen = const customer_home.HomeScreen();
        break;
      case UserRole.intakeStaff:
        targetScreen = const intake_home.HomeScreen();
        break;
      case UserRole.driver:
        targetScreen = const LoginScreen();
        break;
      case UserRole.admin:
        targetScreen = const AdminManagementScreen();
        break;
      default:
        targetScreen = const LoginScreen();
    }

    Navigator.of(context).pushReplacement(_fadeRoute(targetScreen));
  }

  void _navigateToLogin() {
    Navigator.of(context).pushReplacement(_fadeRoute(const LoginScreen()));
  }

  PageRouteBuilder _fadeRoute(Widget screen) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, animation, __) => screen,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: FadeTransition(
              opacity: _imageOpacity,
              child: ScaleTransition(
                scale: _imageScale,
                child: Image.asset(
                  _splashAsset,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.42),
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: Colors.white,
                    child: Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 48,
                        color: AppColors.grey,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 36,
            child: _BouncingDotsLoader(),
          ),
        ],
      ),
    );
  }
}

class _BouncingDotsLoader extends StatefulWidget {
  const _BouncingDotsLoader();

  @override
  State<_BouncingDotsLoader> createState() => _BouncingDotsLoaderState();
}

class _BouncingDotsLoaderState extends State<_BouncingDotsLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final delay = index * 0.2;
            final t = (_controller.value - delay) % 1.0;
            final scale = t < 0.5
                ? 1.0 + (0.6 * (t / 0.5))
                : 1.6 - (0.6 * ((t - 0.5) / 0.5));

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Transform.scale(
                scale: scale.clamp(1.0, 1.6),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
