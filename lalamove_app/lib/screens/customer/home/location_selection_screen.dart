import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../services/maps_service.dart';
import '../../../services/saved_address_store.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';
import 'address_detail_screen.dart';
import 'saved_addresses_screen.dart';

/// Bước 1 — tìm kiếm / chọn nhanh vị trí (vị trí hiện tại, đã lưu, lịch sử).
class LocationSelectionScreen extends StatefulWidget {
  final String locationType; // 'pickup', 'dropoff' hoặc 'stop'
  final String? currentLocation;
  final double? currentLat;
  final double? currentLng;

  const LocationSelectionScreen({
    super.key,
    required this.locationType,
    this.currentLocation,
    this.currentLat,
    this.currentLng,
  });

  @override
  State<LocationSelectionScreen> createState() =>
      _LocationSelectionScreenState();
}

class _LocationSelectionScreenState extends State<LocationSelectionScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool? _locationPermissionGranted; // null = chưa kiểm tra xong
  bool _isLoadingCurrentLocation = false;
  double? _currentLat;
  double? _currentLng;
  String? _currentAddressLabel;

  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  Timer? _debounce;

  static const List<Map<String, dynamic>> _recentLocations = [
    {
      'name': 'HQC Hóc Môn',
      'address': 'Khu công nghiệp Tân Tạo, Hóc Môn, Hồ Chí Minh',
      'lat': 10.8627,
      'lng': 106.5948,
    },
  ];

  String _hintText(BuildContext context) {
    switch (widget.locationType) {
      case 'dropoff':
        return tr(context, 'Đến', 'To');
      case 'stop':
        return tr(context, 'Điểm dừng', 'Stop');
      default:
        return tr(context, 'Từ', 'From');
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.currentLocation != null) {
      _searchController.text = widget.currentLocation!;
    }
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
      // Chỉ bật quyền + xác định vị trí ở lần nhấn này.
      // Không tự chuyển trang — người dùng cần nhấn lại lần nữa để vào chi tiết.
      return;
    }

    if (_currentLat == null || _currentLng == null) return;

    _goToAddressDetail(
      lat: _currentLat!,
      lng: _currentLng!,
      address: _currentAddressLabel ?? '',
    );
  }

  Future<void> _openSavedAddresses() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SavedAddressesScreen(locationType: widget.locationType),
      ),
    );
    if (result is Map<String, dynamic> && mounted) {
      Navigator.pop(context, result);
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

  void _selectQuickLocation(Map<String, dynamic> location) {
    _goToAddressDetail(
      lat: location['lat'],
      lng: location['lng'],
      address: location['address'],
      name: location['name'],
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
          locationType: widget.locationType,
        ),
      ),
    );
    if (result is Map<String, dynamic> && mounted) {
      Navigator.pop(context, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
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
      padding: const EdgeInsets.fromLTRB(8, 12, 20, 12),
      child: Container(
        height: 64,
        padding: const EdgeInsets.only(left: 2, right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.lightGrey,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            // Mũi tên nằm trong cùng một khung lớn
            InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(24),
              child: const Padding(
                padding: EdgeInsets.fromLTRB(4, 8, 8, 8),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  color: AppColors.dark,
                  size: 22,
                ),
              ),
            ),

            const SizedBox(width: 10),

            // Icon điểm đi/đến
            Icon(
              widget.locationType == 'dropoff'
                  ? Icons.location_on
                  : Icons.circle_outlined,
              color: AppColors.primary,
              size: 22,
            ),

            const SizedBox(width: 16),

            // TextField không có khung riêng
            Expanded(
              child: TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (value) {
                  setState(() {});
                  _onSearchChanged(value);
                },
                decoration: InputDecoration(
                  hintText: _hintText(context),
                  hintStyle: const TextStyle(
                    color: AppColors.grey,
                    fontSize: 18,
                  ),

                  // Loại bỏ hoàn toàn khung nhỏ của TextField
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,

                  filled: false,
                  isDense: true,
                  isCollapsed: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),

            if (_searchController.text.isNotEmpty)
              InkWell(
                onTap: () {
                  _searchController.clear();
                  _onSearchChanged('');
                  setState(() {});
                },
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(
                    Icons.clear,
                    color: AppColors.grey,
                    size: 19,
                  ),
                ),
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
        ..._recentLocations.map((location) => Column(
              children: [
                _buildLocationItem(
                  icon: Icons.access_time,
                  name: location['name'] as String,
                  address: location['address'] as String,
                  onTap: () => _selectQuickLocation(location),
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
