import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';

import '../../../models/ride_vehicle_type.dart';
import '../../../models/vehicle_type.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../services/maps_service.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';
import '../../common/notifications/notification_history_screen.dart';
import '../drivers/favorite_drivers_screen.dart';
import '../orders/orders_screen.dart';
import '../payment/lalamove_account_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/other_settings_screen.dart';
import '../settings/referral_screen.dart';
import 'delivery_slip_screen.dart';
import 'location_selection_screen.dart';
import 'vehicle_selection_screen.dart';

String _homeFormatSchedule(BuildContext context, DateTime time) {
  final now = DateTime.now();
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');

  final isToday = time.year == now.year &&
      time.month == now.month &&
      time.day == now.day;

  final tomorrow = now.add(const Duration(days: 1));
  final isTomorrow = time.year == tomorrow.year &&
      time.month == tomorrow.month &&
      time.day == tomorrow.day;

  if (isToday) {
    return tr(context, 'Hôm nay, $hour:$minute', 'Today, $hour:$minute');
  }

  if (isTomorrow) {
    return tr(context, 'Ngày mai, $hour:$minute', 'Tomorrow, $hour:$minute');
  }

  return '${time.day}/${time.month}, $hour:$minute';
}

class LalamoveHomeTab extends StatefulWidget {
  const LalamoveHomeTab({super.key});

  @override
  State<LalamoveHomeTab> createState() => _LalamoveHomeTabState();
}

