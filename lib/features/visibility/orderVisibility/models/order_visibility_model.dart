class OrderTrackingDataModel {
  final OrderBookingBasicInfoModel? bookingBasicInfo;
  final List<OrderMilestoneEventModel>? bookingMilestoneEvents;
  final List<OrderCnCardModel>? cnCards;

  OrderTrackingDataModel({
    this.bookingBasicInfo,
    this.bookingMilestoneEvents,
    this.cnCards,
  });

  factory OrderTrackingDataModel.fromJson(Map<String, dynamic> json) {
    return OrderTrackingDataModel(
      bookingBasicInfo: json['bookingBasicInfo'] is Map
          ? OrderBookingBasicInfoModel.fromJson(
              Map<String, dynamic>.from(json['bookingBasicInfo'] as Map))
          : null,
      bookingMilestoneEvents: (json['bookingMilestoneEvents'] as List?)
          ?.whereType<Map>()
          .map((e) => OrderMilestoneEventModel.fromJson(
              Map<String, dynamic>.from(e)))
          .toList(),
      cnCards: (json['cnCards'] as List?)
          ?.whereType<Map>()
          .map((e) => OrderCnCardModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class OrderBookingBasicInfoModel {
  final String? bookingNumber;
  final String? customerName;
  final String? consignorName;
  final String? consigneeName;
  final String? totalWeight;
  final String? totalPackages;
  final String? totalCns;

  OrderBookingBasicInfoModel({
    this.bookingNumber,
    this.customerName,
    this.consignorName,
    this.consigneeName,
    this.totalWeight,
    this.totalPackages,
    this.totalCns,
  });

  factory OrderBookingBasicInfoModel.fromJson(Map<String, dynamic> json) {
    return OrderBookingBasicInfoModel(
      bookingNumber: json['bookingNumber'] as String?,
      customerName: json['customerName'] as String?,
      consignorName: json['consignorName'] as String?,
      consigneeName: json['consigneeName'] as String?,
      totalWeight: json['totalWeight']?.toString(),
      totalPackages: json['totalPackages']?.toString(),
      totalCns: json['totalCns']?.toString(),
    );
  }
}

class OrderMilestoneEventModel {
  final String? status;
  final String? timeStamp;

  OrderMilestoneEventModel({this.status, this.timeStamp});

  factory OrderMilestoneEventModel.fromJson(Map<String, dynamic> json) {
    return OrderMilestoneEventModel(
      status: json['status'] as String?,
      timeStamp: json['timeStamp'] as String?,
    );
  }
}

class OrderCnCardModel {
  final String? heading;
  final OrderCnBasicInfoModel? basicInfo;
  final List<OrderMilestoneEventModel>? milestoneEvents;
  final List<OrderRouteTripModel>? routeTrips;

  OrderCnCardModel({
    this.heading,
    this.basicInfo,
    this.milestoneEvents,
    this.routeTrips,
  });

  factory OrderCnCardModel.fromJson(Map<String, dynamic> json) {
    return OrderCnCardModel(
      heading: json['heading'] as String?,
      basicInfo: json['basicInfo'] is Map
          ? OrderCnBasicInfoModel.fromJson(
              Map<String, dynamic>.from(json['basicInfo'] as Map))
          : null,
      milestoneEvents: (json['milestoneEvents'] as List?)
          ?.whereType<Map>()
          .map((e) => OrderMilestoneEventModel.fromJson(
              Map<String, dynamic>.from(e)))
          .toList(),
      routeTrips: (json['routeTrips'] as List?)
          ?.whereType<Map>()
          .map((e) => OrderRouteTripModel.fromJson(
              Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class OrderCnBasicInfoModel {
  final String? cnNumber;
  final String? customerName;
  final String? consignorName;
  final String? consigneeName;
  final String? packageCount;
  final String? totalWeight;

  OrderCnBasicInfoModel({
    this.cnNumber,
    this.customerName,
    this.consignorName,
    this.consigneeName,
    this.packageCount,
    this.totalWeight,
  });

  factory OrderCnBasicInfoModel.fromJson(Map<String, dynamic> json) {
    return OrderCnBasicInfoModel(
      cnNumber: json['cnNumber'] as String?,
      customerName: json['customerName'] as String?,
      consignorName: json['consignorName'] as String?,
      consigneeName: json['consigneeName'] as String?,
      packageCount: json['packageCount']?.toString(),
      totalWeight: json['totalWeight']?.toString(),
    );
  }
}

class OrderRouteTripModel {
  final String? tripNumber;
  final String? driverName;
  final String? vehicleNumber;
  final String? startTime;
  final String? endTime;
  final String? startHub;
  final String? endHub;
  final List<OrderTripSegmentModel>? segments;

  OrderRouteTripModel({
    this.tripNumber,
    this.driverName,
    this.vehicleNumber,
    this.startTime,
    this.endTime,
    this.startHub,
    this.endHub,
    this.segments,
  });

  factory OrderRouteTripModel.fromJson(Map<String, dynamic> json) {
    return OrderRouteTripModel(
      tripNumber: json['tripNumber'] as String?,
      driverName: json['driverName'] as String?,
      vehicleNumber: json['vehicleNumber'] as String?,
      startTime: json['startTime'] as String?,
      endTime: json['endTime'] as String?,
      startHub: json['startHub'] as String?,
      endHub: json['endHub'] as String?,
      segments: (json['segments'] as List?)
          ?.whereType<Map>()
          .map((e) => OrderTripSegmentModel.fromJson(
              Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class OrderTripSegmentModel {
  final num? sequence;
  final String? fromHub;
  final String? toHub;
  final String? departureTime;
  final String? arrivalTime;
  final String? status;

  OrderTripSegmentModel({
    this.sequence,
    this.fromHub,
    this.toHub,
    this.departureTime,
    this.arrivalTime,
    this.status,
  });

  factory OrderTripSegmentModel.fromJson(Map<String, dynamic> json) {
    return OrderTripSegmentModel(
      sequence: json['sequence'] as num?,
      fromHub: json['fromHub'] as String?,
      toHub: json['toHub'] as String?,
      departureTime: json['departureTime'] as String?,
      arrivalTime: json['arrivalTime'] as String?,
      status: json['status'] as String?,
    );
  }
}

class OrderVisibilityGcItemModel {
  final String? id;
  final String? gcNumber;

  OrderVisibilityGcItemModel({this.id, this.gcNumber});

  factory OrderVisibilityGcItemModel.fromJson(Map<String, dynamic> json) {
    return OrderVisibilityGcItemModel(
      id: json['id'] as String?,
      gcNumber: json['gcNumber'] as String?,
    );
  }
}

class OrderVisibilityBrStatusModel {
  final String? codeValue;

  OrderVisibilityBrStatusModel({this.codeValue});

  factory OrderVisibilityBrStatusModel.fromJson(Map<String, dynamic> json) {
    return OrderVisibilityBrStatusModel(
      codeValue: json['codeValue'] as String?,
    );
  }
}
