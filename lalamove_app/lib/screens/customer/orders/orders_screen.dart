import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/order_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';
import 'order_details_screen.dart';
import 'cancel_order_screen.dart';

/// Màn hình "Đơn hàng của tôi" — tìm kiếm + 3 tab (Đang thực hiện / Đã hoàn
/// thành / Đã hủy), mỗi tab hiển thị trạng thái trống riêng khi chưa có đơn.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  static const Color _orange = Color(0xFFF97316);

  static const List<String> _activeStatuses = [
    'pending',
    'confirmed',
    'accepted',
    'processing',
    'shipped',
    'in_transit',
    'picking_up',
    'delivering',
  ];
  static const List<String> _completedStatuses = ['delivered', 'completed'];
  static const List<String> _cancelledStatuses = ['cancelled', 'rejected'];

  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadOrders());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    if (authProvider.isAuthenticated && authProvider.token != null) {
      await orderProvider.getOrders(token: authProvider.token);
    }
  }

  IconData _getVehicleIcon(String? vehicleType) {
    switch (vehicleType) {
      case 'motorcycle':
        return Icons.two_wheeler;
      case 'van_500':
      case 'van_750':
      case 'van_1000':
        return Icons.local_shipping;
      default:
        return Icons.delivery_dining;
    }
  }

  String _getVehicleText(BuildContext context, String? vehicleType) {
    switch (vehicleType) {
      case 'motorcycle':
        return tr(context, '🏍️ Xe máy', '🏍️ Motorcycle');
      case 'van_500':
        return tr(context, '🚚 Van 500kg', '🚚 Van 500kg');
      case 'van_750':
        return tr(context, '🚚 Van 750kg', '🚚 Van 750kg');
      case 'van_1000':
        return tr(context, '🚚 Van 1000kg', '🚚 Van 1000kg');
      default:
        return tr(context, 'Xe giao hàng', 'Delivery vehicle');
    }
  }

  String _getStatusLabel(BuildContext context, String? status) {
    switch ((status ?? '').toLowerCase()) {
      case 'pending':
        return tr(context, 'Chờ xử lý', 'Pending');
      case 'confirmed':
      case 'accepted':
        return tr(context, 'Đã xác nhận', 'Confirmed');
      case 'processing':
        return tr(context, 'Đang xử lý', 'Processing');
      case 'shipped':
      case 'in_transit':
      case 'delivering':
        return tr(context, 'Đang giao', 'In transit');
      case 'picking_up':
        return tr(context, 'Đang lấy hàng', 'Picking up');
      case 'delivered':
      case 'completed':
        return tr(context, 'Đã giao', 'Delivered');
      case 'cancelled':
      case 'rejected':
        return tr(context, 'Đã hủy', 'Cancelled');
      default:
        return status ?? '';
    }
  }

  bool _canCancelOrder(String status) {
    final cannotCancelStatuses = ['delivered', 'cancelled', 'shipped', 'in_transit'];
    return !cannotCancelStatuses.contains(status);
  }

  List<Map<String, dynamic>> _filterOrders(
    List<Map<String, dynamic>> orders,
    List<String> statuses,
  ) {
    return orders.where((order) {
      final status = (order['status'] ?? '').toString();
      if (!statuses.contains(status)) return false;
      if (_searchQuery.trim().isEmpty) return true;

      final q = _searchQuery.trim().toLowerCase();
      final orderNumber = (order['order_number'] ?? '').toString().toLowerCase();
      final pickup = (order['pickup_address'] ?? '').toString().toLowerCase();
      final delivery = (order['delivery_address'] ?? '').toString().toLowerCase();
      return orderNumber.contains(q) || pickup.contains(q) || delivery.contains(q);
    }).toList();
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
          tr(context, 'Đơn hàng', 'My orders'),
          style: const TextStyle(
            color: AppColors.dark,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildTabBar(),

          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFF0F0F0),
          ),

          Expanded(
            child: ColoredBox(
              // Nền phía dưới trùng với nền của empty_orders.png
              color: Color(0xFFF5F5F5),
              child: Consumer<OrderProvider>(
                builder: (context, orderProvider, child) {
                  if (orderProvider.isLoading &&
                      orderProvider.orders.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: _orange,
                      ),
                    );
                  }

                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOrdersList(
                        _filterOrders(
                          orderProvider.orders,
                          _activeStatuses,
                        ),
                      ),
                      _buildOrdersList(
                        _filterOrders(
                          orderProvider.orders,
                          _completedStatuses,
                        ),
                      ),
                      _buildOrdersList(
                        _filterOrders(
                          orderProvider.orders,
                          _cancelledStatuses,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.search,
              color: Color(0xFF555555),
              size: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: tr(context, 'Tìm kiếm tất cả các đơn hàng', 'Search all orders'),
                  hintStyle: const TextStyle(
                    color: Color(0xFFA5A5A5),
                    fontSize: 16,
                  ),
                  filled: false,
                  fillColor: Colors.transparent,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              ),
            ),
            if (_searchQuery.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                child: const Icon(
                  Icons.clear,
                  color: AppColors.grey,
                  size: 18,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return TabBar(
      controller: _tabController,

      // Ba tab tự chia đều chiều ngang: mỗi tab chiếm 1/3
      isScrollable: false,

      // Tab được chọn có chữ màu đen
      labelColor: AppColors.dark,

      // Tab chưa chọn màu xám
      unselectedLabelColor: AppColors.grey,

      // Đường cam chiếm toàn bộ chiều rộng của từng tab
      indicatorColor: _orange,
      indicatorWeight: 3,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorPadding: EdgeInsets.zero,

      labelStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
      unselectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.w500,
        fontSize: 14,
      ),

      tabs: [
        Tab(text: tr(context, 'Đang thực hiện', 'In progress')),
        Tab(text: tr(context, 'Đã hoàn thành', 'Completed')),
        Tab(text: tr(context, 'Đã hủy', 'Cancelled')),
      ],
    );
  }

  Widget _buildOrdersList(List<Map<String, dynamic>> orders) {
    if (orders.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: _orange,
      onRefresh: _loadOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (context, index) => _buildOrderCard(orders[index]),
      ),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: _orange,
      onRefresh: _loadOrders,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.65,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/vehicles/empty_orders.png',
                    width: 150,
                    height: 170,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tr(context, 'Hiện chưa có đơn hàng', 'No orders yet'),
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF888888),
                      fontWeight: FontWeight.w400,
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

  Widget _buildOrderCard(Map<String, dynamic> order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.lightGrey, width: 1),
      ),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderDetailsScreen(order: order),
            ),
          );
          if (result == true) {
            _loadOrders();
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Icon + Order Number + Status
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppUtils.getStatusColor(order['status']).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _getVehicleIcon(order['vehicle_type']),
                            color: AppUtils.getStatusColor(order['status']),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order['order_number'] ?? 'ORD-XXXX',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _getVehicleText(context, order['vehicle_type']),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.grey,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppUtils.getStatusColor(order['status']),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _getStatusLabel(context, order['status']?.toString()),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Route Info
              Row(
                children: [
                  Column(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        width: 2,
                        height: 30,
                        color: AppColors.lightGrey,
                      ),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order['pickup_address'] ?? tr(context, 'Địa chỉ đón hàng', 'Pickup address'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          order['delivery_address'] ?? tr(context, 'Địa chỉ giao hàng', 'Delivery address'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Footer: Price + Time + Cancel Button + Arrow
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppUtils.formatCurrency(order['total_amount']?.toDouble() ?? 0),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 12,
                              color: AppColors.grey,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                AppUtils.formatDateTime(
                                  DateTime.parse(order['created_at']),
                                ),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.grey,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (_canCancelOrder(order['status'])) ...[
                    const SizedBox(width: 4),
                    SizedBox(
                      height: 28,
                      child: OutlinedButton(
                        onPressed: () => _showCancelDialog(order),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red, width: 1),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 28),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          tr(context, 'Hủy', 'Cancel'),
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: AppColors.grey,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCancelDialog(Map<String, dynamic> order) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CancelOrderScreen(order: order),
      ),
    );

    if (result == true) {
      _loadOrders();
    }
  }
}
