import 'package:latlong2/latlong.dart';

enum BusStatus { IN_SERVICE, DELAYED, NOT_IN_SERVICE, UNKNOWN }

class Bus {
  final String id;
  final String licensePlate;
  final LatLng position;
  final String lineId;
  final BusStatus status;

  Bus({
    required this.id,
    required this.licensePlate,
    required this.position,
    required this.lineId,
    this.status = BusStatus.UNKNOWN,
  });

  // دالة لنسخ الكائن مع تغيير بعض الخصائص
  Bus copyWith({
    String? id,
    String? licensePlate,
    LatLng? position,
    String? lineId,
    BusStatus? status,
  }) {
    return Bus(
      id: id ?? this.id,
      licensePlate: licensePlate ?? this.licensePlate,
      position: position ?? this.position,
      lineId: lineId ?? this.lineId,
      status: status ?? this.status,
    );
  }

  // دالة لتحويل JSON إلى كائن Bus
  // Updated to match Django serializer field names
  factory Bus.fromJson(Map<String, dynamic> json) {
    // Parse bus_id as String (Django sends it as int)
    final String busId = json['bus_id']?.toString() ?? '';
    
    // Parse license_plate (Django uses snake_case)
    final String licensePlate = json['license_plate']?.toString() ?? '';
    
    // Parse current_location (Django sends {id, latitude, longitude})
    final location = json['current_location'];
    double lat = 0.0;
    double lng = 0.0;
    
    if (location != null) {
      lat = (location['latitude'] as num?)?.toDouble() ?? 0.0;
      lng = (location['longitude'] as num?)?.toDouble() ?? 0.0;
    }
    
    // Validate coordinates - ensure they're finite and within valid range
    if (!lat.isFinite || !lng.isFinite || 
        lat.abs() > 90 || lng.abs() > 180 ||
        (lat == 0.0 && lng == 0.0)) {
      // Use default position (Damascus center) if invalid
      lat = 33.5138;
      lng = 36.2765;
    }
    
    final LatLng position = LatLng(lat, lng);
    
    // Parse bus_line to get route_id (Django sends nested bus_line object)
    final busLine = json['bus_line'];
    final String lineId = busLine != null 
        ? (busLine['route_id']?.toString() ?? '')
        : '';
    
    // Status is not provided by Django API yet, default to IN_SERVICE
    final BusStatus status = BusStatus.IN_SERVICE;
    
    return Bus(
      id: busId,
      licensePlate: licensePlate,
      position: position,
      lineId: lineId,
      status: status,
    );
  }
}
