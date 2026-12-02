class TripTrackingDataModel {
  final TripTrackingBasicInfoModel? basicInfo;
  final List<TripTrackingMilestoneEventModel>? milestoneEvents;

  TripTrackingDataModel({
    this.basicInfo,
    this.milestoneEvents,
  });

  factory TripTrackingDataModel.fromJson(Map<String, dynamic> json) {
    return TripTrackingDataModel(
      basicInfo: json['basicInfo'] is Map
          ? TripTrackingBasicInfoModel.fromJson(
              Map<String, dynamic>.from(json['basicInfo'] as Map))
          : null,
      milestoneEvents: (json['milestoneEvents'] as List?)
          ?.whereType<Map>()
          .map((e) => TripTrackingMilestoneEventModel.fromJson(
              Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

num? _parseNum(dynamic val) {
  if (val == null) return null;
  if (val is num) return val;
  return num.tryParse(val.toString());
}

class TripTrackingBasicInfoModel {
  final String? tripNumber;
  final String? vehicleNumber;
  final String? driverName;
  final String? totalWeight;
  final String? packageCount;
  final String? totalCns;
  final num? depsCount;
  final List<String>? fcaNumbers;
  final List<String>? bookingNumbers;
  final List<String>? cnNumbers;
  final String? routeInfo;

  TripTrackingBasicInfoModel({
    this.tripNumber,
    this.vehicleNumber,
    this.driverName,
    this.totalWeight,
    this.packageCount,
    this.totalCns,
    this.depsCount,
    this.fcaNumbers,
    this.bookingNumbers,
    this.cnNumbers,
    this.routeInfo,
  });

  factory TripTrackingBasicInfoModel.fromJson(Map<String, dynamic> json) {
    return TripTrackingBasicInfoModel(
      tripNumber: json['tripNumber'] as String?,
      vehicleNumber: json['vehicleNumber'] as String?,
      driverName: json['driverName'] as String?,
      totalWeight: json['totalWeight']?.toString(),
      packageCount: json['packageCount']?.toString(),
      totalCns: json['totalCns']?.toString(),
      depsCount: _parseNum(json['depsCount']),
      fcaNumbers: (json['fcaNumbers'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      bookingNumbers: (json['bookingNumbers'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      cnNumbers: (json['cnNumbers'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      routeInfo: json['routeInfo'] as String?,
    );
  }
}

class TripTrackingMilestoneEventModel {
  final String? status;
  final String? timeStamp;

  TripTrackingMilestoneEventModel({
    this.status,
    this.timeStamp,
  });

  factory TripTrackingMilestoneEventModel.fromJson(Map<String, dynamic> json) {
    return TripTrackingMilestoneEventModel(
      status: json['status'] as String?,
      timeStamp: json['timeStamp'] as String?,
    );
  }
}
