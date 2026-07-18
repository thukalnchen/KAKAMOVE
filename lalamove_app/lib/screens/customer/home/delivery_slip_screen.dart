import 'package:flutter/material.dart';

import '../../../services/delivery_slip_store.dart';
import 'delivery_slip_detail_screen.dart';
import 'delivery_slip_location_screen.dart';

/// Điểm vào của tính năng "Phiếu Giao Hàng" mở từ Drawer.
///
/// - Chưa có phiếu nào được lưu -> hiển thị màn chọn địa chỉ lấy hàng.
/// - Đã có phiếu đã lưu -> vào thẳng màn chi tiết phiếu (có thể thêm ghi chú).
class DeliverySlipScreen extends StatelessWidget {
  const DeliverySlipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DeliverySlipStore.hasSavedInfo
        ? const DeliverySlipDetailScreen()
        : const DeliverySlipLocationScreen();
  }
}
