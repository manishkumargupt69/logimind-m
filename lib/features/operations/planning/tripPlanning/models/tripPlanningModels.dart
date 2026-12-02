class TripPlanningSearchResponse {
  final String? status;
  final String? message;
  final TripPlanningSearchData? data;

  TripPlanningSearchResponse({this.status, this.message, this.data});

  factory TripPlanningSearchResponse.fromJson(Map<String, dynamic> json) {
    return TripPlanningSearchResponse(
      status: json['status']?.toString(),
      message: json['message']?.toString(),
      data: json['data'] is Map<String, dynamic>
          ? TripPlanningSearchData.fromJson(Map<String, dynamic>.from(json['data']))
          : null,
    );
  }
}

class TripPlanningSearchData {
  final List<TripPlanningRecord> data;
  final int totalRecords;
  final int totalPages;
  final int currentPage;

  TripPlanningSearchData({
    required this.data,
    required this.totalRecords,
    required this.totalPages,
    required this.currentPage,
  });

  factory TripPlanningSearchData.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final list = rawList is List
        ? rawList
        .whereType<Map>()
        .map((e) => TripPlanningRecord.fromJson(Map<String, dynamic>.from(e)))
        .toList()
        : <TripPlanningRecord>[];
    return TripPlanningSearchData(
      data: list,
      totalRecords: _toInt(json['totalRecords']) ?? 0,
      totalPages: _toInt(json['totalPages']) ?? 1,
      currentPage: _toInt(json['currentPage']) ?? 1,
    );
  }
}

class TripPlanningRecord {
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
  final String? startDate;
  final String? tripPlanStartDate;
  final String? endDate;
  final String? tripStatus;
  final String? statusId;
  final List<String> legBehavior;
  final String? vehicleTypeId;
  final String? mode;
  final String? loadStatus;
  final String? customerId;
  final String? customerName;
  final String? driverId;
  final String? vehicleId;
  final String? tripSheetId;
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
  final String? companyId;
  final String? vendorId;
  final String? bidId;
  final String? vehicleNumber;
  final String? driverName;
  final String? driverContact;
  final String? driverCode;
  final String? selectedBidSupplierId;
  final bool isCancelled;
  final String? advanceBudgetMatrixId;

  // Relations
  final List<dynamic> hubLoadings;
  final List<dynamic> hubReceivings;
  final List<dynamic> hubScanSessions;
  final List<TripBookingJob> bookingJobs;
  final List<TripEvent> tripEvents;
  final List<dynamic> vehicleInfos;
  final TripPlanningStatus? status;
  final TripPlanningVehicleType? vehicleType;
  final dynamic vendor;
  final TripPlanningVehicle? vehicle;
  final TripPlanningDriver? driver;
  final List<TripPlanningHandler> tripHandlers;
  final List<TripPlanningEquipment> tripEquipments;
  final dynamic bid;
  final TripPlanningTripSheet? tripSheet;

  TripPlanningRecord({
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
    this.startDate,
    this.tripPlanStartDate,
    this.endDate,
    this.tripStatus,
    this.statusId,
    required this.legBehavior,
    this.vehicleTypeId,
    this.mode,
    this.loadStatus,
    this.customerId,
    this.customerName,
    this.driverId,
    this.vehicleId,
    this.tripSheetId,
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
    this.companyId,
    this.vendorId,
    this.bidId,
    this.vehicleNumber,
    this.driverName,
    this.driverContact,
    this.driverCode,
    this.selectedBidSupplierId,
    required this.isCancelled,
    this.advanceBudgetMatrixId,
    required this.hubLoadings,
    required this.hubReceivings,
    required this.hubScanSessions,
    required this.bookingJobs,
    required this.tripEvents,
    required this.vehicleInfos,
    this.status,
    this.vehicleType,
    this.vendor,
    this.vehicle,
    this.driver,
    required this.tripHandlers,
    required this.tripEquipments,
    this.bid,
    this.tripSheet,
  });

