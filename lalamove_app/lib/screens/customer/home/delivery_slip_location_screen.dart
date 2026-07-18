import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../services/delivery_slip_store.dart';
import '../../../services/maps_service.dart';
import '../../../services/saved_address_store.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';
import 'address_detail_screen.dart';
import 'delivery_slip_detail_screen.dart';
import 'saved_addresses_screen.dart';

/// Bước 1 của "Phiếu Giao Hàng" — chọn địa chỉ người gửi thường dùng.
class DeliverySlipLocationScreen extends StatefulWidget {
  const DeliverySlipLocationScreen({super.key});

  @override
  State<DeliverySlipLocationScreen> createState() =>
      _DeliverySlipLocationScreenState();
}

class _DeliverySlipLocationScreenState
    extends State<DeliverySlipLocationScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool? _locationPermissionGranted;
  bool _isLoadingCurrentLocation = false;
  double? _currentLat;
  double? _currentLng;
  String? _currentAddressLabel;

  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _checkLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    LocationPermission permission = await Geolocator.checkPermission();

    // Tự động hiện popup xin quyền vị trí của hệ điều hành/trình duyệt ngay
    // khi vào màn hình (nếu chưa từng cấp/từ chối vĩnh viễn), không cần
    // người dùng phải nhấn vào banner trước.
    if (serviceEnabled && permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    final granted = serviceEnabled &&
        (permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse);

    if (!mounted) return;
    setState(() => _locationPermissionGranted = granted);

    if (granted) {
      _fetchCurrentLocationLabel();
    }
  }

  Future<void> _fetchCurrentLocationLabel() async {
    setState(() => _isLoadingCurrentLocation = true);
    try {
      final position = await GoogleMapsService.getCurrentLocation();
      if (position != null) {
        final address = await GoogleMapsService.getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (!mounted) return;
        setState(() {
          _currentLat = position.latitude;
          _currentLng = position.longitude;
          _currentAddressLabel = address;
        });
      }
    } catch (e) {
      debugPrint('Error getting current location: $e');
    } finally {
      if (mounted) setState(() => _isLoadingCurrentLocation = false);
    }
  }

  Future<void> _onTapCurrentLocation() async {
    if (_locationPermissionGranted != true) {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      final granted = serviceEnabled &&
          (permission == LocationPermission.always ||
              permission == LocationPermission.whileInUse);

      if (!mounted) return;
      setState(() => _locationPermissionGranted = granted);

      if (granted) {
        await _fetchCurrentLocationLabel();
      }
      return;
    }

    if (_currentLat == null || _currentLng == null) return;

    _goToAddressDetail(
      lat: _currentLat!,
      lng: _currentLng!,
      address: _currentAddressLabel ?? '',
    );
  }

  String get _deliverySlipNote => tr(
        context,
        'Tên này sẽ được hiển thị trên phiếu giao hàng cho người nhận để giúp '
            'nhận biết thông tin người gửi',
        'This name will appear on the delivery slip for the recipient to '
            'identify the sender',
      );

  Future<void> _openSavedAddresses() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SavedAddressesScreen(
          locationType: 'pickup',
          extraNote: _deliverySlipNote,
        ),
      ),
    );
    if (result is Map<String, dynamic> && mounted) {
      _saveAndGoToDetail(result);
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      final suggestions = await GoogleMapsService.getAddressSuggestions(query);
      if (!mounted) return;

      if (suggestions.isNotEmpty) {
        setState(() {
          _searchResults = suggestions;
          _isSearching = false;
        });
      } else {
        final filtered = SavedAddressStore.all.where((addr) =>
            addr.name.toLowerCase().contains(query.toLowerCase()) ||
            addr.address.toLowerCase().contains(query.toLowerCase()));
        setState(() {
          _searchResults = filtered
              .map((addr) => {
                    'main_text': addr.name,
                    'secondary_text': addr.address,
                    'description': '${addr.name}, ${addr.address}',
                    'lat': addr.lat,
                    'lng': addr.lng,
                  })
              .toList();
          _isSearching = false;
        });
      }
    });
  }

  void _selectSearchResult(Map<String, dynamic> result) {
    if (result['lat'] == null || result['lng'] == null) return;
    _goToAddressDetail(
      lat: result['lat'],
      lng: result['lng'],
      address: result['description'] ?? result['secondary_text'] ?? '',
      name: result['main_text'],
    );
  }

  void _selectHistoryEntry(DeliverySlipHistoryEntry entry) {
    _goToAddressDetail(
      lat: entry.lat,
      lng: entry.lng,
      address: entry.address,
      name: entry.name,
    );
  }

  Future<void> _goToAddressDetail({
    required double lat,
    required double lng,
    required String address,
    String? name,
  }) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddressDetailScreen(
          initialLat: lat,
          initialLng: lng,
          initialAddress: address,
          initialName: name,
          locationType: 'pickup',
          extraNote: _deliverySlipNote,
        ),
      ),
    );
    if (result is Map<String, dynamic> && mounted) {
      _saveAndGoToDetail(result);
    }
  }

  void _saveAndGoToDetail(Map<String, dynamic> result) {
    DeliverySlipStore.save(DeliverySlipInfo(
      name: result['name'] ?? tr(context, 'Địa chỉ đã chọn', 'Selected address'),
      address: result['fullAddress'] ?? result['address'] ?? '',
      lat: (result['lat'] as num).toDouble(),
      lng: (result['lng'] as num).toDouble(),
      phone: result['phone'] ?? '',
      contactName: result['contactName'] ?? '',
    ));

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DeliverySlipDetailScreen()),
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
          tr(context, 'Phiếu Giao Hàng', 'Delivery Slip'),
          style: const TextStyle(
            color: AppColors.dark,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Text(
                tr(context, 'Bạn thường giao hàng từ đâu?', 'Where do you usually ship from?'),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
            ),
            _buildSearchBar(),
            Expanded(
              child: _searchController.text.isNotEmpty
                  ? _buildSearchResults()
                  : _buildDefaultContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.lightGrey, width: 1.5),
        ),
        child: Row(
          children: [
            const Icon(Icons.circle_outlined, color: AppColors.primary, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {});
                  _onSearchChanged(value);
                },
                decoration: InputDecoration(
                  hintText: tr(context, 'Từ', 'From'),
                  hintStyle: const TextStyle(color: AppColors.grey, fontSize: 16),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
            if (_searchController.text.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchController.clear();
                  _onSearchChanged('');
                },
                child: const Icon(Icons.clear, color: AppColors.grey, size: 18),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultContent() {
    return ListView(
      children: [
        _buildCurrentLocationRow(),
        const Divider(height: 1),
        InkWell(
          onTap: _openSavedAddresses,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                const Icon(Icons.bookmark, color: AppColors.primary, size: 22),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    tr(context, 'Địa chỉ đã lưu', 'Saved addresses'),
                    style: const TextStyle(fontSize: 15, color: AppColors.dark),
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.grey),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        const SizedBox(height: 8),
        ...DeliverySlipStore.history.map((entry) => Column(
              children: [
                _buildLocationItem(
                  icon: Icons.access_time,
                  name: entry.name,
                  address: entry.address,
                  onTap: () => _selectHistoryEntry(entry),
                ),
                const Divider(height: 1),
              ],
            )),
      ],
    );
  }

  Widget _buildCurrentLocationRow() {
    final permissionOff = _locationPermissionGranted == false;

    return InkWell(
      onTap: _onTapCurrentLocation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.gps_fixed, color: AppColors.dark, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: _isLoadingCurrentLocation
                  ? Text(
                      tr(context, 'Đang xác định vị trí...', 'Getting your location...'),
                      style: const TextStyle(fontSize: 14, color: AppColors.grey),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          permissionOff
                              ? tr(context, 'Quyền truy cập vị trí đang tắt', 'Location access is off')
                              : tr(context, 'Vị trí hiện tại', 'Current location'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          permissionOff
                              ? tr(context, 'Nhấn vào đây để bật', 'Tap here to enable')
                              : (_currentAddressLabel ??
                                  tr(context, 'Đang xác định vị trí...', 'Getting your location...')),
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.grey,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 64, color: AppColors.grey.withOpacity(0.5)),
              const SizedBox(height: 16),
              Text(
                tr(context, 'Không tìm thấy kết quả', 'No results found'),
                style: const TextStyle(fontSize: 16, color: AppColors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: _searchResults.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final result = _searchResults[index];
        return _buildLocationItem(
          icon: Icons.location_on,
          name: result['main_text'] ?? result['description'] ?? '',
          address: result['secondary_text'] ?? '',
          onTap: () => _selectSearchResult(result),
        );
      },
    );
  }

  Widget _buildLocationItem({
    required IconData icon,
    required String name,
    required String address,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.grey, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.dark,
                    ),
                  ),
                  if (address.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      address,
                      style: const TextStyle(fontSize: 13, color: AppColors.grey),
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
}
