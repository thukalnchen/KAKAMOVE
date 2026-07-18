/// Lưu trữ tạm (in-memory) danh sách số điện thoại tài xế yêu thích.
/// TODO: nối với API backend khi có endpoint tương ứng.
class FavoriteDriverEntry {
  final String phone;

  const FavoriteDriverEntry({required this.phone});
}

class FavoriteDriverStore {
  static final List<FavoriteDriverEntry> _favorites = [];

  static List<FavoriteDriverEntry> get all => List.unmodifiable(_favorites);

  static bool contains(String phone) =>
      _favorites.any((entry) => entry.phone == phone);

  static void add(FavoriteDriverEntry entry) {
    if (!contains(entry.phone)) {
      _favorites.add(entry);
    }
  }

  static void remove(String phone) {
    _favorites.removeWhere((entry) => entry.phone == phone);
  }
}
