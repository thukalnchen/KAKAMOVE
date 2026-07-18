/// Lưu trữ tạm (in-memory) thông tin "Phiếu Giao Hàng" — địa chỉ người gửi
/// dùng chung cho các đơn giao hàng, kèm ghi chú lấy hàng cho tài xế.
/// TODO: nối với API backend khi có endpoint tương ứng.
class DeliverySlipInfo {
  final String name;
  final String address;
  final double lat;
  final double lng;
  final String phone;
  final String contactName;
  String note;

  DeliverySlipInfo({
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.phone,
    required this.contactName,
    this.note = '',
  });
}

class DeliverySlipHistoryEntry {
  final String name;
  final String address;
  final double lat;
  final double lng;

  const DeliverySlipHistoryEntry({
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
  });
}

class DeliverySlipStore {
  static DeliverySlipInfo? current;
  static final List<DeliverySlipHistoryEntry> history = [];

  static bool get hasSavedInfo => current != null;

  static void save(DeliverySlipInfo info) {
    current = info;

    history.removeWhere((entry) => entry.address == info.address);
    history.insert(
      0,
      DeliverySlipHistoryEntry(
        name: info.name,
        address: info.address,
        lat: info.lat,
        lng: info.lng,
      ),
    );
    if (history.length > 5) history.removeLast();
  }

  static void updateNote(String note) {
    current?.note = note;
  }

  static void clear() {
    current = null;
  }
}