  factory TripPlanningRecord.fromJson(Map<String, dynamic> json) {
    final rawLegs = json['legBehavior'];
    final List<String> legs = rawLegs is List ? rawLegs.map((e) => e.toString()).toList() : <String>[];

    final rawJobs = json['bookingJobs'];
    final List<TripBookingJob> jobs = rawJobs is List
        ? rawJobs.whereType<Map>().map((e) => TripBookingJob.fromJson(Map<String, dynamic>.from(e))).toList()
        : <TripBookingJob>[];

    final rawEvents = json['tripEvents'];
    final List<TripEvent> events = rawEvents is List
        ? rawEvents.whereType<Map>().map((e) => TripEvent.fromJson(Map<String, dynamic>.from(e))).toList()
        : <TripEvent>[];

    final rawHandlers = json['tripHandlers'];
    final List<TripPlanningHandler> handlers = rawHandlers is List
        ? rawHandlers.whereType<Map>().map((e) => TripPlanningHandler.fromJson(Map<String, dynamic>.from(e))).toList()
        : <TripPlanningHandler>[];

    final rawEquipments = json['tripEquipments'];
    final List<TripPlanningEquipment> equipments = rawEquipments is List
        ? rawEquipments.whereType<Map>().map((e) => TripPlanningEquipment.fromJson(Map<String, dynamic>.from(e))).toList()
        : <TripPlanningEquipment>[];

    return TripPlanningRecord(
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
      startDate: json['startDate']?.toString(),
      tripPlanStartDate: json['tripPlanStartDate']?.toString(),
      endDate: json['endDate']?.toString(),
      tripStatus: json['tripStatus']?.toString(),
      statusId: json['statusId']?.toString(),
      legBehavior: legs,
      vehicleTypeId: json['vehicleTypeId']?.toString(),
      mode: json['mode']?.toString(),
      loadStatus: json['loadStatus']?.toString(),
      customerId: json['customerId']?.toString(),
      customerName: json['customerName']?.toString(),
      driverId: json['driverId']?.toString(),
      vehicleId: json['vehicleId']?.toString(),
      tripSheetId: json['tripSheetId']?.toString(),
      ownershipType: json['ownershipType']?.toString(),
      totalWeight: _toDouble(json['totalWeight']) ?? 0.0,
      totalVolume: _toDouble(json['totalVolume']) ?? 0.0,
      clientId: _toInt(json['clientId']),
      createdAt: json['createdAt']?.toString(),
      createdBy: json['createdBy']?.toString(),
      createdById: json['createdById']?.toString(),
      createdByRole: json['createdByRole']?.toString(),
      allocatedAt: json['allocatedAt']?.toString(),
      allocatedBy: json['allocatedBy']?.toString(),
      companyId: json['companyId']?.toString(),
      vendorId: json['vendorId']?.toString(),
      bidId: json['bidId']?.toString(),
      vehicleNumber: json['vehicleNumber']?.toString(),
      driverName: json['driverName']?.toString(),
      driverContact: json['driverContact']?.toString(),
      driverCode: json['driverCode']?.toString(),
      selectedBidSupplierId: json['selectedBidSupplierId']?.toString(),
      isCancelled: json['isCancelled'] == true,
      advanceBudgetMatrixId: json['advanceBudgetMatrixId']?.toString(),
      hubLoadings: json['hubLoadings'] is List ? List.from(json['hubLoadings']) : [],
      hubReceivings: json['hubReceivings'] is List ? List.from(json['hubReceivings']) : [],
      hubScanSessions: json['hubScanSessions'] is List ? List.from(json['hubScanSessions']) : [],
      bookingJobs: jobs,
      tripEvents: events,
      vehicleInfos: json['vehicleInfos'] is List ? List.from(json['vehicleInfos']) : [],
      status: json['status'] is Map
          ? TripPlanningStatus.fromJson(Map<String, dynamic>.from(json['status']))
          : null,
      vehicleType: json['vehicleType'] is Map
          ? TripPlanningVehicleType.fromJson(Map<String, dynamic>.from(json['vehicleType']))
          : null,
      vendor: json['vendor'],
      vehicle: json['vehicle'] is Map
          ? TripPlanningVehicle.fromJson(Map<String, dynamic>.from(json['vehicle']))
          : null,
      driver: json['driver'] is Map
          ? TripPlanningDriver.fromJson(Map<String, dynamic>.from(json['driver']))
          : null,
      tripHandlers: handlers,
      tripEquipments: equipments,
      bid: json['bid'],
      tripSheet: json['tripSheet'] is Map
          ? TripPlanningTripSheet.fromJson(Map<String, dynamic>.from(json['tripSheet']))
          : null,
    );
  }

