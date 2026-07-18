import 'package:flutter/material.dart';

import '../../../services/saved_address_store.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';
import 'address_detail_screen.dart';

/// Danh sách địa chỉ đã lưu — cho phép chọn nhanh hoặc thêm địa chỉ mới.
class SavedAddressesScreen extends StatefulWidget {
  final String locationType; // 'pickup', 'dropoff' hoặc 'stop'
  final String? extraNote; // ghi chú phụ hiển thị ở màn chi tiết địa chỉ

  const SavedAddressesScreen({
    super.key,
    this.locationType = 'pickup',
    this.extraNote,
  });

  @override
  State<SavedAddressesScreen> createState() => _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends State<SavedAddressesScreen> {
  void _addNewAddress() {
    // Quay lại màn tìm kiếm để chọn vị trí mới; tick "Lưu địa chỉ này" ở màn
    // chi tiết để địa chỉ đó xuất hiện trong danh sách này.
    Navigator.pop(context);
  }

  Future<void> _selectAddress(SavedAddressEntry entry) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddressDetailScreen(
          initialLat: entry.lat,
          initialLng: entry.lng,
          initialAddress: entry.address,
          initialName: entry.name,
          locationType: widget.locationType,
          extraNote: widget.extraNote,
        ),
      ),
    );

    if (result is Map<String, dynamic> && mounted) {
      Navigator.pop(context, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final addresses = SavedAddressStore.all;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.dark,
        title: Text(
          tr(context, 'Địa chỉ đã lưu', 'Saved addresses'),
          style: const TextStyle(color: AppColors.dark, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        children: [
          InkWell(
            onTap: _addNewAddress,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  const Icon(Icons.add_circle_outline, color: AppColors.primary, size: 24),
                  const SizedBox(width: 16),
                  Text(
                    tr(context, 'Thêm địa chỉ mới', 'Add new address'),
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          if (addresses.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  tr(context, 'Chưa có địa chỉ nào được lưu', 'No saved addresses yet'),
                  style: const TextStyle(color: AppColors.grey),
                ),
              ),
            )
          else
            ...addresses.map(
              (entry) => Column(
                children: [
                  InkWell(
                    onTap: () => _selectAddress(entry),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.bookmark, color: AppColors.primary, size: 22),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.dark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  entry.address,
                                  style: const TextStyle(fontSize: 13, color: AppColors.grey),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
