// lib/features/tracking/models/live_tracking_model.dart

class LiveTrackingResponse {
  final String status;
  final String message;
  final TrackingSummary summary;
  final List<Vehicle> vehicles;

  LiveTrackingResponse({
    required this.status,
    required this.message,
    required this.summary,
    required this.vehicles,
  });

  factory LiveTrackingResponse.fromJson(Map<String, dynamic> json) {
    var vehicleList = json['data']?['vehicles'] as List? ?? [];
    List<Vehicle> parsedVehicles = vehicleList
        .map((v) => Vehicle.fromJson(v as Map<String, dynamic>))
        .toList();

    return LiveTrackingResponse(
      status: json['status'] ?? 'error',
      message: json['message'] ?? '',
      summary: TrackingSummary.fromJson(json['data']?['summary'] ?? {}),
      vehicles: parsedVehicles,
    );
  }
}

class TrackingSummary {
  final int total;
  final int withGPS;
  final int withoutGPS;
  final int noGPS;
  final int running;
  final int stopped;
  final int offline;

  TrackingSummary({
    required this.total,
    required this.withGPS,
    required this.withoutGPS,
    required this.noGPS,
    required this.running,
    required this.stopped,
    required this.offline,
  });

  factory TrackingSummary.fromJson(Map<String, dynamic> json) {
    return TrackingSummary(
      total: json['total'] ?? 0,
      withGPS: json['withGPS'] ?? 0,
      withoutGPS: json['withoutGPS'] ?? 0,
      noGPS: json['noGPS'] ?? 0,
      running: json['running'] ?? 0,
      stopped: json['stopped'] ?? 0,
      offline: json['offline'] ?? 0,
    );
  }
}

class Vehicle {
  final String id;
  final String vehicleNo;
  final String status;
  final double lat;
  final double lng;
  final double speed;
  final bool ignition;
  final int heading;
  final String vehicleType;
  final String fleet;
  final String address;
  final String statusDate;
  final String gpsStatus;
  final String lastUpdate;
  final String driver;
  final String driverMobile;
  final bool isLocationValid;
  final String owner;
  final String gpsProvider;
  final String vehicleSegment;
  final String fleetTraffic;
  final String customerName;

  Vehicle({
    required this.id,
    required this.vehicleNo,
    required this.status,
    required this.lat,
    required this.lng,
    required this.speed,
    required this.ignition,
    required this.heading,
    required this.vehicleType,
    required this.fleet,
    required this.address,
    required this.statusDate,
    required this.gpsStatus,
    required this.lastUpdate,
    required this.driver,
    required this.driverMobile,
    required this.isLocationValid,
    required this.owner,
    required this.gpsProvider,
    required this.vehicleSegment,
    required this.fleetTraffic,
    required this.customerName,

  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    // 1. Coordinates Validation & Sanitization
    double rawLat = double.tryParse(json['lat']?.toString() ?? '0.0') ?? 0.0;
    double rawLng = double.tryParse(json['lng']?.toString() ?? '0.0') ?? 0.0;

    // Check if coordinates are standard valid values
    bool validCoords = (rawLat >= -90.0 && rawLat <= 90.0) &&
        (rawLng >= -180.0 && rawLng <= 180.0) &&
        (rawLat != 0.0 || rawLng != 0.0);

    // 2. Address Sanitization
    String cleanAddress = json['address']?.toString() ?? 'No address available';
    if (cleanAddress.toLowerCase().trim() == 'undefined' || cleanAddress.trim().isEmpty) {
      cleanAddress = 'Address not loaded yet';
    }
    // Clean underscores often returned by raw GIS APIs
    cleanAddress = cleanAddress.replaceAll('_', ' ');

    return Vehicle(
      id: json['id']?.toString() ?? '',
      vehicleNo: json['vehicleNo']?.toString() ?? 'Unknown Vehicle',
      status: json['status']?.toString() ?? 'Available',
      lat: rawLat,
      lng: rawLng,
      speed: double.tryParse(json['speed']?.toString() ?? '0.0') ?? 0.0,
      ignition: json['ignition'] is bool
          ? json['ignition']
          : (json['ignition']?.toString().toLowerCase() == 'true'),
      heading: int.tryParse(json['heading']?.toString() ?? '0') ?? 0,
      vehicleType: json['vehicleType']?.toString() ?? 'General Fleet',
      fleet: json['fleet']?.toString() ?? '',
      address: cleanAddress,
      statusDate: json['statusDate']?.toString() ?? '',
      gpsStatus: json['gpsStatus']?.toString() ?? 'Unknown',
      lastUpdate: json['lastUpdate']?.toString() ?? '',
      driver: json['driver']?.toString().trim().isEmpty ?? true ? 'Unassigned' : json['driver'],
      driverMobile: json['driverMobile']?.toString() ?? '',
      isLocationValid: validCoords,
      // Dynamic Safe JSON parsing
      owner: json['owner']?.toString() ?? json['ownership']?.toString() ?? '',
      gpsProvider: json['gpsProvider']?.toString() ?? json['gpsServiceProvider']?.toString() ?? '',
      vehicleSegment: json['vehicleSegment']?.toString() ?? json['segment']?.toString() ?? '',
      fleetTraffic: json['fleetTraffic']?.toString() ?? json['traffic']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
    );
  }
}