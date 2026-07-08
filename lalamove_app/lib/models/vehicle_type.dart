import 'package:flutter/material.dart';

class VehicleType {
  final String id;
  final String name;
  final String assetPath; // đường dẫn asset local
  final String description;
  final String dimensions;
  final String maxWeight;
  final String availability;
  final bool isPackage; // Trọn Gói 3H
  final List<AdditionalService> additionalServices;

  VehicleType({
    required this.id,
    required this.name,
    required this.assetPath,
    required this.description,
    required this.dimensions,
    required this.maxWeight,
    required this.availability,
    this.isPackage = false,
    this.additionalServices = const [],
  });

  IconData get icon {
    if (id.startsWith('motorcycle')) return Icons.two_wheeler_rounded;
    if (id.startsWith('van')) return Icons.airport_shuttle_rounded;
    if (id == 'pickup') return Icons.directions_car_filled_rounded;
    return Icons.local_shipping_rounded;
  }

  Color get iconColor {
    if (id.startsWith('motorcycle')) return const Color(0xFFFF7A00);
    if (id.startsWith('van')) return const Color(0xFF1E88E5);
    if (id == 'pickup') return const Color(0xFF00897B);
    return const Color(0xFFE64A19);
  }
}

class AdditionalService {
  final String id;
  final String name;
  final double price;
  final String? description;
  final bool isPercentage;

  AdditionalService({
    required this.id,
    required this.name,
    required this.price,
    this.description,
    this.isPercentage = false,
  });
}

// ─── Đường dẫn asset xe ──────────────────────────────────────────────────────
class _A {
  static const motorcycle     = 'assets/images/vehicles/motorcycle.png';
  static const motorcycleRack = 'assets/images/vehicles/motorcycle_rack.png';
  static const van            = 'assets/images/vehicles/van.png';
  static const van3h          = 'assets/images/vehicles/van_3h.png';
  static const pickup         = 'assets/images/vehicles/pickup.png';
  static const truck          = 'assets/images/vehicles/truck.png';
  static const truck3h        = 'assets/images/vehicles/truck_3h.png';
}

class VehicleData {
  // ── Dịch vụ phụ trợ dùng chung ──────────────────────────────────────────────
  static final _helper50  = AdditionalService(id: 'helper', name: 'Người hỗ trợ bốc xếp', price: 50000);
  static final _helper60  = AdditionalService(id: 'helper', name: 'Người hỗ trợ bốc xếp', price: 60000);
  static final _helper70  = AdditionalService(id: 'helper', name: 'Người hỗ trợ bốc xếp', price: 70000);
  static final _helper80  = AdditionalService(id: 'helper', name: 'Người hỗ trợ bốc xếp', price: 80000);
  static final _helper90  = AdditionalService(id: 'helper', name: 'Người hỗ trợ bốc xếp', price: 90000);
  static final _helper100 = AdditionalService(id: 'helper', name: 'Người hỗ trợ bốc xếp', price: 100000);
  static final _roundTrip = AdditionalService(id: 'round_trip',   name: 'Khứ hồi',          price: 70, isPercentage: true);
  static final _extraWeight  = AdditionalService(id: 'extra_weight', name: 'Phụ phí quá tải',  price: 10000);
  static final _trainStation = AdditionalService(
    id: 'train_station',
    name: 'Giao đến ga tàu/bến xe (bao gồm phí vào cổng)',
    price: 20000,
  );

