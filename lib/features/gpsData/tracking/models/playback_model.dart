// lib/features/gpsData/tracking/models/playback_model.dart

class PlaybackResponse {
  final String status;
  final String message;
  final PlaybackData? data;

  PlaybackResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory PlaybackResponse.fromJson(Map<String, dynamic> json) {
    return PlaybackResponse(
      status: json['status']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      data: json['data'] != null ? PlaybackData.fromJson(json['data']) : null,
    );
  }
}

class PlaybackData {
  final String vehicleId;
  final String vehicleNo;
  final String fromDate;
  final String toDate;
  final PlaybackSummary summary;
  final List<PlaybackRoutePoint> route;
  final List<PlaybackStoppage> stoppages;

  PlaybackData({
    required this.vehicleId,
    required this.vehicleNo,
    required this.fromDate,
    required this.toDate,
    required this.summary,
    required this.route,
    required this.stoppages,
  });

  factory PlaybackData.fromJson(Map<String, dynamic> json) {
    final routeList = json['route'] as List? ?? [];
    final stoppagesList = json['stoppages'] as List? ?? [];

    return PlaybackData(
      vehicleId: json['vehicleId']?.toString() ?? '',
      vehicleNo: json['vehicleNo']?.toString() ?? '',
      fromDate: json['fromDate']?.toString() ?? '',
      toDate: json['toDate']?.toString() ?? '',
      summary: PlaybackSummary.fromJson(json['summary'] ?? {}),
      route: routeList
          .map((item) => PlaybackRoutePoint.fromJson(item as Map<String, dynamic>))
          .toList(),
      stoppages: stoppagesList
          .map((item) => PlaybackStoppage.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PlaybackSummary {
  final double totalDistanceKm;
  final String runningTime;
  final String stoppedTime;
  final String idleTime;
  final num maxSpeed;
  final num avgSpeed;
  final int totalPoints;
  final PlaybackLocation? startLocation;
  final PlaybackLocation? endLocation;
  final String startTime;
  final String endTime;

  PlaybackSummary({
    required this.totalDistanceKm,
    required this.runningTime,
    required this.stoppedTime,
    required this.idleTime,
    required this.maxSpeed,
    required this.avgSpeed,
    required this.totalPoints,
    this.startLocation,
    this.endLocation,
    required this.startTime,
    required this.endTime,
  });

  factory PlaybackSummary.fromJson(Map<String, dynamic> json) {
    return PlaybackSummary(
      totalDistanceKm: (json['totalDistanceKm'] as num?)?.toDouble() ?? 0.0,
      runningTime: json['runningTime']?.toString() ?? '0h 0m',
      stoppedTime: json['stoppedTime']?.toString() ?? '0h 0m',
      idleTime: json['idleTime']?.toString() ?? '0h 0m',
      maxSpeed: (json['maxSpeed'] as num?) ?? 0,
      avgSpeed: (json['avgSpeed'] as num?) ?? 0,
      totalPoints: (json['totalPoints'] as num?)?.toInt() ?? 0,
      startLocation: json['startLocation'] != null
          ? PlaybackLocation.fromJson(json['startLocation'])
          : null,
      endLocation: json['endLocation'] != null
          ? PlaybackLocation.fromJson(json['endLocation'])
          : null,
      startTime: json['startTime']?.toString() ?? '',
      endTime: json['endTime']?.toString() ?? '',
    );
  }
}

class PlaybackLocation {
  final double lat;
  final double lng;
  final String address;
  final String time;

  PlaybackLocation({
    required this.lat,
    required this.lng,
    required this.address,
    required this.time,
  });

  factory PlaybackLocation.fromJson(Map<String, dynamic> json) {
    return PlaybackLocation(
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
      address: json['address']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
    );
  }
}

class PlaybackRoutePoint {
  final double lat;
  final double lng;
  final num speed;
  final String time;
  final String address;
  final num? odometer;

  PlaybackRoutePoint({
    required this.lat,
    required this.lng,
    required this.speed,
    required this.time,
    required this.address,
    this.odometer,
  });

  factory PlaybackRoutePoint.fromJson(Map<String, dynamic> json) {
    return PlaybackRoutePoint(
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
      speed: (json['speed'] as num?) ?? 0,
      time: json['time']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      odometer: json['odometer'] as num?,
    );
  }
}

class PlaybackStoppage {
  final String status;
  final String startTime;
  final String startAddress;
  final double lat;
  final double lng;
  final double distanceKm;
  final String endTime;
  final String endAddress;
  final String duration;

  PlaybackStoppage({
    required this.status,
    required this.startTime,
    required this.startAddress,
    required this.lat,
    required this.lng,
    required this.distanceKm,
    required this.endTime,
    required this.endAddress,
    required this.duration,
  });

  factory PlaybackStoppage.fromJson(Map<String, dynamic> json) {
    return PlaybackStoppage(
      status: json['status']?.toString() ?? 'Stopped',
      startTime: json['startTime']?.toString() ?? '',
      startAddress: json['startAddress']?.toString() ?? '',
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0.0,
      endTime: json['endTime']?.toString() ?? '',
      endAddress: json['endAddress']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
    );
  }
}
