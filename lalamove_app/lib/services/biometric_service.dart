import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// 🔐 Biometric Authentication Service
/// Handles Face ID, Touch ID, Fingerprint authentication
class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;
  BiometricService._internal();

  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  bool get _isPlatformSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  // Storage keys
  static const String _keyBiometricEnabled = 'biometric_enabled';
  static const String _keyUserEmail = 'biometric_user_email';
  static const String _keyUserPassword = 'biometric_user_password';

  /// Check if device supports biometric authentication
  Future<bool> isDeviceSupported() async {
    if (!_isPlatformSupported) return false;

    try {
      final bool canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();
      return canAuthenticate;
    } catch (e) {
      return false;
    }
  }

  /// Get available biometric types (fingerprint, face, iris)
  Future<List<BiometricType>> getAvailableBiometrics() async {
    if (!_isPlatformSupported) return [];

    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  /// Get user-friendly biometric name
  Future<String> getBiometricTypeName() async {
    final List<BiometricType> availableBiometrics = await getAvailableBiometrics();
    
    if (availableBiometrics.isEmpty) {
      return 'Sinh trắc học';
    }
    
    if (availableBiometrics.contains(BiometricType.face)) {
      return 'Face ID';
    } else if (availableBiometrics.contains(BiometricType.fingerprint)) {
      return 'Vân tay';
    } else if (availableBiometrics.contains(BiometricType.iris)) {
      return 'Mống mắt';
    } else {
      return 'Sinh trắc học';
    }
  }

  /// Authenticate with biometrics
  Future<bool> authenticate({
    String reason = 'Xác thực để đăng nhập',
  }) async {
    if (!_isPlatformSupported) return false;

    try {
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
      return didAuthenticate;
    } on PlatformException catch (e) {
      print('❌ Biometric authentication error: ${e.message}');
      return false;
    } catch (e) {
      print('❌ Unexpected biometric error: $e');
      return false;
    }
  }

  /// Check if biometric is enabled for this user
  Future<bool> isBiometricEnabled() async {
    try {
      final String? enabled = await _secureStorage.read(key: _keyBiometricEnabled);
      return enabled == 'true';
    } catch (e) {
      print('❌ Error checking biometric enabled: $e');
      return false;
    }
  }

  /// Enable biometric authentication and save credentials securely
  Future<bool> enableBiometric({
    required String email,
    required String password,
  }) async {
    try {
      // First, authenticate to confirm user intent
      final bool authenticated = await authenticate(
        reason: 'Xác nhận để bật đăng nhập nhanh',
      );

      if (!authenticated) {
        return false;
      }

      // Save credentials securely
      await _secureStorage.write(key: _keyBiometricEnabled, value: 'true');
      await _secureStorage.write(key: _keyUserEmail, value: email);
      await _secureStorage.write(key: _keyUserPassword, value: password);
      
      print('✅ Biometric authentication enabled');
      return true;
    } catch (e) {
      print('❌ Error enabling biometric: $e');
      return false;
    }
  }

  /// Disable biometric authentication and clear stored credentials
  Future<void> disableBiometric() async {
    try {
      await _secureStorage.delete(key: _keyBiometricEnabled);
      await _secureStorage.delete(key: _keyUserEmail);
      await _secureStorage.delete(key: _keyUserPassword);
      print('✅ Biometric authentication disabled');
    } catch (e) {
      print('❌ Error disabling biometric: $e');
    }
  }

  /// Get stored credentials after successful biometric authentication
  Future<Map<String, String>?> getStoredCredentials() async {
    try {
      final String? email = await _secureStorage.read(key: _keyUserEmail);
      final String? password = await _secureStorage.read(key: _keyUserPassword);

      if (email != null && password != null) {
        return {
          'email': email,
          'password': password,
        };
      }
      return null;
    } catch (e) {
      print('❌ Error getting stored credentials: $e');
      return null;
    }
  }

  /// Full biometric login flow
  Future<Map<String, String>?> authenticateAndGetCredentials() async {
    try {
      // Check if biometric is enabled
      final bool enabled = await isBiometricEnabled();
      if (!enabled) {
        print('⚠️ Biometric not enabled');
        return null;
      }

      // Check device support
      final bool supported = await isDeviceSupported();
      if (!supported) {
        print('⚠️ Device does not support biometric');
        return null;
      }

      // Authenticate
      final String biometricName = await getBiometricTypeName();
      final bool authenticated = await authenticate(
        reason: 'Đăng nhập bằng $biometricName',
      );

      if (!authenticated) {
        print('❌ Biometric authentication failed');
        return null;
      }

      // Get and return credentials
      return await getStoredCredentials();
    } catch (e) {
      print('❌ Error in biometric login flow: $e');
      return null;
    }
  }

  /// Clear all biometric data (for logout)
  Future<void> clearAllData() async {
    await disableBiometric();
  }
}