  /// Whether this trip is ended or completed.
  bool get isEnded {
    if (endDate != null && endDate!.trim().isNotEmpty && endDate != 'null') {
      return true;
    }
    final tStatus = (tripStatus ?? '').trim().toUpperCase();
    if (tStatus == 'ENDED' || tStatus == 'COMPLETED' || tStatus == 'TRIP ENDED' || tStatus == 'TRIP_ENDED') {
      return true;
    }
    final code = (status?.codeValue ?? '').trim().toUpperCase();
    if (code == 'ENDED' || code == 'COMPLETED' || code == 'TRIP ENDED' || code == 'TRIP_ENDED') {
      return true;
    }
    for (final e in tripEvents) {
      final evCode = (e.raw?['eventCode'] ?? e.eventName ?? '').toString().trim().toUpperCase();
      if (evCode == 'END_TRIP' || evCode == 'END' || evCode == 'TRIP_ENDED' || evCode == 'COMPLETED') {
        return true;
      }
    }
    return false;
  }
}

class TripPlanningStatus {
  final String? codeValue;
  TripPlanningStatus({this.codeValue});
  factory TripPlanningStatus.fromJson(Map<String, dynamic> json) =>
      TripPlanningStatus(codeValue: json['codeValue']?.toString());
}

class TripPlanningVehicleType {
  final String? vehicleType;
  final double? capacity;

  TripPlanningVehicleType({this.vehicleType, this.capacity});

  factory TripPlanningVehicleType.fromJson(Map<String, dynamic> json) =>
      TripPlanningVehicleType(
        vehicleType: json['vehicleType']?.toString(),
        capacity: _toDouble(json['capacity']),
      );
}

class TripPlanningVehicle {
  final String? vehicleNumber;
  TripPlanningVehicle({this.vehicleNumber});
  factory TripPlanningVehicle.fromJson(Map<String, dynamic> json) =>
      TripPlanningVehicle(vehicleNumber: json['vehicleNumber']?.toString());
}

class TripPlanningDriver {
  final String? nameCode;
  TripPlanningDriver({this.nameCode});
  factory TripPlanningDriver.fromJson(Map<String, dynamic> json) =>
      TripPlanningDriver(nameCode: json['nameCode']?.toString());
}

class TripPlanningTripSheet {
  final String id;
  final String? tripSheetNumber;
  final String? vehicleId;
  final String? driverId;
  final String? creationDate;
  final String? fromDate;
  final String? toDate;
  final String? statusId;
  final String? branchId;
  final String? createdBy;
  final String? createdAt;
  final TripPlanningVehicle? vehicle;
  final TripPlanningDriver? driver;

  TripPlanningTripSheet({
    required this.id,
    this.tripSheetNumber,
    this.vehicleId,
    this.driverId,
    this.creationDate,
    this.fromDate,
    this.toDate,
    this.statusId,
    this.branchId,
    this.createdBy,
    this.createdAt,
    this.vehicle,
    this.driver,
  });

  factory TripPlanningTripSheet.fromJson(Map<String, dynamic> json) {
    return TripPlanningTripSheet(
      id: json['id']?.toString() ?? '',
      tripSheetNumber: json['tripSheetNumber']?.toString(),
      vehicleId: json['vehicleId']?.toString(),
      driverId: json['driverId']?.toString(),
      creationDate: json['creationDate']?.toString(),
      fromDate: json['fromDate']?.toString(),
      toDate: json['toDate']?.toString(),
      statusId: json['statusId']?.toString(),
      branchId: json['branchId']?.toString(),
      createdBy: json['createdBy']?.toString(),
      createdAt: json['createdAt']?.toString(),
      vehicle: json['vehicle'] is Map
          ? TripPlanningVehicle.fromJson(Map<String, dynamic>.from(json['vehicle']))
          : null,
      driver: json['driver'] is Map
          ? TripPlanningDriver.fromJson(Map<String, dynamic>.from(json['driver']))
          : null,
    );
  }
}

