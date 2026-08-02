import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../services/maps_service.dart';
import '../../../services/saved_address_store.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';

/// Bước 2 — bản đồ xác nhận vị trí + chi tiết địa chỉ (số phòng, SĐT, tên liên lạc).
class AddressDetailScreen extends StatefulWidget {
  final double initialLat;
  final double initialLng;
  final String initialAddress;
  final String? initialName;
  final String locationType; // 'pickup', 'dropoff' hoặc 'stop'
  final String? extraNote; // ghi chú phụ hiển thị dưới ô "Tên Liên lạc"

  const AddressDetailScreen({
    super.key,
    required this.initialLat,
    required this.initialLng,
    required this.initialAddress,
    this.initialName,
    this.locationType = 'pickup',
    this.extraNote,
  });

  @override
  State<AddressDetailScreen> createState() => _AddressDetailScreenState();
}

class _AddressDetailScreenState extends State<AddressDetailScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _floorController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _contactNameController = TextEditingController();

  late LatLng _position;
  late String _address;
  bool _saveThisAddress = false;
  bool _isLoadingAddress = false;

  @override
  void initState() {
    super.initState();
    _position = LatLng(widget.initialLat, widget.initialLng);
    _address = widget.initialAddress;
  }

  @override
  void dispose() {
    _floorController.dispose();
    _phoneController.dispose();
    _contactNameController.dispose();
    super.dispose();
  }

  String _shortName(BuildContext context) {
    if (widget.initialName != null && widget.initialName!.isNotEmpty) {
      return widget.initialName!;
    }
    if (_address.isEmpty) {
      return tr(context, 'Vị trí đã chọn', 'Selected location');
    }
    return _address.split(',').first;
  }

  Future<void> _onMapTapped(LatLng point) async {
    setState(() {
      _position = point;
      _isLoadingAddress = true;
    });

    final address = await GoogleMapsService.getAddressFromCoordinates(
      point.latitude,
      point.longitude,
    );

    if (!mounted) return;
    setState(() {
      if (address != null) _address = address;
      _isLoadingAddress = false;
    });
  }

  void _confirm() {
    if (_saveThisAddress) {
      SavedAddressStore.add(SavedAddressEntry(
        name: _shortName(context),
        address: _address,
        lat: _position.latitude,
        lng: _position.longitude,
      ));
    }

    Navigator.pop(context, {
      'name': _shortName(context),
      'address': _address,
      'fullAddress': _address,
      'lat': _position.latitude,
      'lng': _position.longitude,
      'floor': _floorController.text.trim(),
      'phone': _phoneController.text.trim(),
      'contactName': _contactNameController.text.trim(),
    });
  }

  bool get _isDropoff => widget.locationType == 'dropoff';

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final keyboardOpen = bottomInset > 0;
    final screenHeight = MediaQuery.sizeOf(context).height;
    // Bản đồ cố định ~36% màn hình (ngắn như layout cũ), thu nhỏ khi gõ bàn phím.
    final mapHeight = keyboardOpen
        ? screenHeight * 0.2
        : (screenHeight * 0.36).clamp(220.0, 320.0);

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: _buildHeader(),
          ),
          SizedBox(
            height: mapHeight,
            child: _buildMap(),
          ),
          if (_isDropoff && !keyboardOpen) _buildDeliverySlipBanner(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: bottomInset),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: _buildDetailForm(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliverySlipBanner() {
    return InkWell(
      onTap: _showDeliverySlipInfo,
      child: Container(
        width: double.infinity,
        color: const Color(0xFFE3F1FB),
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(context,
                        'Bạn muốn người nhận cung cấp thông tin nhận hàng cho mình?',
                        'Want the recipient to fill in delivery details for you?'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.dark,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(context, 'Trải nghiệm Phiếu Giao Hàng ngay!',
                        'Try Delivery Slip now!'),
                    style: const TextStyle(fontSize: 13, color: AppColors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.info, color: Color(0xFF2F80ED), size: 22),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeliverySlipInfo() {
    showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.55),
    builder: (sheetContext) {
      return FractionallySizedBox(
        heightFactor: 0.50,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(30, 18, 30, 18),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Image.asset(
                    'assets/images/vehicles/anh_den.png',
                    width: 115,
                    height: 115,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  tr(context,
                      'Bạn muốn người nhận cung cấp thông tin '
                      'nhận hàng cho mình?',
                      'Want the recipient to fill in delivery details for you?'),
                  style: const TextStyle(
                    fontSize: 19,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  tr(context,
                      'Tiết kiệm thời gian và hạn chế lỗi đặt đơn bằng cách '
                      'sử dụng Phiếu Giao Hàng. Chia sẻ phiếu từ trang chủ '
                      'đến người nhận để điền thông tin.',
                      'Save time and reduce order errors with Delivery Slip. '
                      'Share a slip from the home screen so the recipient can fill in their details.'),
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.4,
                    color: AppColors.grey,
                  ),
                ),

                const Spacer(),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      tr(context, 'Đã hiểu', 'Got it'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.dark),
            onPressed: () => Navigator.pop(context),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 14),
            child: Icon(Icons.location_on, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _shortName(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: AppColors.grey),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.grey, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildMap() {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _position,
            initialZoom: 16,
            onTap: (tapPosition, point) => _onMapTapped(point),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.lalamove.delivery',
              maxZoom: 19,
            ),
            MarkerLayer(
              markers: [
                Marker(
                  width: 44,
                  height: 44,
                  point: _position,
                  child: const Icon(
                    Icons.location_on,
                    color: AppColors.primary,
                    size: 44,
                  ),
                ),
              ],
            ),
          ],
        ),
        if (_isLoadingAddress)
          Positioned(
            top: 12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            mini: true,
            backgroundColor: Colors.white,
            onPressed: () => _mapController.move(_position, 16),
            child: const Icon(Icons.my_location, color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailForm() {
    const Color hintColor = Color(0xFF9E9E9E);
    const Color borderColor = Color(0xFFE5E5E5);
    const Color checkboxColor = Color(0xFF9E9E9E);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          16 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr(context, 'Chi tiết địa chỉ', 'Address details'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),

              const SizedBox(height: 16),

              // Số tầng hoặc số phòng
              TextField(
                controller: _floorController,
                decoration: InputDecoration(
                  hintText: tr(context, 'Số tầng hoặc số phòng', 'Floor or unit number'),
                  hintStyle: const TextStyle(
                    fontSize: 15,
                    color: hintColor,
                    fontWeight: FontWeight.w400,
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(10),
                    ),
                    borderSide: BorderSide(
                      color: borderColor,
                      width: 1,
                    ),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(10),
                    ),
                    borderSide: BorderSide(
                      color: AppColors.primary,
                      width: 1.2,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Số điện thoại
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: tr(context, 'Số điện thoại', 'Phone number'),
                  hintStyle: const TextStyle(
                    fontSize: 15,
                    color: hintColor,
                    fontWeight: FontWeight.w400,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 0,
                    minHeight: 0,
                  ),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(
                      left: 14,
                      right: 8,
                    ),
                    child: Text(
                      '+84',
                      style: TextStyle(
                        fontSize: 15,
                        color: hintColor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  suffixIcon: const Icon(
                    Icons.contact_phone_outlined,
                    color: hintColor,
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(10),
                    ),
                    borderSide: BorderSide(
                      color: borderColor,
                      width: 1,
                    ),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(10),
                    ),
                    borderSide: BorderSide(
                      color: AppColors.primary,
                      width: 1.2,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Tên liên lạc
              TextField(
                controller: _contactNameController,
                decoration: InputDecoration(
                  hintText: tr(context, 'Tên Liên lạc', 'Contact name'),
                  hintStyle: const TextStyle(
                    fontSize: 15,
                    color: hintColor,
                    fontWeight: FontWeight.w400,
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(10),
                    ),
                    borderSide: BorderSide(
                      color: borderColor,
                      width: 1,
                    ),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(10),
                    ),
                    borderSide: BorderSide(
                      color: AppColors.primary,
                      width: 1.2,
                    ),
                  ),
                ),
              ),

              if (widget.extraNote != null) ...[
                const SizedBox(height: 8),
                Text(
                  widget.extraNote!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: hintColor,
                    height: 1.3,
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Lưu địa chỉ
              Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _saveThisAddress,
                      activeColor: AppColors.primary,
                      checkColor: Colors.white,
                      side: const BorderSide(
                        color: checkboxColor,
                        width: 2,
                      ),
                      materialTapTargetSize:
                          MaterialTapTargetSize.shrinkWrap,
                      onChanged: (value) {
                        setState(() {
                          _saveThisAddress = value ?? false;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _saveThisAddress = !_saveThisAddress;
                      });
                    },
                    child: Text(
                      tr(context, 'Lưu địa chỉ này', 'Save this address'),
                      style: const TextStyle(
                        fontSize: 14,
                        color: hintColor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Nút xác nhận
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _confirm,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    tr(context, 'Xác nhận', 'Confirm'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
}