class _LalamoveHomeTabState extends State<LalamoveHomeTab>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late TabController _tabController;
  final ScrollController _deliveryScrollController = ScrollController();
  final ScrollController _rideScrollController = ScrollController();
  bool _isScrolled = false;

  static const String _birdWhite = 'assets/images/vehicles/bird_white.png';
  static const String _birdOrange = 'assets/images/vehicles/bird_orange.png';
  static const String _boxAsset = 'assets/images/vehicles/box.png';
  static const String _carAsset = 'assets/images/vehicles/car.png';

  // Pill Giao hàng / Di chuyển — 70% trên cam, 30% trên trắng
  static const double _tabPillInOrange = 61; // ~70% pill trên nền cam
  static const double _tabPillOnWhite = 27;  // ~30% pill trên nền trắng
  static const double _belowPillGap = 10;
  static const double _addressToVehiclesGap = 50;
  static const double _vehiclesTitleToGridGap = 20;

  bool _isScheduled = false;
  DateTime? _scheduledTime;

  Map<String, dynamic>? _pickupLocation;
  final List<Map<String, dynamic>?> _stopLocations = [];
  Map<String, dynamic>? _dropoffLocation;

  // Drawer "current location" state
  static const Color _drawerOrange = Color(0xFFF97316);
  String? _drawerLocationLabel;
  bool _drawerLocationLoading = false;
  bool _drawerLocationPermissionDenied = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _deliveryScrollController.addListener(_handleDeliveryScroll);
    _rideScrollController.addListener(_handleRideScroll);
    _tabController.addListener(_handleTabChange);
  }

  void _handleDeliveryScroll() {
    if (_tabController.index == 0) {
      _updateScrolled(
        _deliveryScrollController.hasClients &&
            _deliveryScrollController.offset > 8,
      );
    }
  }

  void _handleRideScroll() {
    if (_tabController.index == 1) {
      _updateScrolled(
        _rideScrollController.hasClients && _rideScrollController.offset > 8,
      );
    }
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) return;
    if (_tabController.index == 0) {
      _updateScrolled(
        _deliveryScrollController.hasClients &&
            _deliveryScrollController.offset > 8,
      );
    } else {
      _updateScrolled(
        _rideScrollController.hasClients && _rideScrollController.offset > 8,
      );
    }
  }

  @override
  void dispose() {
    _deliveryScrollController.dispose();
    _rideScrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _addStop() {
    setState(() => _stopLocations.add(null));
  }

  void _removeStop(int index) {
    setState(() => _stopLocations.removeAt(index));
  }

  void _showScheduleSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ScheduleBottomSheet(
        isScheduled: _isScheduled,
        scheduledTime: _scheduledTime,
        onConfirm: (isScheduled, scheduledTime) {
          setState(() {
            _isScheduled = isScheduled;
            _scheduledTime = scheduledTime;
          });
        },
      ),
    );
  }

  void _updateScrolled(bool value) {
    if (_isScrolled != value) {
      setState(() => _isScrolled = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildAppDrawer(),
      onDrawerChanged: (isOpen) {
        if (isOpen) _loadDrawerLocation();
      },
      backgroundColor: const Color(0xFFF8F8F8),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDeliveryTab(),
                _buildRideTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppDrawer() {
    final user = context.watch<AuthProvider>().user;
    final displayName =
        (user?.name.isNotEmpty == true ? user!.name : tr(context, 'khách hàng', 'customer'))
            .toLowerCase();
    final screenWidth = MediaQuery.of(context).size.width;

    return Drawer(
      width: screenWidth * 0.85,
      backgroundColor: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header — avatar tròn xám + tên + mũi tên
            InkWell(
              onTap: () => _openFromDrawer(const ProfileScreen()),
              child: Container(
                width: double.infinity,
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(20, 20, 16, 20),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE5E7EB),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Color(0xFF9CA3AF),
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: Color(0xFF9CA3AF),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF0F0F0)),

            // Menu items — chỉ chiếm chiều cao vừa đủ, đẩy vị trí + banner lên sát
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 4),
                children: [
                  _buildDrawerMenuItem(
                    icon: Icons.inventory_2_outlined,
                    label: tr(context, 'Danh sách đặt hàng', 'Order list'),
                    onTap: () => _openFromDrawer(const OrdersScreen()),
                  ),
                  _buildDrawerMenuItem(
                    icon: Icons.account_balance_wallet_outlined,
                    label: tr(context, 'Thanh toán & Coupon', 'Payment & Coupons'),
                    onTap: () => _openFromDrawer(const LalamoveAccountScreen()),
                  ),
                  _buildDrawerMenuItem(
                    icon: Icons.receipt_outlined,
                    label: tr(context, 'Phiếu Giao Hàng', 'Delivery Slip'),
                    onTap: () => _openFromDrawer(const DeliverySlipScreen()),
                  ),
                  _buildDrawerMenuItem(
                    icon: Icons.person_outline,
                    label: tr(context, 'Tài xế yêu thích', 'Favorite drivers'),
                    onTap: () => _openFromDrawer(const FavoriteDriversScreen()),
                  ),
                  _buildDrawerMenuItem(
                    icon: Icons.card_giftcard_outlined,
                    label: tr(context, 'Giới thiệu bạn bè', 'Refer friends'),
                    subtitle: tr(context, 'Nhận coupon', 'Get coupons'),
                    onTap: () => _openFromDrawer(const ReferralScreen()),
                  ),
                  _buildDrawerMenuItem(
                    icon: Icons.support_agent_outlined,
                    label: tr(context, 'Trung tâm trợ giúp', 'Help Center'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/chat');
                    },
                  ),
                  _buildDrawerMenuItem(
                    icon: Icons.settings_outlined,
                    label: tr(context, 'Cài đặt khác', 'Other settings'),
                    onTap: () => _openFromDrawer(const OtherSettingsScreen()),
                  ),
                  const Divider(
                    height: 1,
                    color: Color(0xFFF0F0F0),
                  ),

                  _buildDrawerLocationRow(),
                ],
              ),
            ),

            // Banner quảng cáo sát mép trái, phải và dưới — nhấn vào chuyển
            // sang tab "Ưu Đãi" của màn hình thông báo (icon chuông).
            InkWell(
              onTap: () => _openFromDrawer(
                const NotificationHistoryScreen(initialTabIndex: 1),
              ),
              child: SizedBox(
                width: double.infinity,
                child: Image.asset(
                  'assets/images/vehicles/banner_quang_cao.png',
                  width: double.infinity,
                  fit: BoxFit.fitWidth,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    String? subtitle,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 11,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: _drawerOrange,
              size: 22,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.dark,
                      fontWeight: FontWeight.w500,
                      height: 1.2,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerLocationRow() {
    final locating = tr(context, 'Đang xác định vị trí...', 'Getting your location...');
    final allowLocation =
        tr(context, 'Cho phép truy cập vị trí', 'Allow location access');
    final youAreIn = tr(context, 'Bạn đang ở ', 'You are in ');

    String label;
    if (_drawerLocationLoading) {
      label = locating;
    } else if (_drawerLocationPermissionDenied) {
      label = allowLocation;
    } else if (_drawerLocationLabel != null) {
      label = '$youAreIn$_drawerLocationLabel';
    } else {
      label = allowLocation;
    }

    return InkWell(
      onTap: _drawerLocationLoading
          ? null
          : (_drawerLocationLabel != null && !_drawerLocationPermissionDenied
              ? _pickRegionManually
              : _loadDrawerLocation),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: _drawerLocationLoading
                  ? Text(
                      label,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.grey,
                      ),
                    )
                  : RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 13),
                        children: [
                          TextSpan(
                            text: _drawerLocationPermissionDenied ||
                                    _drawerLocationLabel == null
                                ? ''
                                : youAreIn,
                            style: const TextStyle(color: AppColors.dark),
                          ),
                          TextSpan(
                            text: _drawerLocationPermissionDenied ||
                                    _drawerLocationLabel == null
                                ? allowLocation
                                : _drawerLocationLabel!,
                            style: const TextStyle(
                              color: _drawerOrange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            if (_drawerLocationLoading)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _drawerOrange,
                ),
              )
            else
              const Icon(
                Icons.chevron_right,
                color: _drawerOrange,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadDrawerLocation() async {
    if (_drawerLocationLoading) return;

    setState(() {
      _drawerLocationLoading = true;
      _drawerLocationPermissionDenied = false;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (!serviceEnabled ||
          permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          _drawerLocationPermissionDenied = true;
          _drawerLocationLoading = false;
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      final label = await GoogleMapsService.getShortAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;
      setState(() {
        _drawerLocationLabel = label;
        _drawerLocationPermissionDenied = label == null;
        _drawerLocationLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _drawerLocationLoading = false;
        _drawerLocationPermissionDenied = true;
      });
    }
  }

  void _pickRegionManually() {
    final regions = [
      tr(context, 'Hồ Chí Minh City & Nearby Regions',
          'Ho Chi Minh City & Nearby Regions'),
      tr(context, 'Hà Nội', 'Hanoi'),
      tr(context, 'Đà Nẵng', 'Da Nang'),
      tr(context, 'Cần Thơ', 'Can Tho'),
      tr(context, 'Hải Phòng', 'Hai Phong'),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  tr(context, 'Chọn khu vực', 'Select region'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              ...regions.map((region) => ListTile(
                    leading: const Icon(Icons.location_on_outlined,
                        color: _drawerOrange),
                    title: Text(region),
                    onTap: () {
                      setState(() => _drawerLocationLabel = region);
                      Navigator.pop(context);
                    },
                  )),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _openFromDrawer(Widget screen) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _buildHeader() {
    final headerBg = _isScrolled ? Colors.white : AppColors.primary;
    final headerFg = _isScrolled ? AppColors.dark : Colors.white;
    final birdAsset = _isScrolled ? _birdOrange : _birdWhite;
    final logoTextColor = _isScrolled ? AppColors.primary : Colors.white;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          color: headerBg,
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 12, 0),
                child: Row(
                  children: [
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: Transform.translate(
                        offset: const Offset(0, -2),
                        child: IconButton(
                          onPressed: () =>
                              _scaffoldKey.currentState?.openDrawer(),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          icon: _buildCustomMenuIcon(headerFg),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Transform.translate(
                          offset: const Offset(0, -5),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                birdAsset,
                                width: 22,
                                height: 22,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.flight_takeoff,
                                  color: headerFg,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 0),
                              Transform.translate(
                                offset: const Offset(-5, 0),
                                child: Text(
                                  'LALAMOVE',
                                  style: TextStyle(
                                    color: logoTextColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    fontStyle: FontStyle.italic,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 34,
                      child: Consumer<NotificationProvider>(
                        builder: (context, notificationProvider, _) {
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const NotificationHistoryScreen(),
                                    ),
                                  );
                                },
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: Icon(
                                  Icons.notifications_none_rounded,
                                  color: headerFg,
                                  size: 30,
                                ),
                              ),
                              if (notificationProvider.unreadCount > 0)
                                Positioned(
                                  right: -4,
                                  top: -4,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 18,
                                      minHeight: 18,
                                    ),
                                    child: Text(
                                      notificationProvider.unreadCount > 99
                                          ? '99+'
                                          : '${notificationProvider.unreadCount}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: _tabPillInOrange,
                  color: headerBg,
                ),
                SizedBox(height: _tabPillOnWhite + _belowPillGap),
              ],
            ),
            Positioned(
              left: 20,
              right: 20,
              top: 0,
              child: _buildTabPill(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCustomMenuIcon(Color color) {
  return SizedBox(
    width: 22,
    height: 22,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _menuLine(color, width: 22),

        const SizedBox(height: 5),

        Align(
          alignment: Alignment.centerLeft,
          child: _menuLine(color, width: 16),
        ),

        const SizedBox(height: 5),

        _menuLine(color, width: 22),
      ],
    ),
  );
}

  Widget _menuLine(Color color, {required double width}) {
    return Container(
      width: width,
      height: 2.2,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildTabPill() {
    return AnimatedBuilder(
      animation: _tabController.animation ?? _tabController,
      builder: (context, _) {
        final selectedIndex = _tabController.index;
        return Center(
          child: FractionallySizedBox(
            widthFactor: 0.68,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F1F1),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildSegmentTab(
                      assetPath: _boxAsset,
                      fallbackIcon: Icons.inventory_2_rounded,
                      label: tr(context, 'Giao hàng', 'Delivery'),
                      iconSize: 62,
                      iconOffsetY: -6,
                      isSelected: selectedIndex == 0,
                      onTap: () => _tabController.animateTo(0),
                    ),
                  ),
                  Expanded(
                    child: _buildSegmentTab(
                      assetPath: _carAsset,
                      fallbackIcon: Icons.directions_car_outlined,
                      label: tr(context, 'Di chuyển', 'Ride'),
                      iconOffsetY: -6,
                      isSelected: selectedIndex == 1,
                      onTap: () => _tabController.animateTo(1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSegmentTab({
    required String assetPath,
    required IconData fallbackIcon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    double iconSize = 52,
    double iconOffsetY = 0,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFFF1F1F1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? const Color(0xFFE7E7E7) : Colors.transparent,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: Offset(0, iconOffsetY),
              child: Image.asset(
                assetPath,
                width: iconSize,
                height: iconSize,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  fallbackIcon,
                  size: iconSize - 8,
                  color: isSelected ? AppColors.dark : const Color(0xFF8F8F8F),
                ),
              ),
            ),
            const SizedBox(height: 0),
            Transform.translate(
              offset: Offset(0, assetPath == _boxAsset ? -10 : 0),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.0,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? AppColors.dark : const Color(0xFF8F8F8F),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryTab() {
    final vehicles = VehicleData.vehicles;

    return ListView(
      controller: _deliveryScrollController,
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const SizedBox(height: 12),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _buildLocationCard(),
        ),

        const SizedBox(height: _addressToVehiclesGap),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            tr(context, 'Phương tiện có sẵn', 'Available vehicles'),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF8A8A8A),
              height: 1.0,
            ),
          ),
        ),

        const SizedBox(height: _vehiclesTitleToGridGap),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: vehicles.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 12,
              childAspectRatio: 2.3,
            ),
            itemBuilder: (_, index) => _buildVehicleGridCard(vehicles[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildRideTab() {
    return NotificationListener<UserScrollNotification>(
      onNotification: (notification) {
        if (_tabController.index != 1) return false;
        if (notification.direction == ScrollDirection.idle) {
          _updateScrolled(
            _rideScrollController.hasClients &&
                _rideScrollController.offset > 0,
          );
        } else {
          _updateScrolled(true);
        }
        return false;
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            controller: _rideScrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight + 60),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildLocationCard(),
                  ),

                  const SizedBox(height: _addressToVehiclesGap),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      tr(context, 'Phương tiện có sẵn', 'Available vehicles'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF8A8A8A),
                        height: 1.2,
                      ),
                    ),
                  ),

                  const SizedBox(height: _vehiclesTitleToGridGap),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: RideVehicleData.vehicles.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 12,
                        childAspectRatio: 2.3,
                      ),
                      itemBuilder: (_, index) =>
                          _buildRideVehicleCard(RideVehicleData.vehicles[index]),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildLocationRow(
            icon: _buildCircleDot(AppColors.primary),
            label: _pickupLocation?['name'] ?? tr(context, 'Từ', 'From'),
            isFilled: _pickupLocation != null,
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LocationSelectionScreen(
                    locationType: 'pickup',
                    currentLocation: _pickupLocation?['fullAddress'],
                    currentLat: _pickupLocation?['lat'],
                    currentLng: _pickupLocation?['lng'],
                  ),
                ),
              );
              if (result is Map<String, dynamic>) {
                setState(() => _pickupLocation = result);
              }
            },
          ),
          ..._buildStopRows(),
          _buildDashedDivider(),
          _buildLocationRow(
            icon: const Icon(
              Icons.location_on,
              color: AppColors.primary,
              size: 22,
            ),
            label: _stopLocations.isNotEmpty
                ? (_dropoffLocation?['name'] ??
                    tr(context, 'Điểm cuối', 'Final stop'))
                : (_dropoffLocation?['name'] ?? tr(context, 'Đến', 'To')),
            isFilled: _dropoffLocation != null,
            showRemove: _stopLocations.isNotEmpty,
            onRemove: _stopLocations.isNotEmpty
                ? () => setState(() => _dropoffLocation = null)
                : null,
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LocationSelectionScreen(
                    locationType: 'dropoff',
                    currentLocation: _dropoffLocation?['fullAddress'],
                    currentLat: _dropoffLocation?['lat'],
                    currentLng: _dropoffLocation?['lng'],
                  ),
                ),
              );
              if (result is Map<String, dynamic>) {
                setState(() => _dropoffLocation = result);
              }
            },
          ),
          _buildDashedDivider(),
          const SizedBox(height: 8),
          _buildAddStopAndScheduleRow(),
        ],
      ),
    );
  }

  List<Widget> _buildStopRows() {
    if (_stopLocations.isEmpty) return [];

    final rows = <Widget>[];
    for (int index = 0; index < _stopLocations.length; index++) {
      rows.add(_buildDashedDivider());
      rows.add(
        _buildLocationRow(
          icon: _buildCircleDot(Colors.grey.shade400),
          label: _stopLocations[index]?['name'] ??
              tr(context, 'Điểm dừng', 'Stop'),
          isFilled: _stopLocations[index] != null,
          showRemove: true,
          onRemove: () => _removeStop(index),
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LocationSelectionScreen(
                  locationType: 'stop',
                  currentLocation: _stopLocations[index]?['fullAddress'],
                  currentLat: _stopLocations[index]?['lat'],
                  currentLng: _stopLocations[index]?['lng'],
                ),
              ),
            );
            if (result is Map<String, dynamic>) {
              setState(() => _stopLocations[index] = result);
            }
          },
        ),
      );
    }
    return rows;
  }

  Widget _buildLocationRow({
    required Widget icon,
    required String label,
    required bool isFilled,
    required VoidCallback onTap,
    bool showRemove = false,
    VoidCallback? onRemove,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 1),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE9E9E9)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Transform.translate(
                  offset: const Offset(-5, 0),
                  child: Center(child: icon),
                ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isFilled ? AppColors.dark : const Color(0xFFAAAAAA),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (showRemove && onRemove != null)
              GestureDetector(
                onTap: onRemove,
                child: const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.close, size: 18, color: AppColors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashedDivider() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 20, top: 2, bottom: 2),
        child: SizedBox(
          width: 2,
          height: 12,
          child: CustomPaint(painter: DashedLinePainter()),
        ),
      ),
    );
  }

  Widget _buildCircleDot(Color color) {
    return Container(
      width: 15,
      height: 15,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 3),
      ),
    );
  }

  Widget _buildAddStopAndScheduleRow() {
    String scheduleLabel = tr(context, 'Đặt ngay', 'Book now');
    if (_isScheduled && _scheduledTime != null) {
      scheduleLabel = _homeFormatSchedule(context, _scheduledTime!);
    }

    return Row(
      children: [
        Transform.translate(
          offset: const Offset(1, 0),
          child: InkWell(
            onTap: _addStop,
            borderRadius: BorderRadius.circular(27),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300, width: 1.5),
              ),
              child: const Icon(Icons.add, size: 20, color: AppColors.dark),
            ),
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: _showScheduleSheet,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.grey.shade300, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.access_time, size: 16, color: AppColors.dark),
                const SizedBox(width: 5),
                Text(
                  scheduleLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: AppColors.dark,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVehicleGridCard(VehicleType vehicle) {
    final vehicleLabel = vehicle.displayName(context);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        if (_pickupLocation == null || _dropoffLocation == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(tr(context,
                  'Vui lòng chọn điểm lấy hàng và giao hàng',
                  'Please select pickup and drop-off locations')),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VehicleSelectionScreen(
              vehicle: vehicle,
              pickupLocation: _pickupLocation!,
              dropoffLocation: _dropoffLocation!,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8E8E8)),
        ),
        child: Row(
          children: [
            _buildVehicleImage(vehicle.assetPath, vehicle.icon, vehicle.iconColor,
                isPackage: vehicle.isPackage),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                vehicleLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: vehicleLabel.length > 14 ? 11.5 : 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dark,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRideVehicleCard(RideVehicleType vehicle) {
    final vehicleLabel = vehicle.displayName(context);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        if (_pickupLocation == null || _dropoffLocation == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(tr(context,
                  'Vui lòng chọn điểm đón và điểm đến',
                  'Please select pickup and destination')),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VehicleSelectionScreen(
              vehicle: vehicle.toVehicleType(),
              pickupLocation: _pickupLocation!,
              dropoffLocation: _dropoffLocation!,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8E8E8)),
        ),
        child: Row(
          children: [
            _buildVehicleImage(
              vehicle.assetPath,
              Icons.directions_car_outlined,
              AppColors.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                vehicleLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: vehicleLabel.length > 14 ? 11.5 : 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dark,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleImage(
    String assetPath,
    IconData fallbackIcon,
    Color fallbackColor, {
    bool isPackage = false,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Image.asset(
          assetPath,
          width: 52,
          height: 52,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Icon(
            fallbackIcon,
            size: 28,
            color: fallbackColor,
          ),
        ),
        if (isPackage)
          Positioned(
            left: -2,
            bottom: -2,
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: Colors.black87,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.access_time, color: Colors.white, size: 13),
            ),
          ),
      ],
    );
  }
}

class _ScheduleBottomSheet extends StatefulWidget {
  final bool isScheduled;
  final DateTime? scheduledTime;
  final void Function(bool isScheduled, DateTime? scheduledTime) onConfirm;

  const _ScheduleBottomSheet({
    required this.isScheduled,
    required this.scheduledTime,
    required this.onConfirm,
  });

  @override
  State<_ScheduleBottomSheet> createState() => _ScheduleBottomSheetState();
}

class _ScheduleBottomSheetState extends State<_ScheduleBottomSheet> {
  late bool _isScheduled;
  late DateTime _selectedTime;

  late int _selectedDayIndex;
  late int _selectedHour;
  late int _selectedMinute;

  late FixedExtentScrollController _dayController;
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;

  @override
  void initState() {
    super.initState();

    _isScheduled = widget.isScheduled;

    final now = DateTime.now();
    _selectedTime = widget.scheduledTime != null &&
            widget.scheduledTime!.isAfter(now)
        ? widget.scheduledTime!
        : now.add(const Duration(minutes: 30));

    final today = DateTime(now.year, now.month, now.day);
    final selectedDate = DateTime(
      _selectedTime.year,
      _selectedTime.month,
      _selectedTime.day,
    );

    // index 0 = hôm qua
    // index 1 = hôm nay
    // index 2 = ngày mai
    _selectedDayIndex =
        (selectedDate.difference(today).inDays + 1).clamp(0, 7).toInt();

    _selectedHour = _selectedTime.hour;
    _selectedMinute = _selectedTime.minute;

    _dayController = FixedExtentScrollController(
      initialItem: _selectedDayIndex,
    );
    _hourController = FixedExtentScrollController(
      initialItem: _selectedHour,
    );
    _minuteController = FixedExtentScrollController(
      initialItem: _selectedMinute,
    );
  }

  @override
  void dispose() {
    _dayController.dispose();
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  DateTime _dateForDayIndex(int index) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // index 0 = hôm qua
    // index 1 = hôm nay
    // index 2 = ngày mai
    return today.add(Duration(days: index - 1));
  }

  String _weekdayLabelVi(DateTime date) {
    switch (date.weekday) {
      case DateTime.monday:
        return 'T.2';
      case DateTime.tuesday:
        return 'T.3';
      case DateTime.wednesday:
        return 'T.4';
      case DateTime.thursday:
        return 'T.5';
      case DateTime.friday:
        return 'T.6';
      case DateTime.saturday:
        return 'T.7';
      case DateTime.sunday:
        return 'CN';
      default:
        return '';
    }
  }

  String _weekdayLabelEn(DateTime date) {
    switch (date.weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
        return 'Sun';
      default:
        return '';
    }
  }

  String _dayPickerLabel(int index) {
    final date = _dateForDayIndex(index);

    if (index == 0) return tr(context, 'Hôm qua', 'Yesterday');
    if (index == 1) return tr(context, 'Hôm nay', 'Today');
    if (index == 2) return tr(context, 'Ngày mai', 'Tomorrow');

    return tr(
      context,
      '${_weekdayLabelVi(date)} Th${date.month} ${date.day}',
      '${_weekdayLabelEn(date)}, ${date.month}/${date.day}',
    );
  }

  void _updateSelectedTime() {
    final date = _dateForDayIndex(_selectedDayIndex);

    _selectedTime = DateTime(
      date.year,
      date.month,
      date.day,
      _selectedHour,
      _selectedMinute,
    );
  }

  String _formatSchedule(DateTime time) => _homeFormatSchedule(context, time);

  Widget _orangeCheck() {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.check,
        color: Colors.white,
        size: 18,
      ),
    );
  }

  Widget _buildScheduleWheelPicker() {
    const double pickerHeight = 190;
    const double itemExtent = 56;
    const double lineTop = (pickerHeight - itemExtent) / 2;
    const double lineBottom = lineTop + itemExtent;

    return SizedBox(
      height: pickerHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: -20,
            right: -20,
            top: lineTop,
            child: Container(
              height: 1,
              color: const Color(0xFF8A8A8A),
            ),
          ),

          Positioned(
            left: -20,
            right: -20,
            top: lineBottom,
            child: Container(
              height: 1,
              color: const Color(0xFF8A8A8A),
            ),
          ),

          Row(
            children: [
              Expanded(
                flex: 3,
                child: CupertinoPicker(
                  scrollController: _dayController,
                  itemExtent: itemExtent,
                  selectionOverlay: const SizedBox.shrink(),
                  onSelectedItemChanged: (index) {
                    setState(() {
                      _selectedDayIndex = index;
                      _updateSelectedTime();
                    });
                  },
                  children: List.generate(
                    8,
                    (index) {
                      final isSelected = index == _selectedDayIndex;

                      return Center(
                        child: Text(
                          _dayPickerLabel(index),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                                isSelected ? FontWeight.w500 : FontWeight.w400,
                            color: isSelected
                                ? AppColors.dark
                                : const Color(0xFF777777),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              Expanded(
                child: CupertinoPicker(
                  scrollController: _hourController,
                  itemExtent: itemExtent,
                  selectionOverlay: const SizedBox.shrink(),
                  onSelectedItemChanged: (index) {
                    setState(() {
                      _selectedHour = index;
                      _updateSelectedTime();
                    });
                  },
                  children: List.generate(
                    24,
                    (index) {
                      final isSelected = index == _selectedHour;

                      return Center(
                        child: Text(
                          index.toString().padLeft(2, '0'),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                                isSelected ? FontWeight.w500 : FontWeight.w400,
                            color: isSelected
                                ? AppColors.dark
                                : const Color(0xFF777777),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              Expanded(
                child: CupertinoPicker(
                  scrollController: _minuteController,
                  itemExtent: itemExtent,
                  selectionOverlay: const SizedBox.shrink(),
                  onSelectedItemChanged: (index) {
                    setState(() {
                      _selectedMinute = index;
                      _updateSelectedTime();
                    });
                  },
                  children: List.generate(
                    60,
                    (index) {
                      final isSelected = index == _selectedMinute;

                      return Center(
                        child: Text(
                          index.toString().padLeft(2, '0'),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                                isSelected ? FontWeight.w500 : FontWeight.w400,
                            color: isSelected
                                ? AppColors.dark
                                : const Color(0xFF777777),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(context, 'Thời gian nhận đơn', 'Pickup time'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.dark,
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 42,
              child: ListTile(
                dense: true,
                visualDensity: const VisualDensity(vertical: -4),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.alarm,
                  size: 26,
                  color: Color(0xFF666666),
                ),
                title: Text(
                  tr(context, 'Ngay bây giờ', 'Right now'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.dark,
                  ),
                ),
                trailing: !_isScheduled ? _orangeCheck() : null,
                onTap: () {
                  setState(() => _isScheduled = false);

                  widget.onConfirm(false, null);

                  Navigator.pop(context);
                },
              ),
            ),

            const Divider(
              height: 6,
              thickness: 1,
              color: Color(0xFFEDEDED),
              indent: 52,
            ),

            SizedBox(
              height: 44,
              child: ListTile(
                dense: true,
                visualDensity: const VisualDensity(vertical: -4),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.calendar_month_outlined,
                  size: 26,
                  color: Color(0xFF666666),
                ),
                title: Text(
                  _isScheduled
                      ? _formatSchedule(_selectedTime)
                      : tr(context, 'Đặt lịch giao và nhận hàng',
                          'Schedule pickup and delivery'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.dark,
                  ),
                ),
                trailing: _isScheduled ? _orangeCheck() : null,
                onTap: () {
                  setState(() => _isScheduled = true);
                },
              ),
            ),

            if (_isScheduled) ...[
              const SizedBox(height: 16),

              _buildScheduleWheelPicker(),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: () {
                    widget.onConfirm(true, _selectedTime);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    tr(context, 'Đặt lịch giao', 'Schedule delivery'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.grey.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const dashHeight = 2.5;

    final firstStart = 0.0;
    final middleStart = (size.height - dashHeight) / 2;
    final lastStart = size.height - dashHeight;

    canvas.drawLine(
      Offset(0, firstStart),
      Offset(0, firstStart + dashHeight),
      paint,
    );

    canvas.drawLine(
      Offset(0, middleStart),
      Offset(0, middleStart + dashHeight),
      paint,
    );

    canvas.drawLine(
      Offset(0, lastStart),
      Offset(0, lastStart + dashHeight),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}