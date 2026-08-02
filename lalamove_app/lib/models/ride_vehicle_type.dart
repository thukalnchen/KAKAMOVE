// ride_vehicle_type.dart
// Danh sách xe dịch vụ Di chuyển (chở khách)

import 'package:flutter/widgets.dart';

import 'vehicle_type.dart';
import '../utils/tr.dart';

class RideVehicleType {
  final String id;
  final String name;
  final String assetPath;
  final String description;
  final String capacity; // số chỗ ngồi
  final String availability;

  RideVehicleType({
    required this.id,
    required this.name,
    required this.assetPath,
    required this.description,
    required this.capacity,
    required this.availability,
  });

  String displayName(BuildContext context) =>
      tr(context, name, RideVehicleData.englishNameById[id] ?? name);

  VehicleType toVehicleType() {
    return VehicleType(
      id: id,
      name: name,
      assetPath: assetPath,
      description: description,
      dimensions: capacity,
      maxWeight: availability,
      availability: availability,
      isPassengerRide: true,
      additionalServices: const [],
    );
  }
}

class _R {
  static const motorbike = 'assets/images/vehicles/ride_motorbike.png';
  static const scooter   = 'assets/images/vehicles/ride_scooter.png';
  static const car4      = 'assets/images/vehicles/ride_car4.png';
  static const van       = 'assets/images/vehicles/ride_van.png';
}

class RideVehicleData {
  static const englishNameById = <String, String>{
    'ride_motorbike': 'Motorcycle (Passenger)',
    'ride_scooter': 'Scooter (Passenger)',
    'ride_car4': '4-Seat Car',
    'ride_van7': '7-Seat Car',
  };

  static final List<RideVehicleType> vehicles = [
    RideVehicleType(
      id: 'ride_motorbike',
      name: 'Xe Máy (Chở Khách)',
      assetPath: _R.motorbike,
      description: 'Di chuyển nhanh, linh hoạt trong thành phố',
      capacity: '1 khách',
      availability: 'Sẵn sàng ngay',
    ),
    RideVehicleType(
      id: 'ride_scooter',
      name: 'Xe Tay Ga (Chở Khách)',
      assetPath: _R.scooter,
      description: 'Thoải mái, an toàn với xe tay ga',
      capacity: '1 khách',
      availability: 'Sẵn sàng ngay',
    ),
    RideVehicleType(
      id: 'ride_car4',
      name: 'Ô Tô 4 Chỗ',
      assetPath: _R.car4,
      description: 'Sedan 4 chỗ, điều hoà, tiện nghi',
      capacity: '3 khách',
      availability: 'Sẵn sàng ngay',
    ),
    RideVehicleType(
      id: 'ride_van7',
      name: 'Ô Tô 7 Chỗ',
      assetPath: _R.van,
      description: 'MPV 7 chỗ, rộng rãi cho nhóm',
      capacity: '6 khách',
      availability: 'Sẵn sàng ngay',
    ),
  ];
}