class HubReceiptResponse {
  final TripInfo? trip;
  final List<NextLocation>? availableNextLocations;
  final List<GcItem>? gcs;

  HubReceiptResponse({this.trip, this.availableNextLocations, this.gcs});

  factory HubReceiptResponse.fromJson(Map<String, dynamic> json) {
    return HubReceiptResponse(
      trip: json['trip'] != null ? TripInfo.fromJson(json['trip']) : null,
      availableNextLocations: (json['availableNextLocations'] as List?)
          ?.map((e) => NextLocation.fromJson(e))
          .toList(),
      gcs: (json['gcs'] as List?)?.map((e) => GcItem.fromJson(e)).toList(),
    );
  }
}

class TripInfo {
  final String? id;
  final String? tripNumber;
  final String? source;
  final String? destination;
  final String? vehicleNumber;
  final String? driverName;

  TripInfo({this.id, this.tripNumber, this.source, this.destination, this.vehicleNumber, this.driverName});

  factory TripInfo.fromJson(Map<String, dynamic> json) {
    return TripInfo(
      id: json['id'],
      tripNumber: json['tripNumber'],
      source: json['source'],
      destination: json['destination'],
      vehicleNumber: json['vehicleNumber'],
      driverName: json['driverName'],
    );
  }
}

class NextLocation {
  final String? id;
  final String? branchName;
  final String? branchCode;

  NextLocation({this.id, this.branchName, this.branchCode});

  factory NextLocation.fromJson(Map<String, dynamic> json) {
    return NextLocation(
      id: json['id'],
      branchName: json['branchName'],
      branchCode: json['branchCode'],
    );
  }
}

class GcItem {
  final String? gcId;
  final String? gcNumber;
  final int? totalPackages;
  final double? totalWeight;
  final double? totalVolume;
  final String? customerName;
  final String? consignorName;
  final String? consigneeName;
  final String? nextLocationId;
  final String? nextLocationName;
  final String? nextLocationCode;
  final List<GcDetail>? details;

  GcItem({
    this.gcId,
    this.gcNumber,
    this.totalPackages,
    this.totalWeight,
    this.totalVolume,
    this.customerName,
    this.consignorName,
    this.consigneeName,
    this.nextLocationId,
    this.nextLocationName,
    this.nextLocationCode,
    this.details,
  });

  factory GcItem.fromJson(Map<String, dynamic> json) {
    return GcItem(
      gcId: json['gcId'],
      gcNumber: json['gcNumber'],
      totalPackages: (json['totalPackages'] as num?)?.toInt(),
      totalWeight: (json['totalWeight'] as num?)?.toDouble(),
      totalVolume: (json['totalVolume'] as num?)?.toDouble(),
      customerName: json['customerName'],
      consignorName: json['consignorName'],
      consigneeName: json['consigneeName'],
      nextLocationId: json['nextLocationId'],
      nextLocationName: json['nextLocationName'],
      nextLocationCode: json['nextLocationCode'],
      details: (json['details'] as List?)?.map((e) => GcDetail.fromJson(
        e, 
        json['gcNumber'], 
        json['nextLocationName'],
        json['gcId'],
        json['customerName'],
        json['consignorName'],
        json['consigneeName'],
        (json['totalPackages'] as num?)?.toInt(),
      )).toList(),
    );
  }
}

class GcDetail {
  final String? id;
  final String? ghuid;
  final String? ghuCode;
  final String? ghuName;
  final String? ghuDescription;
  final String? ghuSrNo;
  final int? quantity;
  final double? weight;
  final double? totalWeight;
  final double? totalVolume;
  final bool? scan;
  final bool? damage;
  
  // Flattened from Parent GcItem for easier UI access
  final String? gcNumber;
  final String? nextLocationName;
  final String? gcId;
  final String? customerName;
  final String? consignorName;
  final String? consigneeName;
  final int? parentTotalPackages;

  GcDetail({
    this.id,
    this.ghuid,
    this.ghuCode,
    this.ghuName,
    this.ghuDescription,
    this.ghuSrNo,
    this.quantity,
    this.weight,
    this.totalWeight,
    this.totalVolume,
    this.scan,
    this.damage,
    this.gcNumber,
    this.nextLocationName,
    this.gcId,
    this.customerName,
    this.consignorName,
    this.consigneeName,
    this.parentTotalPackages,
  });

  factory GcDetail.fromJson(
    Map<String, dynamic> json, 
    String? gcNumber, 
    String? nextLocationName, 
    String? gcId,
    String? customerName,
    String? consignorName,
    String? consigneeName,
    int? parentTotalPackages,
  ) {
    return GcDetail(
      id: json['id'],
      ghuid: json['ghuid'],
      ghuCode: json['ghuCode'],
      ghuName: json['ghuName'],
      ghuDescription: json['ghuDescription'],
      ghuSrNo: json['ghuSrNo'],
      quantity: json['quantity'],
      weight: (json['weight'] as num?)?.toDouble(),
      totalWeight: (json['totalWeight'] as num?)?.toDouble(),
      totalVolume: (json['totalVolume'] as num?)?.toDouble(),
      scan: json['scan'],
      damage: json['damage'],
      gcNumber: gcNumber,
      nextLocationName: nextLocationName,
      gcId: gcId,
      customerName: customerName,
      consignorName: consignorName,
      consigneeName: consigneeName,
      parentTotalPackages: parentTotalPackages,
    );
  }

  String get status {
    if (scan == true && damage == false) return 'Scanned';
    if (scan == true && damage == true) return 'Damaged';
    return 'Eligible';
  }
}