class TripBookingJob {
  final String id;
  final String? startDate;
  final String? endDate;
  final String? serviceName;
  final String? subServiceName;
  final String? jobId;
  final String? jobName;
  final String? jobLocation;
  final String? jobType;
  final String? descriptions;
  final String? instructions;
  final int sequence;
  final bool mandatory;
  final String? legBehavior;
  final int totalPackages;
  final double totalWeight;
  final double totalVolume;
  final double totalDistance;
  final double distance;
  final String? expectedDeliveryDate;
  final String? ageingDays;
  final String? transitTime;
  final String? from;
  final String? to;
  final String? mode;
  final String? status;
  final String? remark;
  final String? bookingNo;
  final String? gcNumber;
  final String? cnType;
  final String? customerName;
  final String? consigneeName;
  final String? consignorAddress;
  final String? consigneeAddress;
  final String? sourceLocationAddress;
  final String? destinationLocationAddress;

  final double? sourceLatitude;
  final double? sourceLongitude;
  final double? destinationLatitude;
  final double? destinationLongitude;
  final double? consignorLatitude;
  final double? consignorLongitude;
  final double? consigneeLatitude;
  final double? consigneeLongitude;

  TripBookingJob({
    required this.id,
    this.startDate,
    this.endDate,
    this.serviceName,
    this.subServiceName,
    this.jobId,
    this.jobName,
    this.jobLocation,
    this.jobType,
    this.descriptions,
    this.instructions,
    required this.sequence,
    required this.mandatory,
    this.legBehavior,
    required this.totalPackages,
    required this.totalWeight,
    required this.totalVolume,
    required this.totalDistance,
    required this.distance,
    this.expectedDeliveryDate,
    this.ageingDays,
    this.transitTime,
    this.from,
    this.to,
    this.mode,
    this.status,
    this.remark,
    this.bookingNo,
    this.gcNumber,
    this.cnType,
    this.customerName,
    this.consigneeName,
    this.consignorAddress,
    this.consigneeAddress,
    this.sourceLocationAddress,
    this.destinationLocationAddress,
    this.sourceLatitude,
    this.sourceLongitude,
    this.destinationLatitude,
    this.destinationLongitude,
    this.consignorLatitude,
    this.consignorLongitude,
    this.consigneeLatitude,
    this.consigneeLongitude,
  });

