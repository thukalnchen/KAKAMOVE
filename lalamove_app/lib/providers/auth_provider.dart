import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/user_model.dart';
import '../utils/constants.dart';
import '../services/biometric_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;
  
  // Biometric service
  final BiometricService _biometricService = BiometricService();

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get error => _errorMessage; // Alias for backward compatibility
  bool get isAuthenticated => _token != null && _user != null;
  
  // Role getters
  bool get isCustomer => _user?.isCustomer ?? false;
  bool get isIntakeStaff => _user?.isIntakeStaff ?? false;
  bool get isDriver => _user?.isDriver ?? false;
  bool get isAdmin => _user?.isAdmin ?? false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _safeNotifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Load saved auth data from SharedPreferences
  Future<void> loadAuthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString(StorageKeys.tokenKey);
      final userJson = prefs.getString(StorageKeys.userKey);
      
      if (_token != null && userJson != null) {
        final userData = json.decode(userJson);
        _user = User.fromJson(userData);
        _safeNotifyListeners();
      }
    } catch (e) {
      print('❌ Error loading auth data: $e');
    }
  }

  // Save auth data to SharedPreferences
  Future<void> _saveAuthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_token != null) {
        await prefs.setString(StorageKeys.tokenKey, _token!);
      }
      if (_user != null) {
        await prefs.setString(StorageKeys.userKey, json.encode(_user!.toJson()));
        await prefs.setString(StorageKeys.roleKey, _user!.role);
      }
    } catch (e) {
      print('❌ Error saving auth data: $e');
    }
  }

  // Clear auth data
  Future<void> _clearAuthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(StorageKeys.tokenKey);
      await prefs.remove(StorageKeys.userKey);
      await prefs.remove(StorageKeys.roleKey);
    } catch (e) {
      print('❌ Error clearing auth data: $e');
    }
  }

  // Login
  Future<bool> login(String email, String password) async {
    print('🔐 Login attempt: $email');
    
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}${ApiEndpoints.login}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );
      
      print('📥 Login response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Check if response has success field
        if (data['status'] == 'success' || data['success'] == true) {
          // Handle both response formats
          if (data['data'] != null) {
            _token = data['data']['token'];
            _user = User.fromJson(data['data']['user']);
          } else {
            _token = data['token'];
            _user = User.fromJson(data['user']);
          }
          
          print('✅ Login successful!');
          print('   User ID: ${_user!.id}');
          print('   Email: ${_user!.email}');
          print('   Role: ${_user!.role}');
          print('   Token: ${_token!.substring(0, 20)}...');
          
          await _saveAuthData();
          
          _isLoading = false;
          _safeNotifyListeners();
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Đăng nhập thất bại';
        }
      } else {
        final data = json.decode(response.body);
        _errorMessage = data['message'] ?? 'Đăng nhập thất bại';
      }
    } catch (e) {
      print('❌ Login error: $e');
      _errorMessage = 'Lỗi kết nối: ${e.toString()}';
    }
    
    _isLoading = false;
    _safeNotifyListeners();
    return false;
  }

  // Register
  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? address,
  }) async {
    print('📝 Register attempt: $email');
    
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}${ApiEndpoints.register}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
          'full_name': fullName,
          'phone': phone,
          'address': address,
          // role is automatically set to 'customer' in backend
        }),
      );
      
      print('📥 Register response: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'success' || data['success'] == true) {
          print('✅ Registration successful!');
          
          // Auto login after registration
          if (data['data'] != null && data['data']['token'] != null) {
            _token = data['data']['token'];
            _user = User.fromJson(data['data']['user']);
            await _saveAuthData();
          }
          
          _isLoading = false;
          _safeNotifyListeners();
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Đăng ký thất bại';
        }
      } else {
        final data = json.decode(response.body);
        _errorMessage = data['message'] ?? 'Đăng ký thất bại';
      }
    } catch (e) {
      print('❌ Register error: $e');
      _errorMessage = 'Lỗi kết nối: ${e.toString()}';
    }
    
    _isLoading = false;
    _safeNotifyListeners();
    return false;
  }

  // Logout
  Future<void> logout() async {
    print('👋 Logging out...');
    
    _user = null;
    _token = null;
    _errorMessage = null;
    
    await _clearAuthData();
    // Don't clear biometric data on logout, keep it for next login
    _safeNotifyListeners();
    
    print('✅ Logout successful!');
  }

  // ===== BIOMETRIC AUTHENTICATION METHODS =====

  /// Check if device supports biometric authentication
  Future<bool> isBiometricSupported() async {
    return await _biometricService.isDeviceSupported();
  }

  /// Check if biometric is currently enabled
  Future<bool> isBiometricEnabled() async {
    return await _biometricService.isBiometricEnabled();
  }

  /// Get biometric type name (Face ID, Fingerprint, etc.)
  Future<String> getBiometricTypeName() async {
    return await _biometricService.getBiometricTypeName();
  }

  /// Enable biometric authentication
  Future<bool> enableBiometric({
    required String email,
    required String password,
  }) async {
    try {
      final success = await _biometricService.enableBiometric(
        email: email,
        password: password,
      );
      
      if (success) {
        print('✅ Biometric enabled successfully');
      }
      
      return success;
    } catch (e) {
      print('❌ Error enabling biometric: $e');
      _errorMessage = 'Không thể bật xác thực sinh trắc học';
      _safeNotifyListeners();
      return false;
    }
  }

  /// Disable biometric authentication
  Future<void> disableBiometric() async {
    try {
      await _biometricService.disableBiometric();
      print('✅ Biometric disabled successfully');
      _safeNotifyListeners();
    } catch (e) {
      print('❌ Error disabling biometric: $e');
    }
  }

  /// Login with biometric authentication
  Future<bool> loginWithBiometric() async {
    print('🔐 Biometric login attempt...');
    
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      // Get credentials after biometric authentication
      final credentials = await _biometricService.authenticateAndGetCredentials();
      
      if (credentials == null) {
        _errorMessage = 'Xác thực sinh trắc học thất bại';
        _isLoading = false;
        _safeNotifyListeners();
        return false;
      }

      // Login with stored credentials
      final success = await login(
        credentials['email']!,
        credentials['password']!,
      );
      
      if (success) {
        print('✅ Biometric login successful!');
      } else {
        print('❌ Login failed after biometric authentication');
      }
      
      return success;
    } catch (e) {
      print('❌ Biometric login error: $e');
      _errorMessage = 'Lỗi khi đăng nhập bằng sinh trắc học';
      _isLoading = false;
      _safeNotifyListeners();
      return false;
    }
  }

  /// Prompt user to enable biometric after successful login
  Future<bool> promptEnableBiometric({
    required String email,
    required String password,
  }) async {
    // Check if device supports biometric
    final supported = await isBiometricSupported();
    if (!supported) {
      return false;
    }

    // Check if already enabled
    final enabled = await isBiometricEnabled();
    if (enabled) {
      return false;
    }

    // Enable biometric
    return await enableBiometric(
      email: email,
      password: password,
    );
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    _safeNotifyListeners();
  }
  
  // Update user profile (overloaded for backward compatibility)
  Future<bool> updateProfile(dynamic nameOrUpdates, {String? phone, String? address}) async {
    if (_user == null || _token == null) return false;
    
    // Handle both signatures:
    // 1. updateProfile(String fullName, {String? phone, String? address})
    // 2. updateProfile(Map<String, dynamic> updates)
    Map<String, dynamic> updates;
    if (nameOrUpdates is String) {
      updates = {'full_name': nameOrUpdates};
      if (phone != null) updates['phone'] = phone;
      if (address != null) updates['address'] = address;
    } else if (nameOrUpdates is Map<String, dynamic>) {
      updates = nameOrUpdates;
    } else {
      return false;
    }
    
    _isLoading = true;
    _safeNotifyListeners();

    try {
      final response = await http.put(
        Uri.parse('${AppConfig.apiBaseUrl}${ApiEndpoints.profile}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode(updates),
      );
      
      print('📥 Update profile: Status ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          _user = User.fromJson(data['data']['user']);
          await _saveAuthData();
          _isLoading = false;
          _safeNotifyListeners();
          return true;
        }
      } else {
        print('❌ Update profile failed: ${response.body}');
        _errorMessage = 'Lỗi khi cập nhật thông tin';
      }
    } catch (e) {
      print('❌ Update profile error: $e');
      _errorMessage = 'Lỗi khi cập nhật thông tin';
    }
    
    _isLoading = false;
    _safeNotifyListeners();
    return false;
  }

  // Đổi mật khẩu đăng nhập (đã xác thực qua JWT, không cần mật khẩu cũ)
  Future<bool> changePassword(String newPassword) async {
    if (_token == null) return false;

    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final response = await http.put(
        Uri.parse('${AppConfig.apiBaseUrl}/users/password'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode({'new_password': newPassword}),
      );

      final data = json.decode(response.body);
      _isLoading = false;

      if (response.statusCode == 200 && data['status'] == 'success') {
        _safeNotifyListeners();
        return true;
      }

      _errorMessage = data['message'] ?? 'Đổi mật khẩu thất bại';
      _safeNotifyListeners();
      return false;
    } catch (e) {
      print('❌ Change password error: $e');
      _isLoading = false;
      _errorMessage = 'Lỗi kết nối: ${e.toString()}';
      _safeNotifyListeners();
      return false;
    }
  }

  // ===== QUÊN MẬT KHẨU (gửi mã OTP qua email) =====

  // Gửi yêu cầu quên mật khẩu, backend sẽ gửi mã OTP về email
  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}${ApiEndpoints.forgotPassword}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );

      final data = json.decode(response.body);
      _isLoading = false;

      if (response.statusCode == 200 && data['status'] == 'success') {
        _safeNotifyListeners();
        return true;
      }

      _errorMessage = data['message'] ?? 'Không thể gửi mã xác nhận';
      _safeNotifyListeners();
      return false;
    } catch (e) {
      print('❌ Forgot password error: $e');
      _isLoading = false;
      _errorMessage = 'Lỗi kết nối: ${e.toString()}';
      _safeNotifyListeners();
      return false;
    }
  }

  // Xác nhận mã OTP và đặt mật khẩu mới
  Future<bool> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}${ApiEndpoints.resetPassword}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'otp': otp,
          'new_password': newPassword,
        }),
      );

      final data = json.decode(response.body);
      _isLoading = false;

      if (response.statusCode == 200 && data['status'] == 'success') {
        _safeNotifyListeners();
        return true;
      }

      _errorMessage = data['message'] ?? 'Đặt lại mật khẩu thất bại';
      _safeNotifyListeners();
      return false;
    } catch (e) {
      print('❌ Reset password error: $e');
      _isLoading = false;
      _errorMessage = 'Lỗi kết nối: ${e.toString()}';
      _safeNotifyListeners();
      return false;
    }
  }
}
