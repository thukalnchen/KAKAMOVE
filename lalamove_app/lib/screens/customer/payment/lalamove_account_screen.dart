import 'package:flutter/material.dart';

import '../../../utils/constants.dart';
import '../../../utils/tr.dart';
import 'coupon_screen.dart';
import 'payment_methods_screen.dart';

/// Màn hình "Tài khoản Lalamove" mở từ Drawer > Thanh toán & Coupon.
class LalamoveAccountScreen extends StatelessWidget {
  const LalamoveAccountScreen({super.key});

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
          tr(context, 'Tài khoản Lalamove', 'Lalamove Account'),
          style: const TextStyle(
            color: AppColors.dark,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          _buildItem(
            context,
            icon: Icons.credit_card,
            iconColor: const Color(0xFFF97316),
            label: tr(context, 'Phương thức thanh toán', 'Payment methods'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PaymentMethodsScreen()),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
          _buildItem(
            context,
            icon: Icons.local_offer,
            iconColor: const Color(0xFF14B8A6),
            label: tr(context, 'Coupon', 'Coupon'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CouponScreen()),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F0F0)),
        ],
      ),
    );
  }

  Widget _buildItem(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.dark,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.grey),
          ],
        ),
      ),
    );
  }
}
