class TripManagementSearchResponse {
  final String? status;
  final String? message;
  final TripManagementSearchData? data;

  TripManagementSearchResponse({this.status, this.message, this.data});

  factory TripManagementSearchResponse.fromJson(Map<String, dynamic> json) {
    return TripManagementSearchResponse(
      status: json['status']?.toString(),
      message: json['message']?.toString(),
      data: json['data'] is Map<String, dynamic>
          ? TripManagementSearchData.fromJson(Map<String, dynamic>.from(json['data']))
          : null,
    );
  }
}

class TripManagementSearchData {
  final List<TripManagementModel> data;
  final int totalRecords;
  final int totalPages;
  final int currentPage;

  TripManagementSearchData({
    required this.data,
    required this.totalRecords,
    required this.totalPages,
    required this.currentPage,
  });

  factory TripManagementSearchData.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final list = rawList is List
        ? rawList
            .whereType<Map>()
            .map((e) => TripManagementModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <TripManagementModel>[];
    return TripManagementSearchData(
      data: list,
      totalRecords: _toInt(json['totalRecords']) ?? 0,
      totalPages: _toInt(json['totalPages']) ?? 1,
      currentPage: _toInt(json['currentPage']) ?? 1,
    );
  }
}

class TripManagementModel {
  final String id;
  final String tripNumber;
  final String source;
  final String? via;
  final String destination;
  final String? routeName;
  final double routeKm;
  final String? routeEta;
  final int? routeEtaSeconds;
  final String? routeId;
  final String? branchId;
  final TripBranch? branch;
  final String? startDate;
  final String? tripPlanStartDate;
  final String? endDate;
  final String? statusId;
  final String? previousStatus;
  final List<String> legBehavior;
  final String? vehicleTypeId;
  final String? mode;
  final String? loadStatus;
  final String? customerId;
  final String? customerName;
  final TripCustomer? customer;
  final String? driverId;
  final String? driverName;
  final String? driverContact;
  final String? driverCode;
  final TripDriver? driver;
  final String? vehicleId;
  final String? vehicleNumber;
  final TripVehicle? vehicle;
  final String? tripSheetId;
  final TripSheetInfo? tripSheet;
  final String? ownershipType;
  final double totalWeight;
  final double totalVolume;
  final int? clientId;
  final String? createdAt;
  final String? createdBy;
  final String? createdById;
  final String? createdByRole;
  final String? allocatedAt;
  final String? allocatedBy;
  final String? entrySource;
  final String? companyId;
  final TripCompany? company;
  final String? vendorId;
  final TripVendor? vendor;
  final String? bidId;
  final String? selectedBidSupplierId;
  final bool isCancelled;
  final String? advanceBudgetMatrixId;
  final TripStatus? status;
  final TripVehicleType? vehicleType;
  final TripRouteInfo? route;
  final List<TripBookingJob> bookingJobs;
  final List<TripTrackRecord> tripTracks;
  final List<dynamic> hubLoadings;
  final List<dynamic> hubReceivings;
  final List<dynamic> hubScanSessions;
  final List<dynamic> tripEvents;
  final List<dynamic> vehicleInfos;
  final List<dynamic> tripHandlers;
  final List<dynamic> tripEquipments;
  final dynamic bid;

  TripManagementModel({
    required this.id,
    required this.tripNumber,
    required this.source,
    this.via,
    required this.destination,
    this.routeName,
    required this.routeKm,
    this.routeEta,
    this.routeEtaSeconds,
    this.routeId,
    this.branchId,
    this.branch,
    this.startDate,
    this.tripPlanStartDate,
    this.endDate,
    this.statusId,
    this.previousStatus,
    required this.legBehavior,
    this.vehicleTypeId,
    this.mode,
    this.loadStatus,
    this.customerId,
    this.customerName,
    this.customer,
    this.driverId,
    this.driverName,
    this.driverContact,
    this.driverCode,
    this.driver,
    this.vehicleId,
    this.vehicleNumber,
    this.vehicle,
    this.tripSheetId,
    this.tripSheet,
    this.ownershipType,
    required this.totalWeight,
    required this.totalVolume,
    this.clientId,
    this.createdAt,
    this.createdBy,
    this.createdById,
    this.createdByRole,
    this.allocatedAt,
    this.allocatedBy,
    this.entrySource,
    this.companyId,
    this.company,
    this.vendorId,
    this.vendor,
    this.bidId,
    this.selectedBidSupplierId,
    required this.isCancelled,
    this.advanceBudgetMatrixId,
    this.status,
    this.vehicleType,
    this.route,
    required this.bookingJobs,
    required this.tripTracks,
    required this.hubLoadings,
    required this.hubReceivings,
    required this.hubScanSessions,
    required this.tripEvents,
    required this.vehicleInfos,
    required this.tripHandlers,
    required this.tripEquipments,
    this.bid,
  });

