/// Lưu tạm các địa chỉ người dùng đã tick "Lưu địa chỉ này" khi chọn vị trí.
/// TODO: hiện lưu trong bộ nhớ (mất khi tắt app) — nối API backend sau.
class SavedAddressEntry {
  final String name;
  final String address;
  final double lat;
  final double lng;

  const SavedAddressEntry({
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
  });
}

class SavedAddressStore {
  SavedAddressStore._();

  static final List<SavedAddressEntry> _addresses = [
    const SavedAddressEntry(
      name: 'Đại học Huflit',
      address: '190-192 Lý Chính Thắng, Phường Võ Thị Sáu, Quận 3, TP.HCM',
      lat: 10.7829,
      lng: 106.6893,
    ),
    const SavedAddressEntry(
      name: 'Landmark 81',
      address:
          '720A Đ. Điện Biên Phủ, Vinhomes Tân Cảng, Bình Thạnh, TP.HCM',
      lat: 10.7946,
      lng: 106.7218,
    ),
  ];

  static List<SavedAddressEntry> get all => List.unmodifiable(_addresses);

  static void add(SavedAddressEntry entry) {
    _addresses.removeWhere(
      (a) => a.lat == entry.lat && a.lng == entry.lng,
    );
    _addresses.insert(0, entry);
  }
}