  static final List<VehicleType> vehicles = [

    // ════════════════════════════════════════════════════════════
    // 1. XE MÁY
    // ════════════════════════════════════════════════════════════
    VehicleType(
      id: 'motorcycle',
      name: 'Xe Máy',
      assetPath: _A.motorcycle,
      description: 'Hàng hoá trị giá đến 3 triệu VND, không thu hộ COD',
      dimensions: '0.5 x 0.4 x 0.5 Mét',
      maxWeight: 'Tối đa 30 kg',
      availability: 'Sẵn sàng ngay',
      additionalServices: [_trainStation, _extraWeight, _roundTrip],
    ),
    VehicleType(
      id: 'motorcycle_rack',
      name: 'Xe Máy có Baga / Càng',
      assetPath: _A.motorcycleRack,
      description: 'Phù hợp hàng cồng kềnh, có baga/càng chở hàng',
      dimensions: '0.6 x 0.5 x 0.6 Mét',
      maxWeight: 'Tối đa 40 kg',
      availability: 'Sẵn sàng ngay',
      additionalServices: [_extraWeight, _roundTrip],
    ),

    // ════════════════════════════════════════════════════════════
    // 2. XE VAN
    // ════════════════════════════════════════════════════════════
    VehicleType(
      id: 'van_500',
      name: 'Xe Van 500 kg',
      assetPath: _A.van,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '1.7 x 1.2 x 1.2 Mét',
      maxWeight: 'Tối đa 500 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper50, _roundTrip],
    ),
    VehicleType(
      id: 'van_750',
      name: 'Xe Van 750 kg',
      assetPath: _A.van,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '1.9 x 1.3 x 1.3 Mét',
      maxWeight: 'Tối đa 750 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper50, _roundTrip],
    ),
    VehicleType(
      id: 'van_1000',
      name: 'Xe Van 1000 kg',
      assetPath: _A.van,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '2.4 x 1.4 x 1.4 Mét',
      maxWeight: 'Tối đa 1000 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper70, _roundTrip],
    ),

    // ════════════════════════════════════════════════════════════
    // 3. XE BÁN TẢI
    // ════════════════════════════════════════════════════════════
    VehicleType(
      id: 'pickup',
      name: 'Xe Bán Tải',
      assetPath: _A.pickup,
      description: 'Phù hợp hàng cồng kềnh, không sợ mưa nắng',
      dimensions: '2.0 x 1.5 x 0.5 Mét',
      maxWeight: 'Tối đa 700 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper60],
    ),

    // ════════════════════════════════════════════════════════════
    // 4. XE TẢI (500 kg → 18000 kg)
    // ════════════════════════════════════════════════════════════
    VehicleType(
      id: 'truck_500',
      name: 'Xe Tải 500 kg',
      assetPath: _A.truck,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '2.5 x 1.5 x 1.5 Mét',
      maxWeight: 'Tối đa 500 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper70],
    ),
    VehicleType(
      id: 'truck_750',
      name: 'Xe Tải 750 kg',
      assetPath: _A.truck,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '3.0 x 1.6 x 1.6 Mét',
      maxWeight: 'Tối đa 750 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper80],
    ),
    VehicleType(
      id: 'truck_1000',
      name: 'Xe Tải 1000 kg',
      assetPath: _A.truck,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '3.5 x 1.7 x 1.7 Mét',
      maxWeight: 'Tối đa 1000 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper90],
    ),
    VehicleType(
      id: 'truck_1250',
      name: 'Xe Tải 1250 kg',
      assetPath: _A.truck,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '4.0 x 1.8 x 1.8 Mét',
      maxWeight: 'Tối đa 1250 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper100],
    ),
    VehicleType(
      id: 'truck_1500',
      name: 'Xe Tải 1500 kg',
      assetPath: _A.truck,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '4.2 x 1.9 x 1.9 Mét',
      maxWeight: 'Tối đa 1500 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper100],
    ),
    VehicleType(
      id: 'truck_2000',
      name: 'Xe Tải 2000 kg',
      assetPath: _A.truck,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '4.5 x 2.0 x 2.0 Mét',
      maxWeight: 'Tối đa 2000 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper100],
    ),
    VehicleType(
      id: 'truck_2500',
      name: 'Xe Tải 2500 kg',
      assetPath: _A.truck,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '5.0 x 2.0 x 2.0 Mét',
      maxWeight: 'Tối đa 2500 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper100],
    ),
    VehicleType(
      id: 'truck_3500',
      name: 'Xe Tải 3500 kg',
      assetPath: _A.truck,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '5.5 x 2.1 x 2.1 Mét',
      maxWeight: 'Tối đa 3500 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper100],
    ),
    VehicleType(
      id: 'truck_5000',
      name: 'Xe Tải 5000 kg',
      assetPath: _A.truck,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '6.0 x 2.2 x 2.2 Mét',
      maxWeight: 'Tối đa 5000 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper100],
    ),
    VehicleType(
      id: 'truck_8000',
      name: 'Xe Tải 8000 kg',
      assetPath: _A.truck,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '7.0 x 2.3 x 2.3 Mét',
      maxWeight: 'Tối đa 8000 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper100],
    ),
    VehicleType(
      id: 'truck_15000',
      name: 'Xe Tải 15000 kg',
      assetPath: _A.truck,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '9.0 x 2.4 x 2.4 Mét',
      maxWeight: 'Tối đa 15000 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper100],
    ),
    VehicleType(
      id: 'truck_18000',
      name: 'Xe Tải 18000 kg',
      assetPath: _A.truck,
      description: 'Hoạt động mọi khung giờ',
      dimensions: '12.0 x 2.4 x 2.5 Mét',
      maxWeight: 'Tối đa 18000 kg',
      availability: 'Hoạt động mọi khung giờ',
      additionalServices: [_helper100],
    ),

    // ════════════════════════════════════════════════════════════
    // 5. TRỌN GÓI 3H — Van
    // ════════════════════════════════════════════════════════════
    VehicleType(
      id: 'van_500_3h',
      name: 'Xe Van 500 kg\nTrọn Gói 3H',
      assetPath: _A.van3h,
      description: 'Thuê xe theo giờ, tối thiểu 3 giờ',
      dimensions: '1.7 x 1.2 x 1.2 Mét',
      maxWeight: 'Tối đa 500 kg',
      availability: 'Hoạt động mọi khung giờ',
      isPackage: true,
      additionalServices: [_helper50],
    ),
    VehicleType(
      id: 'van_750_3h',
      name: 'Xe Van 750 kg\nTrọn Gói 3H',
      assetPath: _A.van3h,
      description: 'Thuê xe theo giờ, tối thiểu 3 giờ',
      dimensions: '1.9 x 1.3 x 1.3 Mét',
      maxWeight: 'Tối đa 750 kg',
      availability: 'Hoạt động mọi khung giờ',
      isPackage: true,
      additionalServices: [_helper50],
    ),
    VehicleType(
      id: 'van_1000_3h',
      name: 'Xe Van 1000 kg\nTrọn Gói 3H',
      assetPath: _A.van3h,
      description: 'Thuê xe theo giờ, tối thiểu 3 giờ',
      dimensions: '2.4 x 1.4 x 1.4 Mét',
      maxWeight: 'Tối đa 1000 kg',
      availability: 'Hoạt động mọi khung giờ',
      isPackage: true,
      additionalServices: [_helper70],
    ),

    // ════════════════════════════════════════════════════════════
    // 6. TRỌN GÓI 3H — Xe Tải
    // ════════════════════════════════════════════════════════════
    VehicleType(
      id: 'truck_500_3h',
      name: 'Xe Tải 500 kg\nTrọn Gói 3H',
      assetPath: _A.truck3h,
      description: 'Thuê xe theo giờ, tối thiểu 3 giờ',
      dimensions: '2.5 x 1.5 x 1.5 Mét',
      maxWeight: 'Tối đa 500 kg',
      availability: 'Hoạt động mọi khung giờ',
      isPackage: true,
      additionalServices: [_helper70],
    ),
    VehicleType(
      id: 'truck_1000_3h',
      name: 'Xe Tải 1000 kg\nTrọn Gói 3H',
      assetPath: _A.truck3h,
      description: 'Thuê xe theo giờ, tối thiểu 3 giờ',
      dimensions: '3.5 x 1.7 x 1.7 Mét',
      maxWeight: 'Tối đa 1000 kg',
      availability: 'Hoạt động mọi khung giờ',
      isPackage: true,
      additionalServices: [_helper90],
    ),
    VehicleType(
      id: 'truck_1250_3h',
      name: 'Xe Tải 1250 kg\nTrọn Gói 3H',
      assetPath: _A.truck3h,
      description: 'Thuê xe theo giờ, tối thiểu 3 giờ',
      dimensions: '4.0 x 1.8 x 1.8 Mét',
      maxWeight: 'Tối đa 1250 kg',
      availability: 'Hoạt động mọi khung giờ',
      isPackage: true,
      additionalServices: [_helper100],
    ),
    VehicleType(
      id: 'truck_1500_3h',
      name: 'Xe Tải 1500 kg\nTrọn Gói 3H',
      assetPath: _A.truck3h,
      description: 'Thuê xe theo giờ, tối thiểu 3 giờ',
      dimensions: '4.2 x 1.9 x 1.9 Mét',
      maxWeight: 'Tối đa 1500 kg',
      availability: 'Hoạt động mọi khung giờ',
      isPackage: true,
      additionalServices: [_helper100],
    ),
    VehicleType(
      id: 'truck_2000_3h',
      name: 'Xe Tải 2000 kg\nTrọn Gói 3H',
      assetPath: _A.truck3h,
      description: 'Thuê xe theo giờ, tối thiểu 3 giờ',
      dimensions: '4.5 x 2.0 x 2.0 Mét',
      maxWeight: 'Tối đa 2000 kg',
      availability: 'Hoạt động mọi khung giờ',
      isPackage: true,
      additionalServices: [_helper100],
    ),
    VehicleType(
      id: 'truck_2500_3h',
      name: 'Xe Tải 2500 kg\nTrọn Gói 3H',
      assetPath: _A.truck3h,
      description: 'Thuê xe theo giờ, tối thiểu 3 giờ',
      dimensions: '5.0 x 2.0 x 2.0 Mét',
      maxWeight: 'Tối đa 2500 kg',
      availability: 'Hoạt động mọi khung giờ',
      isPackage: true,
      additionalServices: [_helper100],
    ),
    VehicleType(
      id: 'truck_3500_3h',
      name: 'Xe Tải 3500 kg\nTrọn Gói 3H',
      assetPath: _A.truck3h,
      description: 'Thuê xe theo giờ, tối thiểu 3 giờ',
      dimensions: '5.5 x 2.1 x 2.1 Mét',
      maxWeight: 'Tối đa 3500 kg',
      availability: 'Hoạt động mọi khung giờ',
      isPackage: true,
      additionalServices: [_helper100],
    ),
  ];
}