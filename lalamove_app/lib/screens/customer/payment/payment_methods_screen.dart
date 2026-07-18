import 'package:flutter/material.dart';

import '../../../utils/constants.dart';
import '../../../utils/tr.dart';

/// Màn hình "Phương thức thanh toán" — chưa kết nối MoMo nên chỉ hiển thị
/// trạng thái trống, nút "Thêm phương thức thanh toán" tạm để trống (chưa
/// nối chức năng thật).
class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr(context, 'Tính năng đang được phát triển', 'This feature is under development'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.dark,
        centerTitle: true,
        title: Text(
          tr(context, 'Phương thức thanh toán', 'Payment methods'),
          style: const TextStyle(
            color: AppColors.dark,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildIllustration(),
            const SizedBox(height: 24),
            Text(
              tr(context, 'Không có phương thức thanh toán nào được lưu', 'No payment method has been saved'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tr(context, 'Liên kết MoMo để thanh toán nhanh hơn.', 'Link MoMo for faster payment.'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => _showComingSoon(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  tr(context, 'Thêm Phương Thức Thanh Toán', 'Add Payment Method'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    return SizedBox(
      width: 140,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 4,
            left: 8,
            child: Transform.rotate(
              angle: -0.35,
              child: Icon(Icons.attach_money, size: 34, color: Colors.green[300]),
            ),
          ),
          Positioned(
            top: 0,
            right: 10,
            child: Transform.rotate(
              angle: 0.3,
              child: Icon(Icons.credit_card, size: 30, color: Colors.blueGrey[200]),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              width: 90,
              height: 70,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.account_balance_wallet,
                      color: Colors.white.withOpacity(0.9), size: 34),
                  const SizedBox(height: 4),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
