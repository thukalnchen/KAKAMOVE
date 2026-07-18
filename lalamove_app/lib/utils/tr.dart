import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

/// Dịch nhanh 1 chuỗi theo ngôn ngữ hiện tại của app.
///
/// Mặc định app là tiếng Việt ([vi]); khi người dùng chọn English trong
/// "Cài đặt khác > Ngôn ngữ", hàm này sẽ trả về [en] thay thế.
///
/// Dùng `listen: false` để an toàn trong onTap, validator, async callback
/// (không được dùng `context.watch` ngoài `build`). Khi đổi ngôn ngữ,
/// `MaterialApp` đã `Consumer<LanguageProvider>` nên UI vẫn rebuild.
///
/// ```dart
/// Text(tr(context, 'Đăng nhập', 'Log in'))
/// ```
String tr(BuildContext context, String vi, String en) {
  final isEnglish =
      Provider.of<LanguageProvider>(context, listen: false).isEnglish;
  return isEnglish ? en : vi;
}
