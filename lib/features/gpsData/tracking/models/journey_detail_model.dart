// lib/features/gpsData/tracking/models/journey_detail_model.dart

class JourneyDetailResponse {
  final String status;
  final String message;
  final JourneyData? data;

  JourneyDetailResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory JourneyDetailResponse.fromJson(Map<String, dynamic> json) {
    return JourneyDetailResponse(
      status: json['status']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      data: json['data'] != null ? JourneyData.fromJson(json['data']) : null,
    );
  }
}

class JourneyData {
  final String vehicleId;
  final String vehicleNo;
  final String fromDate;
  final String toDate;
  final JourneySummary summary;
  final List<JourneyItem> items;

  JourneyData({
    required this.vehicleId,
    required this.vehicleNo,
    required this.fromDate,
    required this.toDate,
    required this.summary,
    required this.items,
  });

  factory JourneyData.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'] as List? ?? [];
    return JourneyData(
      vehicleId: json['vehicleId']?.toString() ?? '',
      vehicleNo: json['vehicleNo']?.toString() ?? '',
      fromDate: json['fromDate']?.toString() ?? '',
      toDate: json['toDate']?.toString() ?? '',
      summary: JourneySummary.fromJson(json['summary'] ?? {}),
      items: itemsList
          .map((item) => JourneyItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class JourneySummary {
  final String runningTime;
  final String stoppedTime;
  final String totalDistance;
  final int alertCount;
  final int movementCount;
  final int stoppageCount;

  JourneySummary({
    required this.runningTime,
    required this.stoppedTime,
    required this.totalDistance,
    required this.alertCount,
    required this.movementCount,
    required this.stoppageCount,
  });

  factory JourneySummary.fromJson(Map<String, dynamic> json) {
    return JourneySummary(
      runningTime: json['runningTime']?.toString() ?? '0h 0m',
      stoppedTime: json['stoppedTime']?.toString() ?? '0h 0m',
      totalDistance: json['totalDistance']?.toString() ?? '0 KM',
      alertCount: (json['alertCount'] as num?)?.toInt() ?? 0,
      movementCount: (json['movementCount'] as num?)?.toInt() ?? 0,
      stoppageCount: (json['stoppageCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class JourneyItem {
  final dynamic id;
  final String type; // 'stoppage', 'movement', 'alert'
  final String title;
  final String subtitle;
  final String timestamp;
  final String duration;
  final String distance;
  final String location;

  JourneyItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.duration,
    required this.distance,
    required this.location,
  });

  factory JourneyItem.fromJson(Map<String, dynamic> json) {
    return JourneyItem(
      id: json['id'],
      type: json['type']?.toString().toLowerCase() ?? '',
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      timestamp: json['timestamp']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      distance: json['distance']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
    );
  }
}
