import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../models/vehicle_type.dart';
import '../utils/currency_formatter.dart';

class GoogleMapsService {
  // Using Nominatim API (OpenStreetMap) - 100% FREE!
  // No API key needed
  static const String _nominatimBaseUrl = 'https://nominatim.openstreetmap.org';

  // OSRM (Open Source Routing Machine) - định tuyến thực tế trên dữ liệu
  // OpenStreetMap, server demo công khai, miễn phí, không cần API key.
  static const String _osrmBaseUrl = 'https://router.project-osrm.org';
  
  // Get current location
  static Future<Position?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  // Get address suggestions using Nominatim (OpenStreetMap) - FREE!
  static Future<List<Map<String, dynamic>>> getAddressSuggestions(String input) async {
    if (input.isEmpty) {
      return [];
    }

    final url = Uri.parse(
      '$_nominatimBaseUrl/search'
      '?q=${Uri.encodeComponent(input)}'
      '&format=json'
      '&countrycodes=vn' // Limit to Vietnam
      '&limit=5'
      '&addressdetails=1',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'LalamoveDeliveryApp/1.0', // Required by Nominatim
        },
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((place) {
          return {
            'place_id': place['place_id'].toString(),
            'description': place['display_name'],
            'main_text': place['name'] ?? place['display_name'].split(',')[0],
            'secondary_text': place['display_name'].split(',').skip(1).join(',').trim(),
            'lat': double.parse(place['lat']),
            'lng': double.parse(place['lon']),
          };
        }).toList();
      }
    } catch (e) {
      print('Error getting address suggestions: $e');
    }
    return [];
  }

  // Get place details - for Nominatim, we already have lat/lng in search results
  static Future<Map<String, dynamic>?> getPlaceDetails(String placeId) async {
    final url = Uri.parse(
      '$_nominatimBaseUrl/lookup'
      '?osm_ids=N$placeId'
      '&format=json'
      '&addressdetails=1',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'LalamoveDeliveryApp/1.0',
        },
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (data.isNotEmpty) {
          final place = data[0];
          return {
            'lat': double.parse(place['lat']),
            'lng': double.parse(place['lon']),
            'formatted_address': place['display_name'],
            'name': place['name'] ?? place['display_name'].split(',')[0],
          };
        }
      }
    } catch (e) {
      print('Error getting place details: $e');
    }
    return null;
  }

  // Calculate distance and duration between two points.
  // Ưu tiên dùng OSRM (định tuyến thực tế theo đường đi, dữ liệu OpenStreetMap).
  // Nếu OSRM lỗi/timeout/không phản hồi thì tự động fallback sang công thức
  // Haversine (khoảng cách đường thẳng) để app vẫn hoạt động được.
  static Future<Map<String, dynamic>?> calculateDistance({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    final osrmResult = await _calculateDistanceViaOsrm(
      originLat: originLat,
      originLng: originLng,
      destLat: destLat,
      destLng: destLng,
    );
    if (osrmResult != null) {
      return osrmResult;
    }

    print('⚠️ OSRM không khả dụng, dùng fallback Haversine (đường thẳng)');
    return _calculateDistanceViaHaversine(
      originLat: originLat,
      originLng: originLng,
      destLat: destLat,
      destLng: destLng,
    );
  }

  // Định tuyến thực tế qua OSRM (Open Source Routing Machine) - server demo
  // công khai chạy trên dữ liệu OpenStreetMap. Trả về null nếu có bất kỳ lỗi
  // nào (mạng, timeout, HTTP lỗi, hoặc không tìm được tuyến đường) để phía
  // gọi tự chuyển sang fallback.
  static Future<Map<String, dynamic>?> _calculateDistanceViaOsrm({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    // OSRM dùng thứ tự lng,lat (ngược với lat,lng thông thường)
    final url = Uri.parse(
      '$_osrmBaseUrl/route/v1/driving/'
      '$originLng,$originLat;$destLng,$destLat'
      '?overview=false&alternatives=false&steps=false',
    );

    try {
      final response = await http
          .get(url, headers: {'User-Agent': 'LalamoveDeliveryApp/1.0'})
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        print('⚠️ OSRM HTTP ${response.statusCode}');
        return null;
      }

      final data = json.decode(response.body);
      if (data['code'] != 'Ok' ||
          data['routes'] == null ||
          (data['routes'] as List).isEmpty) {
        print('⚠️ OSRM không tìm được tuyến đường: ${data['code']}');
        return null;
      }

      final route = data['routes'][0];
      final distanceInMeters = (route['distance'] as num).toDouble();
      final durationInSeconds = (route['duration'] as num).toDouble();

      print('✅ OSRM: ${(distanceInMeters / 1000).toStringAsFixed(1)} km, '
          '${(durationInSeconds / 60).toStringAsFixed(0)} phút');

      return {
        'distance': {
          'value': distanceInMeters.toInt(),
          'text': '${(distanceInMeters / 1000).toStringAsFixed(1)} km',
        },
        'duration': {
          'value': durationInSeconds.toInt(),
          'text': '${(durationInSeconds / 60).ceil()} phút',
        },
        'source': 'osrm',
      };
    } catch (e) {
      print('⚠️ Lỗi gọi OSRM: $e');
      return null;
    }
  }

  // Fallback: khoảng cách đường thẳng (Haversine) khi OSRM không khả dụng.
  static Map<String, dynamic> _calculateDistanceViaHaversine({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) {
    final distanceInMeters = Geolocator.distanceBetween(
      originLat,
      originLng,
      destLat,
      destLng,
    );
    return {
      'distance': {
        'value': distanceInMeters.toInt(),
        'text': '${(distanceInMeters / 1000).toStringAsFixed(1)} km',
      },
      'duration': {
        'value': (distanceInMeters / 500 * 60).toInt(), // Rough estimate: 30km/h average
        'text': '${(distanceInMeters / 500).toInt()} phút',
      },
      'source': 'haversine_fallback',
    };
  }

  // Short reverse geocoding - get "district, city" label from coordinates
  // Used for lightweight UI labels (e.g. drawer "Bạn đang ở ..." text)
  static Future<String?> getShortAddressFromCoordinates(
    double lat,
    double lng,
  ) async {
    final url = Uri.parse(
      '$_nominatimBaseUrl/reverse'
      '?lat=$lat'
      '&lon=$lng'
      '&format=json'
      '&addressdetails=1'
      '&zoom=12',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'LalamoveDeliveryApp/1.0',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'] as Map<String, dynamic>?;

        if (address != null) {
          final district = address['suburb'] ??
              address['city_district'] ??
              address['town'] ??
              address['quarter'] ??
              address['county'];
          final city = address['city'] ?? address['state'];

          final parts = <String>{
            if (district != null && district.toString().isNotEmpty)
              district.toString(),
            if (city != null && city.toString().isNotEmpty) city.toString(),
          }.toList();

          if (parts.isNotEmpty) return parts.join(', ');
        }

        if (data['display_name'] != null) {
          final segments = (data['display_name'] as String).split(',');
          return segments.take(2).join(',').trim();
        }
      }
    } catch (e) {
      print('Error getting short address: $e');
    }
    return null;
  }

  // Reverse geocoding - get address from coordinates using Nominatim
  static Future<String?> getAddressFromCoordinates(double lat, double lng) async {
    final url = Uri.parse(
      '$_nominatimBaseUrl/reverse'
      '?lat=$lat'
      '&lon=$lng'
      '&format=json'
      '&addressdetails=1',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'LalamoveDeliveryApp/1.0',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['display_name'] != null) {
          return data['display_name'];
        }
      }
    } catch (e) {
      print('Error getting address: $e');
    }
    return 'Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}';
  }
}