  factory TripManagementModel.fromJson(Map<String, dynamic> json) {
    final rawLegs = json['legBehavior'];
    final List<String> legs = rawLegs is List
        ? rawLegs.map((e) => e.toString()).toList()
        : <String>[];

    final rawJobs = json['bookingJobs'];
    final List<TripBookingJob> jobs = rawJobs is List
        ? rawJobs
            .whereType<Map>()
            .map((e) => TripBookingJob.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <TripBookingJob>[];

    final rawTracks = json['VB_Trip_Track'];
    final List<TripTrackRecord> tracks = rawTracks is List
        ? rawTracks
            .whereType<Map>()
            .map((e) => TripTrackRecord.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <TripTrackRecord>[];

    return TripManagementModel(
      id: json['id']?.toString() ?? '',
      tripNumber: json['tripNumber']?.toString() ?? '',
      source: json['source']?.toString() ?? '',
      via: json['via']?.toString(),
      destination: json['destination']?.toString() ?? '',
      routeName: json['routeName']?.toString(),
      routeKm: _toDouble(json['routeKm']) ?? 0.0,
      routeEta: json['routeEta']?.toString(),
      routeEtaSeconds: _toInt(json['routeEtaSeconds']),
      routeId: json['routeId']?.toString(),
      branchId: json['branchId']?.toString(),
      branch: json['branch'] is Map
          ? TripBranch.fromJson(Map<String, dynamic>.from(json['branch']))
          : null,
      startDate: json['startDate']?.toString(),
      tripPlanStartDate: json['tripPlanStartDate']?.toString(),
      endDate: json['endDate']?.toString(),
      statusId: json['statusId']?.toString(),
      previousStatus: json['previousStatus']?.toString(),
      legBehavior: legs,
      vehicleTypeId: json['vehicleTypeId']?.toString(),
      mode: json['mode']?.toString() ?? 'Road',
      loadStatus: json['loadStatus']?.toString() ?? 'EMPTY',
      customerId: json['customerId']?.toString(),
      customerName: json['customerName']?.toString(),
      customer: json['customer'] is Map
          ? TripCustomer.fromJson(Map<String, dynamic>.from(json['customer']))
          : null,
      driverId: json['driverId']?.toString(),
      driverName: json['driverName']?.toString(),
      driverContact: json['driverContact']?.toString(),
      driverCode: json['driverCode']?.toString(),
      driver: json['driver'] is Map
          ? TripDriver.fromJson(Map<String, dynamic>.from(json['driver']))
          : null,
      vehicleId: json['vehicleId']?.toString(),
      vehicleNumber: json['vehicleNumber']?.toString(),
      vehicle: json['vehicle'] is Map
          ? TripVehicle.fromJson(Map<String, dynamic>.from(json['vehicle']))
          : null,
      tripSheetId: json['tripSheetId']?.toString(),
      tripSheet: json['tripSheet'] is Map
          ? TripSheetInfo.fromJson(Map<String, dynamic>.from(json['tripSheet']))
          : null,
      ownershipType: json['ownershipType']?.toString() ?? 'Own',
      totalWeight: _toDouble(json['totalWeight']) ?? 0.0,
      totalVolume: _toDouble(json['totalVolume']) ?? 0.0,
      clientId: _toInt(json['clientId']),
      createdAt: json['createdAt']?.toString(),
      createdBy: json['createdBy']?.toString(),
      createdById: json['createdById']?.toString(),
      createdByRole: json['createdByRole']?.toString(),
      allocatedAt: json['allocatedAt']?.toString(),
      allocatedBy: json['allocatedBy']?.toString(),
      entrySource: json['entrySource']?.toString(),
      companyId: json['companyId']?.toString(),
      company: json['company'] is Map
          ? TripCompany.fromJson(Map<String, dynamic>.from(json['company']))
          : null,
      vendorId: json['vendorId']?.toString(),
      vendor: json['vendor'] is Map
          ? TripVendor.fromJson(Map<String, dynamic>.from(json['vendor']))
          : null,
      bidId: json['bidId']?.toString(),
      selectedBidSupplierId: json['selectedBidSupplierId']?.toString(),
      isCancelled: json['isCancelled'] == true,
      advanceBudgetMatrixId: json['advanceBudgetMatrixId']?.toString(),
      status: json['status'] is Map
          ? TripStatus.fromJson(Map<String, dynamic>.from(json['status']))
          : null,
      vehicleType: json['vehicleType'] is Map
          ? TripVehicleType.fromJson(Map<String, dynamic>.from(json['vehicleType']))
          : null,
      route: json['route'] is Map
          ? TripRouteInfo.fromJson(Map<String, dynamic>.from(json['route']))
          : null,
      bookingJobs: jobs,
      tripTracks: tracks,
      hubLoadings: json['hubLoadings'] is List ? List.from(json['hubLoadings']) : [],
      hubReceivings: json['hubReceivings'] is List ? List.from(json['hubReceivings']) : [],
      hubScanSessions: json['hubScanSessions'] is List ? List.from(json['hubScanSessions']) : [],
      tripEvents: json['tripEvents'] is List ? List.from(json['tripEvents']) : [],
      vehicleInfos: json['vehicleInfos'] is List ? List.from(json['vehicleInfos']) : [],
      tripHandlers: json['tripHandlers'] is List ? List.from(json['tripHandlers']) : [],
      tripEquipments: json['tripEquipments'] is List ? List.from(json['tripEquipments']) : [],
      bid: json['bid'],
    );
  }

  /// Convenience getters for UI
  String get effectiveVehicleNumber {
    if (vehicleNumber != null && vehicleNumber!.trim().isNotEmpty && vehicleNumber != 'null') {
      return vehicleNumber!.trim();
    }
    if (vehicle?.vehicleNumber != null && vehicle!.vehicleNumber!.trim().isNotEmpty) {
      return vehicle!.vehicleNumber!.trim();
    }
    if (tripSheet?.vehicle?.vehicleNumber != null &&
        tripSheet!.vehicle!.vehicleNumber!.trim().isNotEmpty) {
      return tripSheet!.vehicle!.vehicleNumber!.trim();
    }
    return 'No Vehicle';
  }

  String get effectiveDriverName {
    if (driverName != null && driverName!.trim().isNotEmpty && driverName != 'null') {
      return driverName!.trim();
    }
    if (driver?.name != null && driver!.name!.trim().isNotEmpty) {
      return driver!.name!.trim();
    }
    if (driver?.nameCode != null && driver!.nameCode!.trim().isNotEmpty) {
      return driver!.nameCode!.trim();
    }
    if (tripSheet?.driver?.nameCode != null &&
        tripSheet!.driver!.nameCode!.trim().isNotEmpty) {
      return tripSheet!.driver!.nameCode!.trim();
    }
    return 'Driver: Unassigned';
  }

  String get effectiveCustomerName {
    if (customerName != null && customerName!.trim().isNotEmpty && customerName != 'null') {
      return customerName!.trim();
    }
    if (customer?.name != null && customer!.name!.trim().isNotEmpty) {
      return customer!.name!.trim();
    }
    if (bookingJobs.isNotEmpty && bookingJobs.first.customerName != null) {
      return bookingJobs.first.customerName!;
    }
    return '—';
  }

  String get effectiveStatus {
    return status?.codeValue ?? 'Created';
  }

  String get effectiveBranch {
    if (branch?.branchName != null && branch!.branchName!.trim().isNotEmpty) {
      return branch!.branchName!.trim();
    }
    if (branch?.branchCode != null && branch!.branchCode!.trim().isNotEmpty) {
      return branch!.branchCode!.trim();
    }
    return source.isNotEmpty ? source : '—';
  }
}

class TripBranch {
  final String? id;
  final String? branchName;
  final String? branchCode;

  TripBranch({this.id, this.branchName, this.branchCode});

  factory TripBranch.fromJson(Map<String, dynamic> json) => TripBranch(
        id: json['id']?.toString(),
        branchName: json['branchName']?.toString(),
        branchCode: json['branchCode']?.toString(),
      );
}

class TripStatus {
  final String? id;
  final String? codeValue;

  TripStatus({this.id, this.codeValue});

  factory TripStatus.fromJson(Map<String, dynamic> json) => TripStatus(
        id: json['id']?.toString(),
        codeValue: json['codeValue']?.toString(),
      );
}

class TripVehicleType {
  final String? id;
  final String? vehicleType;
  final double? capacity;

  TripVehicleType({this.id, this.vehicleType, this.capacity});

  factory TripVehicleType.fromJson(Map<String, dynamic> json) => TripVehicleType(
        id: json['id']?.toString(),
        vehicleType: json['vehicleType']?.toString(),
        capacity: _toDouble(json['capacity']),
      );
}

class TripVehicle {
  final String? id;
  final String? vehicleNumber;

  TripVehicle({this.id, this.vehicleNumber});

  factory TripVehicle.fromJson(Map<String, dynamic> json) => TripVehicle(
        id: json['id']?.toString(),
        vehicleNumber: json['vehicleNumber']?.toString(),
      );
}

class TripDriver {
  final String? id;
  final String? name;
  final String? nameCode;
  final String? mobile;
  final String? licenseNumber;

  TripDriver({
    this.id,
    this.name,
    this.nameCode,
    this.mobile,
    this.licenseNumber,
  });

  factory TripDriver.fromJson(Map<String, dynamic> json) => TripDriver(
        id: json['id']?.toString(),
        name: json['name']?.toString(),
        nameCode: json['nameCode']?.toString(),
        mobile: json['mobile']?.toString(),
        licenseNumber: json['licenseNumber']?.toString(),
      );
}

class TripCustomer {
  final String? id;
  final String? name;
  final String? code;
  final String? nameCode;

  TripCustomer({this.id, this.name, this.code, this.nameCode});

  factory TripCustomer.fromJson(Map<String, dynamic> json) => TripCustomer(
        id: json['id']?.toString(),
        name: json['name']?.toString(),
        code: json['code']?.toString(),
        nameCode: json['nameCode']?.toString(),
      );
}

class TripSheetInfo {
  final String? id;
  final String? tripSheetNumber;
  final TripVehicle? vehicle;
  final TripDriver? driver;

  TripSheetInfo({
    this.id,
    this.tripSheetNumber,
    this.vehicle,
    this.driver,
  });

  factory TripSheetInfo.fromJson(Map<String, dynamic> json) => TripSheetInfo(
        id: json['id']?.toString(),
        tripSheetNumber: json['tripSheetNumber']?.toString(),
        vehicle: json['vehicle'] is Map
            ? TripVehicle.fromJson(Map<String, dynamic>.from(json['vehicle']))
            : null,
        driver: json['driver'] is Map
            ? TripDriver.fromJson(Map<String, dynamic>.from(json['driver']))
            : null,
      );
}

class TripCompany {
  final String? id;
  final String? name;
  final String? code;
  final String? nameCode;

  TripCompany({this.id, this.name, this.code, this.nameCode});

  factory TripCompany.fromJson(Map<String, dynamic> json) => TripCompany(
        id: json['id']?.toString(),
        name: json['name']?.toString(),
        code: json['code']?.toString(),
        nameCode: json['nameCode']?.toString(),
      );
}

class TripVendor {
  final String? id;
  final String? name;
  final String? code;

  TripVendor({this.id, this.name, this.code});

  factory TripVendor.fromJson(Map<String, dynamic> json) => TripVendor(
        id: json['id']?.toString(),
        name: json['name']?.toString(),
        code: json['code']?.toString(),
      );
}

class TripRouteInfo {
  final String? id;
  final String? name;
  final double? routeKm;

  TripRouteInfo({this.id, this.name, this.routeKm});

  factory TripRouteInfo.fromJson(Map<String, dynamic> json) => TripRouteInfo(
        id: json['id']?.toString(),
        name: json['name']?.toString(),
        routeKm: _toDouble(json['routeKm']),
      );
}

class TripBookingJob {
  final String id;
  final String? serviceName;
  final String? subServiceName;
  final String? jobName;
  final String? jobType;
  final String? legBehavior;
  final int? totalPackages;
  final double? totalWeight;
  final double? totalVolume;
  final double? totalDistance;
  final double? distance;
  final String? expectedDeliveryDate;
  final String? from;
  final String? to;
  final String? mode;
  final String? status;
  final String? cnNumber;
  final String? customerName;
  final String? consignorName;
  final String? consigneeName;
  final String? gcNumber;

  TripBookingJob({
    required this.id,
    this.serviceName,
    this.subServiceName,
    this.jobName,
    this.jobType,
    this.legBehavior,
    this.totalPackages,
    this.totalWeight,
    this.totalVolume,
    this.totalDistance,
    this.distance,
    this.expectedDeliveryDate,
    this.from,
    this.to,
    this.mode,
    this.status,
    this.cnNumber,
    this.customerName,
    this.consignorName,
    this.consigneeName,
    this.gcNumber,
  });

  factory TripBookingJob.fromJson(Map<String, dynamic> json) {
    String? custName;
    String? cnrName;
    String? cneName;
    String? gcNum = json['cnNumber']?.toString();

    if (json['bookingRequest'] is Map) {
      final br = json['bookingRequest'];
      custName = br['customerName']?.toString();
      cnrName = br['consignorName']?.toString();
      cneName = br['consigneeName']?.toString();
      if (gcNum == null && br['gcNumber'] != null) {
        gcNum = br['gcNumber']?.toString();
      }
    }

    if (json['goodsConsignment'] is Map) {
      final gc = json['goodsConsignment'];
      if (gcNum == null && gc['gcNumber'] != null) {
        gcNum = gc['gcNumber']?.toString();
      }
      if (cnrName == null && gc['consignorName'] != null) {
        cnrName = gc['consignorName']?.toString();
      }
      if (cneName == null && gc['consigneeName'] != null) {
        cneName = gc['consigneeName']?.toString();
      }
    }

    return TripBookingJob(
      id: json['id']?.toString() ?? '',
      serviceName: json['serviceName']?.toString(),
      subServiceName: json['subServiceName']?.toString(),
      jobName: json['jobName']?.toString(),
      jobType: json['jobType']?.toString(),
      legBehavior: json['legBehavior']?.toString(),
      totalPackages: _toInt(json['totalPackages'] ?? json['totalPackage']),
      totalWeight: _toDouble(json['totalWeight']),
      totalVolume: _toDouble(json['totalVolume']),
      totalDistance: _toDouble(json['totalDistance']),
      distance: _toDouble(json['distance']),
      expectedDeliveryDate: json['expectedDeliveryDate']?.toString(),
      from: json['from']?.toString(),
      to: json['to']?.toString(),
      mode: json['mode']?.toString(),
      status: json['status']?.toString(),
      cnNumber: json['cnNumber']?.toString(),
      customerName: custName ?? json['customerName']?.toString(),
      consignorName: cnrName,
      consigneeName: cneName ?? json['consigneeName']?.toString(),
      gcNumber: gcNum,
    );
  }
}

class TripTrackRecord {
  final String id;
  final String? tripNumber;
  final String? recordType;
  final String? recordValue;
  final String? source;
  final String? destination;
  final String? currentLocation;
  final String? remarks;
  final String? createdBy;
  final String? createdAt;
  final String? statusCodeValue;

  TripTrackRecord({
    required this.id,
    this.tripNumber,
    this.recordType,
    this.recordValue,
    this.source,
    this.destination,
    this.currentLocation,
    this.remarks,
    this.createdBy,
    this.createdAt,
    this.statusCodeValue,
  });

  factory TripTrackRecord.fromJson(Map<String, dynamic> json) {
    String? statusVal;
    if (json['status'] is Map) {
      statusVal = json['status']['codeValue']?.toString();
    }
    return TripTrackRecord(
      id: json['id']?.toString() ?? '',
      tripNumber: json['tripNumber']?.toString(),
      recordType: json['recordType']?.toString(),
      recordValue: json['recordValue']?.toString(),
      source: json['source']?.toString(),
      destination: json['destination']?.toString(),
      currentLocation: json['currentLocation']?.toString(),
      remarks: json['remarks']?.toString(),
      createdBy: json['createdBy']?.toString(),
      createdAt: json['createdAt']?.toString(),
      statusCodeValue: statusVal ?? json['recordValue']?.toString(),
    );
  }
}

double? _toDouble(dynamic val) {
  if (val == null) return null;
  if (val is num) return val.toDouble();
  if (val is String) return double.tryParse(val);
  return null;
}

int? _toInt(dynamic val) {
  if (val == null) return null;
  if (val is num) return val.toInt();
  if (val is String) return int.tryParse(val);
  return null;
}