  factory TripBookingJob.fromJson(Map<String, dynamic> json) {
    String? resolveTypeVal(dynamic raw) {
      if (raw == null) return null;
      if (raw is Map) {
        final v = raw['codeValue'] ?? raw['name'] ?? raw['value'] ?? raw['type'];
        if (v != null && v.toString().trim().isNotEmpty) {
          return v.toString().trim();
        }
        return null;
      }
      final s = raw.toString().trim();
      return s.isNotEmpty && s.toLowerCase() != 'null' ? s : null;
    }

    String? extractCnType() {
      const keys = ['cnType', 'gcType', 'brType', 'consignmentType'];
      for (final k in keys) {
        final v = resolveTypeVal(json[k]);
        if (v != null) return v;
      }
      final br = json['bookingRequest'];
      if (br is Map) {
        for (final k in keys) {
          final v = resolveTypeVal(br[k]);
          if (v != null) return v;
        }
        final gc = br['gc'] ?? br['goodsConsignment'];
        if (gc is Map) {
          for (final k in keys) {
            final v = resolveTypeVal(gc[k]);
            if (v != null) return v;
          }
        }
      }
      final gcDirect = json['goodsConsignment'] ?? json['gc'];
      if (gcDirect is Map) {
        for (final k in keys) {
          final v = resolveTypeVal(gcDirect[k]);
          if (v != null) return v;
        }
      }
      return null;
    }

    // Helper to extract double values across nested maps
    double extractDouble(List<String> keys) {
      for (final key in keys) {
        if (json[key] != null) {
          final val = _toDouble(json[key]);
          if (val != null && val > 0) return val;
        }
      }

      final br = json['bookingRequest'];
      if (br is Map) {
        for (final key in keys) {
          if (br[key] != null) {
            final val = _toDouble(br[key]);
            if (val != null && val > 0) return val;
          }
        }

        final gc = br['gc'];
        if (gc is Map) {
          for (final key in keys) {
            if (gc[key] != null) {
              final val = _toDouble(gc[key]);
              if (val != null && val > 0) return val;
            }
          }
        }
      }

      final gcDirect = json['goodsConsignment'];
      if (gcDirect is Map) {
        for (final key in keys) {
          if (gcDirect[key] != null) {
            final val = _toDouble(gcDirect[key]);
            if (val != null && val > 0) return val;
          }
        }
      }
      return 0.0;
    }

    // Helper to extract integer values across nested maps
    int extractInt(List<String> keys) {
      for (final key in keys) {
        if (json[key] != null) {
          final val = _toInt(json[key]);
          if (val != null && val > 0) return val;
        }
      }

      final br = json['bookingRequest'];
      if (br is Map) {
        for (final key in keys) {
          if (br[key] != null) {
            final val = _toInt(br[key]);
            if (val != null && val > 0) return val;
          }
        }

        final gc = br['gc'];
        if (gc is Map) {
          for (final key in keys) {
            if (gc[key] != null) {
              final val = _toInt(gc[key]);
              if (val != null && val > 0) return val;
            }
          }
        }
      }

      final gcDirect = json['goodsConsignment'];
      if (gcDirect is Map) {
        for (final key in keys) {
          if (gcDirect[key] != null) {
            final val = _toInt(gcDirect[key]);
            if (val != null && val > 0) return val;
          }
        }
      }
      return 0;
    }

    final double weight = extractDouble(['totalWeight', 'weight', 'loadWeight']);
    final double volume = extractDouble(['totalVolume', 'volume', 'loadVolume']);
    final int packages = extractInt(['totalPackages', 'packages', 'noOfPackages', 'packageCount']);

    return TripBookingJob(
      id: json['id']?.toString() ?? '',
      startDate: json['startDate']?.toString(),
      endDate: json['endDate']?.toString(),
      serviceName: json['serviceName']?.toString(),
      subServiceName: json['subServiceName']?.toString(),
      jobId: json['jobId']?.toString(),
      jobName: json['jobName']?.toString(),
      jobLocation: json['jobLocation']?.toString(),
      jobType: json['jobType']?.toString(),
      descriptions: json['descriptions']?.toString(),
      instructions: json['instructions']?.toString(),
      sequence: _toInt(json['sequence']) ?? 1,
      mandatory: json['mandatory'] == true,
      legBehavior: json['legBehavior']?.toString(),
      totalPackages: packages,
      totalWeight: weight,
      totalVolume: volume,
      totalDistance: _toDouble(json['totalDistance']) ?? 0.0,
      distance: _toDouble(json['distance']) ?? 0.0,
      expectedDeliveryDate: json['expectedDeliveryDate']?.toString(),
      ageingDays: json['ageingDays']?.toString(),
      transitTime: json['transitTime']?.toString(),
      from: json['from']?.toString() ??
          json['source']?.toString() ??
          json['sourceLocation']?['locationName']?.toString() ??
          json['sourceLocation']?['nameCode']?.toString() ??
          json['sourceLocation']?['name']?.toString() ??
          json['bookingRequest']?['consignor']?['locationName']?.toString() ??
          json['bookingRequest']?['consignor']?['nameCode']?.toString() ??
          json['bookingRequest']?['consignor']?['name']?.toString(),
      to: json['to']?.toString() ??
          json['destination']?.toString() ??
          json['destinationLocation']?['locationName']?.toString() ??
          json['destinationLocation']?['nameCode']?.toString() ??
          json['destinationLocation']?['name']?.toString() ??
          json['bookingRequest']?['consignee']?['locationName']?.toString() ??
          json['bookingRequest']?['consignee']?['nameCode']?.toString() ??
          json['bookingRequest']?['consignee']?['name']?.toString(),
      mode: json['mode']?.toString(),
      status: json['status']?.toString(),
      remark: json['remark']?.toString(),
      bookingNo: json['bookingRequest']?['bookingNo']?.toString() ?? json['bookingNo']?.toString(),
      gcNumber: parseGcNumber(
        json['cn'] ??
        json['goodsConsignment']?['gcNumber'] ??
        json['goodsConsignment']?['cn'] ??
        json['gcNumber'] ??
        json['bookingRequest']?['gcNumber'] ??
        json['bookingRequest']?['bookingNo'] ??
        json['bookingNo'],
      ),
      cnType: extractCnType(),
      customerName: json['bookingRequest']?['customerName']?.toString() ?? json['customerName']?.toString(),
      consigneeName: json['bookingRequest']?['consigneeName']?.toString() ?? json['consigneeName']?.toString(),
      consignorAddress: json['bookingRequest']?['consignorAddress']?.toString() ??
          json['consignorAddress']?.toString() ??
          json['bookingRequest']?['consignor']?['address']?.toString() ??
          json['consignor']?['address']?.toString() ??
          json['bookingRequest']?['consignorAddressLine1']?.toString() ??
          json['bookingRequest']?['consignor']?['addressLine1']?.toString(),
      consigneeAddress: json['bookingRequest']?['consigneeAddress']?.toString() ??
          json['consigneeAddress']?.toString() ??
          json['bookingRequest']?['consignee']?['address']?.toString() ??
          json['consignee']?['address']?.toString() ??
          json['bookingRequest']?['consigneeAddressLine1']?.toString() ??
          json['bookingRequest']?['consignee']?['addressLine1']?.toString(),
      sourceLocationAddress: json['sourceLocation']?['address']?.toString(),
      destinationLocationAddress: json['destinationLocation']?['address']?.toString(),
      sourceLatitude: _toDouble(json['sourceLatitude'] ?? json['sourceLocation']?['latitude'] ?? json['bookingRequest']?['consignor']?['latitude'] ?? json['consignor']?['latitude']),
      sourceLongitude: _toDouble(json['sourceLongitude'] ?? json['sourceLocation']?['longitude'] ?? json['bookingRequest']?['consignor']?['longitude'] ?? json['consignor']?['longitude']),
      destinationLatitude: _toDouble(json['destinationLatitude'] ?? json['destinationLocation']?['latitude'] ?? json['bookingRequest']?['consignee']?['latitude'] ?? json['consignee']?['latitude']),
      destinationLongitude: _toDouble(json['destinationLongitude'] ?? json['destinationLocation']?['longitude'] ?? json['bookingRequest']?['consignee']?['longitude'] ?? json['consignee']?['longitude']),
      consignorLatitude: _toDouble(json['bookingRequest']?['consignor']?['latitude'] ?? json['consignor']?['latitude']),
      consignorLongitude: _toDouble(json['bookingRequest']?['consignor']?['longitude'] ?? json['consignor']?['longitude']),
      consigneeLatitude: _toDouble(json['bookingRequest']?['consignee']?['latitude'] ?? json['consignee']?['latitude']),
      consigneeLongitude: _toDouble(json['bookingRequest']?['consignee']?['longitude'] ?? json['consignee']?['longitude']),
    );
  }
}

