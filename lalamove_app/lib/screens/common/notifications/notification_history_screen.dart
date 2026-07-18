import 'package:flutter/material.dart';

import '../../../utils/tr.dart';

/// Màn hình "Tin nhắn" mở từ icon chuông ở trang chủ.
/// Gồm 2 tab: Thông báo / Ưu Đãi — hiện để trống, sẽ nối dữ liệu sau.
class NotificationHistoryScreen extends StatefulWidget {
  final int initialTabIndex; // 0 = Thông báo, 1 = Ưu Đãi

  const NotificationHistoryScreen({Key? key, this.initialTabIndex = 0})
      : super(key: key);

  @override
  State<NotificationHistoryScreen> createState() =>
      _NotificationHistoryScreenState();
}

class _NotificationHistoryScreenState extends State<NotificationHistoryScreen>
    with SingleTickerProviderStateMixin {
  static const Color _orange = Color(0xFFF97316);

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        centerTitle: true,
        title: Text(
          tr(context, 'Tin nhắn', 'Messages'),
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: _orange,
          unselectedLabelColor: Colors.grey,
          indicatorColor: _orange,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600),
          tabs: [
            Tab(text: tr(context, 'Thông báo', 'Notifications')),
            Tab(text: tr(context, 'Ưu Đãi', 'Promotions')),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        // TODO: nối dữ liệu thông báo / ưu đãi thật sau
        children: [
          _EmptyMessagesView(
            icon: Icons.notifications_none_rounded,
            message: tr(context, 'Chưa có thông báo nào', 'No notifications yet'),
          ),
          _EmptyMessagesView(
            icon: Icons.local_offer_outlined,
            message: tr(context, 'Chưa có ưu đãi nào', 'No promotions yet'),
          ),
        ],
      ),
    );
  }
}

class _EmptyMessagesView extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyMessagesView({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 72, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(fontSize: 15, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
