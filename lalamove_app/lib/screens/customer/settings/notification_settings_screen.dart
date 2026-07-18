import 'package:flutter/material.dart';

import '../../../services/app_settings_store.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';

/// Thiết lập thông báo — bật/tắt áp dụng ngay, lưu tạm trong bộ nhớ.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  Widget _buildSectionHeader(String title, String description) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.dark),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(fontSize: 12.5, color: Colors.grey[500], height: 1.3),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 15, color: AppColors.dark)),
          ),
          Switch(
            value: value,
            activeThumbColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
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
          tr(context, 'Thông báo', 'Notifications'),
          style: const TextStyle(color: AppColors.dark, fontWeight: FontWeight.w600, fontSize: 17),
        ),
      ),
      body: ListView(
        children: [
          _buildSectionHeader(
            tr(context, 'Ưu đãi và Khuyến mại', 'Offers & promotions'),
            tr(
              context,
              'Nhận thông báo về các chương trình ưu đãi, phần thưởng và hoàn tiền.',
              'Get notified about offers, rewards, and cashback.',
            ),
          ),
          _buildToggleRow(
            label: tr(context, 'Thông báo', 'Push notifications'),
            value: AppSettingsStore.promoNotification,
            onChanged: (v) => setState(() => AppSettingsStore.promoNotification = v),
          ),
          const Divider(height: 1, indent: 20, endIndent: 20),
          _buildToggleRow(
            label: tr(context, 'E-mail', 'Email'),
            value: AppSettingsStore.promoEmail,
            onChanged: (v) => setState(() => AppSettingsStore.promoEmail = v),
          ),
          const Divider(height: 1, indent: 20, endIndent: 20),
          _buildToggleRow(
            label: tr(context, 'tin nhắn', 'SMS'),
            value: AppSettingsStore.promoSms,
            onChanged: (v) => setState(() => AppSettingsStore.promoSms = v),
          ),
          const SizedBox(height: 12),
          _buildSectionHeader(
            tr(context, 'Cập nhật đơn hàng', 'Order updates'),
            tr(
              context,
              'Nhận thông tin cập nhật về trạng thái đơn hàng và các tính năng mới của ứng dụng.',
              'Get updates on order status and new app features.',
            ),
          ),
          _buildToggleRow(
            label: tr(context, 'Thông báo', 'Push notifications'),
            value: AppSettingsStore.orderUpdateNotification,
            onChanged: (v) => setState(() => AppSettingsStore.orderUpdateNotification = v),
          ),
        ],
      ),
    );
  }
}
