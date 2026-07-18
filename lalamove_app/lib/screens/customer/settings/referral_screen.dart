import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../providers/auth_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';

/// "Giới thiệu bạn - Cùng nhận quà". Mã giới thiệu được sinh từ id user,
/// chưa có backend theo dõi số lượt giới thiệu nên tạm hiển thị 0.
class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  String _referralCode(BuildContext context) {
    final user = context.read<AuthProvider>().user;
    final id = (user?.id ?? '0').padLeft(6, '0');
    return 'LALA$id';
  }

  Future<void> _inviteFriends(BuildContext context) async {
    final code = _referralCode(context);
    await Share.share(
      tr(
        context,
        'Tải ứng dụng Lalamove và nhập mã giới thiệu $code để cùng '
        'nhận ưu đãi miễn phí 2 đơn Di chuyển nhé!',
        'Download the Lalamove app and enter referral code $code to get '
        '2 free Ride orders together!',
      ),
      subject: tr(context, 'Lời mời từ Lalamove', 'Invitation from Lalamove'),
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
        titleSpacing: 0,
        title: Text(
          tr(context, 'Giới thiệu bạn - Cùng nhận quà', 'Refer a friend – Earn rewards'),
          style: const TextStyle(color: AppColors.dark, fontWeight: FontWeight.w600, fontSize: 17),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatsCard(context),
                  const SizedBox(height: 24),
                  Text(
                    tr(
                      context,
                      'Giới thiệu bạn tải app và lên đơn, cùng nhận ưu đãi miễn phí 2 đơn Di chuyển',
                      'Refer friends to download the app and place an order — get 2 free Ride orders',
                    ),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildStep(
                    icon: Icons.mail_outline,
                    title: tr(context, 'Mời bạn bè ngay', 'Invite friends now'),
                    description: tr(
                      context,
                      'Bạn có thể gửi lời mời đến bất kỳ ai chưa từng tải app và '
                      'đăng ký Tài khoản Lalamove. Mời thêm càng nhiều bạn, nhận '
                      'thêm càng nhiều quà.',
                      'Invite anyone who has not downloaded the app or signed up for a '
                      'Lalamove account. The more friends you invite, the more rewards you earn.',
                    ),
                  ),
                  const SizedBox(height: 22),
                  _buildStep(
                    icon: Icons.card_giftcard_outlined,
                    title: tr(context, 'Nhận miễn phí 2 chuyến Di chuyển Lalamove', 'Get 2 free Lalamove Ride trips'),
                    description: tr(
                      context,
                      'Ưu đãi miễn phí 2 chuyến Di chuyển Lalamove tặng bạn quen '
                      'khi bạn mới tải Lalamove, hoàn thành đăng ký tài khoản qua '
                      'link giới thiệu.',
                      'Your friend gets 2 free Lalamove Ride trips when they download the app '
                      'and complete sign-up via your referral link.',
                    ),
                  ),
                  const SizedBox(height: 22),
                  _buildStep(
                    icon: Icons.redeem_outlined,
                    title: tr(context, 'Đặt đơn và sử dụng ưu đãi', 'Place an order and use your reward'),
                    description: tr(
                      context,
                      'Ưu đãi sẽ được gửi về Tài khoản của bạn sau khi bạn mới '
                      'hoàn thành đơn đầu tiên trong vòng 14 ngày sau khi đăng ký '
                      'thành công.',
                      'Rewards are sent to your account after your friend completes their first '
                      'order within 14 days of successful sign-up.',
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => _inviteFriends(context),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    tr(context, 'Mời bạn bè ngay', 'Invite friends now'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFCE9E4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(context, 'đ0 Tổng ưu đãi nhận được', '₫0 Total rewards earned'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.dark),
                ),
                const SizedBox(height: 4),
                Text(
                  tr(context, '0 giới thiệu thành công', '0 successful referrals'),
                  style: const TextStyle(fontSize: 13, color: AppColors.grey),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.percent, color: Colors.white, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildStep({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 26),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: AppColors.dark),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: TextStyle(fontSize: 13.5, color: Colors.grey[600], height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
