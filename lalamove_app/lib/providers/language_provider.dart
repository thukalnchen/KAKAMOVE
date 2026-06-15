import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 🌐 Language Provider - Quản lý đa ngôn ngữ cho ứng dụng
/// 
/// Hỗ trợ:
/// - Tiếng Việt (vi) - mặc định
/// - Tiếng Anh (en)
/// 
/// Sử dụng:
/// ```dart
/// // Lấy ngôn ngữ hiện tại
/// final locale = context.watch<LanguageProvider>().locale;
/// 
/// // Đổi ngôn ngữ
/// context.read<LanguageProvider>().setLanguage('en');
/// ```
class LanguageProvider with ChangeNotifier {
  // Ngôn ngữ mặc định
  Locale _locale = const Locale('vi');
  
  // Key lưu trong SharedPreferences
  static const String _languageKey = 'app_language_code';
  
  // Getter
  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;
  
  /// Danh sách ngôn ngữ hỗ trợ
  static const List<Locale> supportedLocales = [
    Locale('vi'), // Tiếng Việt
    Locale('en'), // English
  ];
  
  /// Map tên hiển thị của ngôn ngữ
  static const Map<String, String> languageNames = {
    'vi': 'Tiếng Việt',
    'en': 'English',
  };
  
  /// Map cờ quốc gia (emoji)
  static const Map<String, String> languageFlags = {
    'vi': '🇻🇳',
    'en': '🇺🇸',
  };
  
  /// Lấy tên ngôn ngữ hiện tại
  String get currentLanguageName => languageNames[_locale.languageCode] ?? 'Tiếng Việt';
  
  /// Lấy cờ ngôn ngữ hiện tại
  String get currentLanguageFlag => languageFlags[_locale.languageCode] ?? '🇻🇳';
  
  /// Constructor - Load ngôn ngữ đã lưu
  LanguageProvider() {
    _loadSavedLanguage();
  }
  
  /// Load ngôn ngữ từ SharedPreferences
  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguageCode = prefs.getString(_languageKey);
      
      if (savedLanguageCode != null && _isLanguageSupported(savedLanguageCode)) {
        _locale = Locale(savedLanguageCode);
        notifyListeners();
        print('🌐 Loaded language: $savedLanguageCode');
      }
    } catch (e) {
      print('❌ Error loading language: $e');
    }
  }
  
  /// Kiểm tra ngôn ngữ có được hỗ trợ không
  bool _isLanguageSupported(String languageCode) {
    return supportedLocales.any((locale) => locale.languageCode == languageCode);
  }
  
  /// Đổi ngôn ngữ
  /// 
  /// [languageCode] - Mã ngôn ngữ ('vi' hoặc 'en')
  Future<void> setLanguage(String languageCode) async {
    if (!_isLanguageSupported(languageCode)) {
      print('⚠️ Language not supported: $languageCode');
      return;
    }
    
    if (_locale.languageCode == languageCode) {
      print('ℹ️ Language already set to: $languageCode');
      return;
    }
    
    _locale = Locale(languageCode);
    
    // Lưu vào SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, languageCode);
      print('✅ Language changed to: $languageCode');
    } catch (e) {
      print('❌ Error saving language: $e');
    }
    
    notifyListeners();
  }
  
  /// Toggle giữa tiếng Việt và tiếng Anh
  Future<void> toggleLanguage() async {
    final newLanguage = _locale.languageCode == 'vi' ? 'en' : 'vi';
    await setLanguage(newLanguage);
  }
  
  /// Kiểm tra có phải tiếng Việt không
  bool get isVietnamese => _locale.languageCode == 'vi';
  
  /// Kiểm tra có phải tiếng Anh không
  bool get isEnglish => _locale.languageCode == 'en';
  
  /// Lấy danh sách ngôn ngữ để hiển thị trong UI
  List<LanguageOption> get languageOptions {
    return supportedLocales.map((locale) {
      return LanguageOption(
        code: locale.languageCode,
        name: languageNames[locale.languageCode] ?? locale.languageCode,
        flag: languageFlags[locale.languageCode] ?? '🏳️',
        isSelected: locale.languageCode == _locale.languageCode,
      );
    }).toList();
  }
}

/// Model cho option ngôn ngữ
class LanguageOption {
  final String code;
  final String name;
  final String flag;
  final bool isSelected;
  
  const LanguageOption({
    required this.code,
    required this.name,
    required this.flag,
    this.isSelected = false,
  });
}