class TripPlanningHandler {
  final dynamic bid;
  final List<TripPlanningHandlerDetail> details;
  final Map<String, dynamic>? rawJson;

  TripPlanningHandler({this.bid, required this.details, this.rawJson});

  factory TripPlanningHandler.fromJson(Map<String, dynamic> json) {
    final rawDetails = json['details'];
    final List<TripPlanningHandlerDetail> parsedDetails = rawDetails is List
        ? rawDetails.whereType<Map>().map((e) => TripPlanningHandlerDetail.fromJson(Map<String, dynamic>.from(e))).toList()
        : <TripPlanningHandlerDetail>[];
    return TripPlanningHandler(
      bid: json['bid'],
      details: parsedDetails,
      rawJson: json,
    );
  }
}

class TripPlanningHandlerDetail {
  final String? id;
  final TripPlanningRole? role;
  final TripPlanningHandlerInfo? handlerInfo;
  final Map<String, dynamic>? rawJson;

  TripPlanningHandlerDetail({this.id, this.role, this.handlerInfo, this.rawJson});

  factory TripPlanningHandlerDetail.fromJson(Map<String, dynamic> json) {
    return TripPlanningHandlerDetail(
      id: json['id']?.toString(),
      role: json['role'] is Map ? TripPlanningRole.fromJson(Map<String, dynamic>.from(json['role'])) : null,
      handlerInfo: json['handlerInfo'] is Map ? TripPlanningHandlerInfo.fromJson(Map<String, dynamic>.from(json['handlerInfo'])) : null,
      rawJson: json,
    );
  }
}

