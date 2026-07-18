import 'dart:typed_data';

/// Lưu trữ tạm (in-memory) các thông tin hồ sơ chưa có cột tương ứng ở
/// backend (ảnh đại diện, lĩnh vực hoạt động).
/// TODO: nối với API backend khi có endpoint tương ứng.
class ProfileExtraStore {
  static Uint8List? avatarBytes;
  static String? businessField;
}