// Price calculation service
class PriceCalculationService {
  // Đơn giá mỗi km theo từng loại xe (VND/km) — tăng dần theo tải trọng/kích
  // thước để phản ánh chi phí thực tế của từng loại phương tiện.
  static const Map<String, double> _basePricePerKm = {
    // Xe máy
    'motorcycle': 5000,
    'motorcycle_rack': 5500,
    // Xe van
    'van_500': 8000,
    'van_750': 10000,
    'van_1000': 12000,
    // Xe bán tải
    'pickup': 9000,
    // Xe tải (500kg → 18000kg)
    'truck_500': 9000,
    'truck_750': 10500,
    'truck_1000': 12000,
    'truck_1250': 14000,
    'truck_1500': 16000,
    'truck_2000': 18500,
    'truck_2500': 21000,
    'truck_3500': 25000,
    'truck_5000': 30000,
    'truck_8000': 38000,
    'truck_15000': 50000,
    'truck_18000': 58000,
    // Trọn Gói 3H — Van (đơn giá chỉ áp dụng cho phần vượt quá gói)
    'van_500_3h': 8000,
    'van_750_3h': 10000,
    'van_1000_3h': 12000,
    // Trọn Gói 3H — Xe tải
    'truck_500_3h': 9000,
    'truck_1000_3h': 12000,
    'truck_1250_3h': 14000,
    'truck_1500_3h': 16000,
    'truck_2000_3h': 18500,
    'truck_2500_3h': 21000,
    'truck_3500_3h': 25000,
    // Di chuyển (chở khách)
    'ride_motorbike': 6000,
    'ride_scooter': 6500,
    'ride_car4': 15000,
    'ride_van7': 18000,
  };