class TripPlanningRole {
  final String? id;
  final String? roleName;
  TripPlanningRole({this.id, this.roleName});
  factory TripPlanningRole.fromJson(Map<String, dynamic> json) =>
      TripPlanningRole(id: json['id']?.toString(), roleName: json['roleName']?.toString());
}

class TripPlanningHandlerInfo {
  final String? employeeName;
  final String? empCode;
  final String? employeeContact;
  final String? vendorEmployeeId;
  final String? employeeId;

  TripPlanningHandlerInfo({this.employeeName, this.empCode, this.employeeContact, this.vendorEmployeeId, this.employeeId});

  factory TripPlanningHandlerInfo.fromJson(Map<String, dynamic> json) {
    return TripPlanningHandlerInfo(
      employeeName: json['employeeName']?.toString(),
      empCode: json['empCode']?.toString(),
      employeeContact: json['employeeContact']?.toString(),
      vendorEmployeeId: json['vendorEmployeeId']?.toString(),
      employeeId: json['employeeId']?.toString(),
    );
  }
}

class TripPlanningEquipment {
  final dynamic bid;
  final List<TripPlanningEquipmentDetail> details;
  final Map<String, dynamic>? rawJson;

  TripPlanningEquipment({this.bid, required this.details, this.rawJson});

  factory TripPlanningEquipment.fromJson(Map<String, dynamic> json) {
    final rawDetails = json['details'];
    final List<TripPlanningEquipmentDetail> parsedDetails = rawDetails is List
        ? rawDetails.whereType<Map>().map((e) => TripPlanningEquipmentDetail.fromJson(Map<String, dynamic>.from(e))).toList()
        : <TripPlanningEquipmentDetail>[];
    return TripPlanningEquipment(
      bid: json['bid'],
      details: parsedDetails,
      rawJson: json,
    );
  }
}

class TripPlanningEquipmentDetail {
  final String? id;
  final TripPlanningEquipmentItem? equipment;
  final TripPlanningEquipmentInfo? equipmentInfo;
  final Map<String, dynamic>? rawJson;

  TripPlanningEquipmentDetail({this.id, this.equipment, this.equipmentInfo, this.rawJson});

  factory TripPlanningEquipmentDetail.fromJson(Map<String, dynamic> json) {
    return TripPlanningEquipmentDetail(
      id: json['id']?.toString(),
      equipment: json['equipment'] is Map ? TripPlanningEquipmentItem.fromJson(Map<String, dynamic>.from(json['equipment'])) : null,
      equipmentInfo: json['equipmentInfo'] is Map ? TripPlanningEquipmentInfo.fromJson(Map<String, dynamic>.from(json['equipmentInfo'])) : null,
      rawJson: json,
    );
  }
}

class TripPlanningEquipmentItem {
  final String? id;
  final String? itemId;
  final String? nameCode;

  TripPlanningEquipmentItem({this.id, this.itemId, this.nameCode});

