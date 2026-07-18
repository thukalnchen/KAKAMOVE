import 'package:flutter/material.dart';

import '../../../services/delivery_slip_store.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';
import 'delivery_slip_location_screen.dart';

/// Bước cuối của "Phiếu Giao Hàng" — hiển thị điểm lấy hàng đã lưu, cho phép
/// thêm ghi chú cho tài xế và chia sẻ phiếu.
class DeliverySlipDetailScreen extends StatefulWidget {
  const DeliverySlipDetailScreen({super.key});

  @override
  State<DeliverySlipDetailScreen> createState() =>
      _DeliverySlipDetailScreenState();
}

class _DeliverySlipDetailScreenState extends State<DeliverySlipDetailScreen> {
  DeliverySlipInfo? get _info => DeliverySlipStore.current;

  void _changePickupAddress() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DeliverySlipLocationScreen()),
    );
  }

  Future<void> _editNote() async {
    final info = _info;
    if (info == null) return;

    final controller = TextEditingController(text: info.note);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(context, 'Ghi chú lấy hàng cho tài xế', 'Pickup note for driver'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: tr(context, 'Ví dụ: Gọi trước khi đến, lấy hàng ở cổng sau...',
                    'E.g.: Call before arriving, pick up at the back gate...'),
                hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  tr(context, 'Lưu', 'Save'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) {
      setState(() => DeliverySlipStore.updateNote(controller.text.trim()));
    }
  }

  void _shareSlip() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(context, 'Tính năng chia sẻ đang được phát triển',
              'The share feature is under development'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.dark,
        centerTitle: true,
        title: Text(
          tr(context, 'Phiếu Giao Hàng', 'Delivery Slip'),
          style: const TextStyle(
            color: AppColors.dark,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
      ),
      body: info == null
          ? const SizedBox.shrink()
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.only(top: 8),
                      children: [
                        _buildPickupCard(info),
                        const Divider(height: 1),
                        _buildNoteRow(info),
                        const Divider(height: 1, thickness: 6, color: Color(0xFFF5F5F7)),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                          child: Text(
                            tr(context, 'Thông tin đã lưu', 'Saved information'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.dark,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        _buildIllustration(),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            tr(context, 'Chưa có phiếu giao hàng nào được hoàn thành',
                                'No delivery slips have been completed yet'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.dark,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            tr(
                              context,
                              'Các phiếu giao hàng đã có sẵn thông tin người '
                                  'nhận sẽ hiển thị tại đây',
                              'Delivery slips that already have recipient information '
                                  'will be shown here',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13.5, color: Colors.grey[500]),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _shareSlip,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(Icons.ios_share, size: 18),
                        label: Text(
                          tr(context, 'Chia Sẻ Phiếu', 'Share Slip'),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPickupCard(DeliverySlipInfo info) {
    final contactLine = [
      if (info.contactName.isNotEmpty) info.contactName,
      if (info.phone.isNotEmpty) info.phone,
    ].join(' • ');

    return InkWell(
      onTap: _changePickupAddress,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.circle_outlined, color: AppColors.primary, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(context, 'Điểm lấy hàng', 'Pickup location'),
                    style: const TextStyle(fontSize: 12.5, color: AppColors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    info.address,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.dark,
                    ),
                  ),
                  if (contactLine.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      contactLine,
                      style: const TextStyle(fontSize: 13, color: AppColors.grey),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteRow(DeliverySlipInfo info) {
    final hasNote = info.note.isNotEmpty;

    return InkWell(
      onTap: _editNote,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.chat_bubble_outline, color: AppColors.grey, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: hasNote
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(context, 'Ghi chú lấy hàng', 'Pickup note'),
                          style: const TextStyle(fontSize: 12.5, color: AppColors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          info.note,
                          style: const TextStyle(fontSize: 14.5, color: AppColors.dark),
                        ),
                      ],
                    )
                  : Text(
                      tr(context, 'Thêm ghi chú lấy hàng cho tài xế của bạn',
                          'Add a pickup note for your driver'),
                      style: const TextStyle(fontSize: 14.5, color: AppColors.dark),
                    ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    return Center(
      child: SizedBox(
        width: 140,
        height: 120,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              bottom: 0,
              left: 8,
              child: Transform.rotate(
                angle: -0.12,
                child: Container(
                  width: 68,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE0B2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 4,
              right: 4,
              child: Transform.rotate(
                angle: 0.1,
                child: Container(
                  width: 56,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFCC80),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.person, color: Colors.grey[500], size: 34),
              ),
            ),
            Positioned(
              top: 14,
              right: 18,
              child: Icon(Icons.search, color: AppColors.primary, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}