  // Giá tối thiểu (VND) — với các xe "Trọn Gói 3H", đây là giá trọn gói cố
  // định cho 3 giờ đầu; nếu quãng đường tính theo đơn giá/km cao hơn mức này
  // (chuyến dài) thì tính theo đơn giá/km thay vì giá gói.
  static const Map<String, double> _minimumFare = {
    // Xe máy
    'motorcycle': 15000,
    'motorcycle_rack': 17000,
    // Xe van
    'van_500': 30000,
    'van_750': 40000,
    'van_1000': 50000,
    // Xe bán tải
    'pickup': 45000,
    // Xe tải (500kg → 18000kg)
    'truck_500': 45000,
    'truck_750': 55000,
    'truck_1000': 65000,
    'truck_1250': 75000,
    'truck_1500': 85000,
    'truck_2000': 100000,
    'truck_2500': 120000,
    'truck_3500': 150000,
    'truck_5000': 200000,
    'truck_8000': 280000,
    'truck_15000': 400000,
    'truck_18000': 480000,
    // Trọn Gói 3H — Van (giá trọn gói 3 giờ)
    'van_500_3h': 250000,
    'van_750_3h': 280000,
    'van_1000_3h': 320000,
    // Trọn Gói 3H — Xe tải (giá trọn gói 3 giờ)
    'truck_500_3h': 300000,
    'truck_1000_3h': 380000,
    'truck_1250_3h': 420000,
    'truck_1500_3h': 460000,
    'truck_2000_3h': 520000,
    'truck_2500_3h': 580000,
    'truck_3500_3h': 650000,
    // Di chuyển (chở khách)
    'ride_motorbike': 20000,
    'ride_scooter': 22000,
    'ride_car4': 45000,
    'ride_van7': 55000,
  };

  static Map<String, dynamic> calculatePrice({
    required String vehicleId,
    required double distanceInMeters,
    required Map<String, dynamic> selectedServices,
    double extraWeight = 0,
    List<AdditionalService> additionalServices = const [],
  }) {
    final distanceInKm = distanceInMeters / 1000;
    final basePricePerKm = _basePricePerKm[vehicleId] ?? 5000;
    final minimumFare = _minimumFare[vehicleId] ?? 15000;

    // Base fare
    double baseFare = distanceInKm * basePricePerKm;
    if (baseFare < minimumFare) {
      baseFare = minimumFare;
    }

    // Additional services cost
    double servicesCost = 0;
    List<String> servicesApplied = [];

    // Train station delivery
    if (selectedServices['train_station'] == true) {
      servicesCost += 20000;
      servicesApplied.add('Giao đến bến xe/nhà ga (+20k)');
    }

    // Extra weight
    if (selectedServices['extra_weight'] == true && extraWeight > 0) {
      final extraWeightCost = extraWeight * 10000;
      servicesCost += extraWeightCost;
      servicesApplied.add('Tăng trọng tải ${extraWeight.toInt()}kg (+${_formatPrice(extraWeightCost)})');
    }

    // Người hỗ trợ bốc xếp — lấy đúng giá theo từng loại xe (đã khai báo
    // trong VehicleData: 50k → 100k tùy tải trọng), tránh hardcode 1 mức giá
    // chung cho mọi xe.
    if (selectedServices['helper'] == true) {
      final helperServices =
          additionalServices.where((service) => service.id == 'helper');
      final helperCost =
          helperServices.isNotEmpty ? helperServices.first.price : 50000.0;
      servicesCost += helperCost;
      servicesApplied.add('Người phụ (+${_formatPrice(helperCost)})');
    }

    // Subtotal
    double subtotal = baseFare + servicesCost;

    // Round trip (percentage increase)
    double roundTripCost = 0;
    if (selectedServices['round_trip'] == true) {
      roundTripCost = subtotal * 0.7; // 70% increase
      servicesApplied.add('Khứ hồi (+70%)');
    }

    // Total
    final total = subtotal + roundTripCost;

    return {
      'baseFare': baseFare,
      'servicesCost': servicesCost,
      'roundTripCost': roundTripCost,
      'subtotal': subtotal,
      'total': total,
      'servicesApplied': servicesApplied,
      'breakdown': {
        'distance': '${distanceInKm.toStringAsFixed(1)} km',
        'baseFare': _formatPrice(baseFare),
        'servicesCost': _formatPrice(servicesCost),
        'roundTripCost': _formatPrice(roundTripCost),
        'total': _formatPrice(total),
      },
    };
  }

  static String _formatPrice(double price) => formatVnd(price);
}
