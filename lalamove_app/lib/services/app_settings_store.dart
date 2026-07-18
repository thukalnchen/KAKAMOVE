/// Lưu trữ tạm (in-memory) cho các thiết lập trong "Cài đặt khác" chưa có
/// cột/API tương ứng ở backend (biên lai email, kiểm chứng giao hàng, liên hệ
/// khẩn cấp, hồ sơ doanh nghiệp, tuỳ chọn thông báo...).
/// TODO: nối với API backend khi có endpoint tương ứng.
class EmergencyContactEntry {
  final String name;
  final String phone;

  const EmergencyContactEntry({required this.name, required this.phone});
}

class BusinessProfileInfo {
  final String contactName;
  final String companyName;
  final String field;
  final String monthlyVolume;

  const BusinessProfileInfo({
    required this.contactName,
    required this.companyName,
    required this.field,
    required this.monthlyVolume,
  });
}

class AppSettingsStore {
  static String? receiptEmail;
  static bool sendReceiptEnabled = true;

  static bool deliveryVerificationEnabled = false;

  static final List<EmergencyContactEntry> emergencyContacts = [];

  static BusinessProfileInfo? businessProfile;

  static bool promoNotification = false;
  static bool promoEmail = false;
  static bool promoSms = false;
  static bool orderUpdateNotification = true;
}