  factory TripPlanningEquipmentItem.fromJson(Map<String, dynamic> json) =>
      TripPlanningEquipmentItem(
        id: json['id']?.toString(),
        itemId: json['itemId']?.toString(),
        nameCode: json['nameCode']?.toString(),
      );
}

class TripPlanningEquipmentInfo {
  final String? operatorName;
  final String? operatorContact;
  final String? equipmentSrNo;

  TripPlanningEquipmentInfo({this.operatorName, this.operatorContact, this.equipmentSrNo});

  factory TripPlanningEquipmentInfo.fromJson(Map<String, dynamic> json) =>
      TripPlanningEquipmentInfo(
        operatorName: json['operatorName']?.toString(),
        operatorContact: json['operatorContact']?.toString(),
        equipmentSrNo: json['equipmentSrNo']?.toString(),
      );
}

class TripEvent {
  final String? id;
  final String? eventId;
  final String? subEventId;
  final String? eventName;
  final String? eventDate;
  final Map<String, dynamic>? raw;

  TripEvent({
    this.id,
    this.eventId,
    this.subEventId,
    this.eventName,
    this.eventDate,
    this.raw,
  });

  factory TripEvent.fromJson(Map<String, dynamic> json) {
    String? resolvedName;
    final rawEventName = json['eventName'];
    if (rawEventName is Map) {
      resolvedName = rawEventName['codeValue']?.toString() ?? rawEventName['nameCode']?.toString();
    } else if (rawEventName is String && rawEventName.trim().isNotEmpty) {
      resolvedName = rawEventName.trim();
    }

    if (resolvedName == null || resolvedName.isEmpty) {
      final rawEv = json['event'];
      if (rawEv is Map) {
        final innerName = rawEv['eventName'];
        if (innerName is Map) {
          resolvedName = innerName['codeValue']?.toString() ?? innerName['nameCode']?.toString();
        } else if (innerName is String && innerName.trim().isNotEmpty) {
          resolvedName = innerName.trim();
        }
        resolvedName ??= rawEv['nameCode']?.toString() ?? rawEv['name']?.toString();
      } else if (rawEv is String && rawEv.trim().isNotEmpty) {
        resolvedName = rawEv.trim();
      }
    }

    resolvedName ??= json['nameCode']?.toString();

    return TripEvent(
      id: json['id']?.toString(),
      eventId: json['eventId']?.toString(),
      subEventId: json['subEventId']?.toString(),
      eventName: resolvedName,
      eventDate: json['eventDate']?.toString(),
      raw: json,
    );
  }
}

class RoutePlanningStop {
  final String locationName;
  final String eta;
  final double loadWeight;
  final String loadCNs;
  final double unloadWeight;
  final String unloadCNs;
  final double balanceWeight;
  final bool isBranch;
  final double latitude;
  final double longitude;
  final double distanceKm; // <--- ADD THIS
  final int durationSeconds; // <--- ADD THIS

  RoutePlanningStop({
    required this.locationName,
    required this.eta,
    required this.loadWeight,
    required this.loadCNs,
    required this.unloadWeight,
    required this.unloadCNs,
    required this.balanceWeight,
    required this.isBranch,
    required this.latitude,
    required this.longitude,
    this.distanceKm = 0.0, // <--- ADD THIS
    this.durationSeconds = 0, // <--- ADD THIS
  });
}

int? _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '');
}

double? _toDouble(dynamic v) {
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '');
}

String? parseGcNumber(dynamic value) {
  if (value == null) return null;
  if (value is Map) {
    return value['cnNumber']?.toString() ?? value['gcNumber']?.toString() ?? value.toString();
  }
  final str = value.toString().trim();
  if (str.startsWith('{') && str.endsWith('}')) {
    try {
      final match = RegExp(r'"?cnNumber"?\s*:\s*"?([^",\s}]+)"?').firstMatch(str);
      if (match != null) {
        return match.group(1)?.trim();
      }
      final matchGc = RegExp(r'"?gcNumber"?\s*:\s*"?([^",\s}]+)"?').firstMatch(str);
      if (matchGc != null) {
        return matchGc.group(1)?.trim();
      }
    } catch (_) {}
  }
  return str;
}