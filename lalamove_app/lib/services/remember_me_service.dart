import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Lưu email & mật khẩu (mã hoá) để tự động điền lại ở lần đăng nhập sau,
/// giúp người dùng không phải nhập tay mỗi lần mở lại app.
class RememberMeService {
  static final RememberMeService _instance = RememberMeService._internal();
  factory RememberMeService() => _instance;
  RememberMeService._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  static const String _keyEnabled = 'remember_me_enabled';
  static const String _keyEmail = 'remember_me_email';
  static const String _keyPassword = 'remember_me_password';

  /// Lưu email + mật khẩu và đánh dấu "nhớ tài khoản" đang bật.
  Future<void> save({required String email, required String password}) async {
    try {
      await _secureStorage.write(key: _keyEnabled, value: 'true');
      await _secureStorage.write(key: _keyEmail, value: email);
      await _secureStorage.write(key: _keyPassword, value: password);
    } catch (e) {
      print('❌ Error saving remembered credentials: $e');
    }
  }

  /// Xoá thông tin đã lưu (khi người dùng tắt "nhớ tài khoản").
  Future<void> clear() async {
    try {
      await _secureStorage.delete(key: _keyEnabled);
      await _secureStorage.delete(key: _keyEmail);
      await _secureStorage.delete(key: _keyPassword);
    } catch (e) {
      print('❌ Error clearing remembered credentials: $e');
    }
  }

  Future<bool> isEnabled() async {
    try {
      final value = await _secureStorage.read(key: _keyEnabled);
      return value == 'true';
    } catch (e) {
      return false;
    }
  }

  /// Trả về {'email': ..., 'password': ...} nếu đã lưu, ngược lại null.
  Future<Map<String, String>?> getCredentials() async {
    try {
      final enabled = await isEnabled();
      if (!enabled) return null;

      final email = await _secureStorage.read(key: _keyEmail);
      final password = await _secureStorage.read(key: _keyPassword);

      if (email != null && password != null) {
        return {'email': email, 'password': password};
      }
    } catch (e) {
      print('❌ Error reading remembered credentials: $e');
    }
    return null;
  }
}
