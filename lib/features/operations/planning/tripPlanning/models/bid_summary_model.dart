import 'tripPlanningModels.dart';

class BidSummaryModel {
  final BidSummaryTrip? trip;
  final BidSummaryBidSection? handler;
  final BidSummaryBidSection? equipment;
  final BidSummaryBidSection? vehicle;

  const BidSummaryModel({
    this.trip,
    this.handler,
    this.equipment,
    this.vehicle,
  });

  factory BidSummaryModel.fromJson(Map<String, dynamic> json) {
    return BidSummaryModel(
      trip: json['trip'] is Map
          ? BidSummaryTrip.fromJson(Map<String, dynamic>.from(json['trip'] as Map))
          : null,
      vehicle: json['vehicle'] is Map
          ? BidSummaryBidSection.fromJson(
              Map<String, dynamic>.from(json['vehicle'] as Map),
              type: 'VEHICLE',
            )
          : null,
      handler: json['handler'] is Map
          ? BidSummaryBidSection.fromJson(
              Map<String, dynamic>.from(json['handler'] as Map),
              type: 'HANDLER',
            )
          : null,
      equipment: json['equipment'] is Map
          ? BidSummaryBidSection.fromJson(
              Map<String, dynamic>.from(json['equipment'] as Map),
              type: 'EQUIPMENT',
            )
          : null,
    );
  }

  static BidSummaryModel? fromTripPlanningRecord(TripPlanningRecord trip) {
    try {
      BidSummaryBidSection? vehicleSection;
      if (trip.bid is Map) {
        vehicleSection = BidSummaryBidSection.fromJson(
          Map<String, dynamic>.from(trip.bid as Map),
          type: 'VEHICLE',
        );
      }

      BidSummaryBidSection? handlerSection;
      if (trip.tripHandlers.isNotEmpty) {
        final h = trip.tripHandlers.first;
        if (h.rawJson != null) {
          handlerSection = BidSummaryBidSection.fromJson(
            Map<String, dynamic>.from(h.rawJson!),
            type: 'HANDLER',
          );
        }
      }

      BidSummaryBidSection? equipmentSection;
      if (trip.tripEquipments.isNotEmpty) {
        final eq = trip.tripEquipments.first;
        if (eq.rawJson != null) {
          equipmentSection = BidSummaryBidSection.fromJson(
            Map<String, dynamic>.from(eq.rawJson!),
            type: 'EQUIPMENT',
          );
        }
      }

      final tripSummary = BidSummaryTrip(
        tripNumber: trip.tripNumber,
        source: trip.source,
        destination: trip.destination,
        routeName: trip.routeName,
        routeKm: trip.routeKm,
        vehicleType: trip.vehicleType?.vehicleType,
        startDate: trip.startDate ?? trip.tripPlanStartDate,
        totalWeight: trip.totalWeight,
        totalVolume: trip.totalVolume,
        status: trip.status?.codeValue,
      );

      return BidSummaryModel(
        trip: tripSummary,
        vehicle: vehicleSection,
        handler: handlerSection,
        equipment: equipmentSection,
      );
    } catch (e) {
      return null;
    }
  }

  static String? _s(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty || s.toLowerCase() == 'null' ? null : s;
  }

  static num? _toNum(dynamic v) {
    if (v == null) return null;
    if (v is num) return v;
    return num.tryParse(v.toString().trim());
  }

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return num.tryParse(v.toString().trim())?.toInt();
  }
}

class BidSummaryTrip {
  final String? tripNumber;
  final String? startDate;
  final String? endDate;
  final String? mode;
  final String? source;
  final String? via;
  final String? destination;
  final String? routeName;
  final num? routeKm;
  final String? vehicleType;
  final num? vehicleCapacity;
  final String? vehicleCapacityUom;
  final num? totalVolume;
  final num? totalWeight;
  final String? legBehavior;
  final String? status;
  final String? createdBy;
  final String? createdAt;
  final String? allocatedBy;
  final String? allocatedAt;

  const BidSummaryTrip({
    this.tripNumber,
    this.startDate,
    this.endDate,
    this.mode,
    this.source,
    this.via,
    this.destination,
    this.routeName,
    this.routeKm,
    this.vehicleType,
    this.vehicleCapacity,
    this.vehicleCapacityUom,
    this.totalVolume,
    this.totalWeight,
    this.legBehavior,
    this.status,
    this.createdBy,
    this.createdAt,
    this.allocatedBy,
    this.allocatedAt,
  });

  factory BidSummaryTrip.fromJson(Map<String, dynamic> json) {
    return BidSummaryTrip(
      tripNumber: BidSummaryModel._s(json['tripNumber']),
      startDate: BidSummaryModel._s(json['startDate']),
      endDate: BidSummaryModel._s(json['endDate']),
      mode: BidSummaryModel._s(json['mode']),
      source: BidSummaryModel._s(json['source']),
      via: BidSummaryModel._s(json['via']),
      destination: BidSummaryModel._s(json['destination']),
      routeName: BidSummaryModel._s(json['routeName']),
      routeKm: BidSummaryModel._toNum(json['routeKm']),
      vehicleType: BidSummaryModel._s(json['vehicleType']),
      vehicleCapacity: BidSummaryModel._toNum(json['vehicleCapacity']),
      vehicleCapacityUom: BidSummaryModel._s(json['vehicleCapacityUom']),
      totalVolume: BidSummaryModel._toNum(json['totalVolume']),
      totalWeight: BidSummaryModel._toNum(json['totalWeight']),
      legBehavior: BidSummaryModel._s(json['legBehavior']),
      status: BidSummaryModel._s(json['status']),
      createdBy: BidSummaryModel._s(json['createdBy']),
      createdAt: BidSummaryModel._s(json['createdAt']),
      allocatedBy: BidSummaryModel._s(json['allocatedBy']),
      allocatedAt: BidSummaryModel._s(json['allocatedAt']),
    );
  }
}

class BidSummaryBidSection {
  final String type;
  final String? headerId;
  final String? ownershipType;
  final String? vendorId;
  final String? vendorName;
  final String? bidId;
  final String? bidNumber;
  final num? askingPrice;
  final String? lastResponseDate;
  final List<BidSummaryDetail> details;
  final String? selectedBidSupplierId;
  final String? selectedVendorId;
  final String? selectedVendorName;

  bool get isConfirmed {
    if (type == 'VEHICLE') {
      return (selectedBidSupplierId != null && selectedBidSupplierId!.isNotEmpty) ||
          (details.isNotEmpty &&
              details.first.selectedBidSupplierId != null &&
              details.first.selectedBidSupplierId!.isNotEmpty);
    }
    return details.any((d) => d.isConfirmed);
  }

  const BidSummaryBidSection({
    required this.type,
    this.headerId,
    this.ownershipType,
    this.vendorId,
    this.vendorName,
    this.bidId,
    this.bidNumber,
    this.askingPrice,
    this.lastResponseDate,
    this.details = const [],
    this.selectedBidSupplierId,
    this.selectedVendorId,
    this.selectedVendorName,
  });

  factory BidSummaryBidSection.fromJson(
    Map<String, dynamic> json, {
    required String type,
  }) {
    final bidMap = json['bid'] is Map ? json['bid'] as Map : null;

    final bidNum = BidSummaryModel._s(json['bidNumber'] ?? bidMap?['bidNumber']);
    final bidIdVal = BidSummaryModel._s(json['bidId'] ?? bidMap?['id'] ?? bidMap?['bidId']);
    final askPrice = BidSummaryModel._toNum(json['askingPrice'] ?? bidMap?['askingPrice']);
    final deadline = BidSummaryModel._s(json['lastResponseDate'] ?? bidMap?['lastResponseDate']);
    final ownerType = BidSummaryModel._s(json['ownershipType'] ?? bidMap?['ownershipType']);

    // Direct suppliers on section (used in vehicle bids and section-level responses)
    final directSuppliers = json['suppliers'] is List
        ? (json['suppliers'] as List)
            .whereType<Map>()
            .map((e) => BidSummarySupplier.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <BidSummarySupplier>[];

    final sectionSuppliers = bidMap?['bidSuppliers'] is List
        ? (bidMap!['bidSuppliers'] as List)
            .whereType<Map>()
            .map((e) => BidSummarySupplier.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <BidSummarySupplier>[];

    List<BidSummaryDetail> detailsList = json['details'] is List
        ? (json['details'] as List)
            .whereType<Map>()
            .map((e) {
              final detailMap = Map<String, dynamic>.from(e);
              final detail = BidSummaryDetail.fromJson(detailMap);

              // Extract any detail-level handlerInfo
              List<BidSummaryEmployeeInfo> localHandlers = [];
              if (detailMap['handlerInfo'] is List) {
                localHandlers = (detailMap['handlerInfo'] as List)
                    .whereType<Map>()
                    .map((h) => BidSummaryEmployeeInfo.fromJson(Map<String, dynamic>.from(h)))
                    .toList();
              } else if (detailMap['handlerInfo'] is Map) {
                localHandlers = [
                  BidSummaryEmployeeInfo.fromJson(
                    Map<String, dynamic>.from(detailMap['handlerInfo'] as Map),
                  )
                ];
              }

              // Extract any detail-level equipmentInfo
              List<BidSummaryEqInfo> localEquipments = [];
              if (detailMap['equipmentInfo'] is List) {
                localEquipments = (detailMap['equipmentInfo'] as List)
                    .whereType<Map>()
                    .map((eq) => BidSummaryEqInfo.fromJson(Map<String, dynamic>.from(eq)))
                    .toList();
              } else if (detailMap['equipmentInfo'] is Map) {
                localEquipments = [
                  BidSummaryEqInfo.fromJson(
                    Map<String, dynamic>.from(detailMap['equipmentInfo'] as Map),
                  )
                ];
              }

              List<BidSummarySupplier> suppliersList = detail.suppliers;
              if (suppliersList.isEmpty && directSuppliers.isNotEmpty) {
                suppliersList = directSuppliers;
              } else if (suppliersList.isEmpty && sectionSuppliers.isNotEmpty) {
                suppliersList = sectionSuppliers;
              }

              // Attach local handlers / equipment to suppliers if supplier list was empty
              suppliersList = suppliersList.map((s) {
                final hList = s.handlerInfo.isNotEmpty ? s.handlerInfo : localHandlers;
                final eqList = s.equipmentInfo.isNotEmpty ? s.equipmentInfo : localEquipments;
                return s.copyWith(handlerInfo: hList, equipmentInfo: eqList);
              }).toList();

              return detail.copyWith(suppliers: suppliersList);
            })
            .toList()
        : <BidSummaryDetail>[];

    // If detailsList is empty (e.g. VEHICLE), create a single detail row from direct/section suppliers
    if (detailsList.isEmpty && (directSuppliers.isNotEmpty || sectionSuppliers.isNotEmpty || type == 'VEHICLE')) {
      final suppList = directSuppliers.isNotEmpty ? directSuppliers : sectionSuppliers;
      detailsList = [
        BidSummaryDetail(
          detailId: bidIdVal,
          askingPrice: askPrice,
          timeFrom: BidSummaryModel._s(json['timeFrom']),
          timeTo: BidSummaryModel._s(json['timeTo']),
          suppliers: suppList,
          selectedBidSupplierId: BidSummaryModel._s(json['selectedBidSupplierId']),
          selectedVendorName: BidSummaryModel._s(
            json['selectedVendorName'] ??
                json['selectedVendor']?['name'] ??
                json['vendorName'] ??
                json['vendor']?['nameCode'],
          ),
        ),
      ];
    }

    return BidSummaryBidSection(
      type: type,
      headerId: BidSummaryModel._s(json['headerId'] ?? json['id']),
      ownershipType: ownerType,
      vendorId: BidSummaryModel._s(json['vendorId'] ?? json['vendor']?['id']),
      vendorName: BidSummaryModel._s(
        json['vendorName'] ?? json['vendor']?['nameCode'] ?? json['vendor']?['name'],
      ),
      bidId: bidIdVal,
      bidNumber: bidNum,
      askingPrice: askPrice,
      lastResponseDate: deadline,
      details: detailsList,
      selectedBidSupplierId: BidSummaryModel._s(json['selectedBidSupplierId']),
      selectedVendorId: BidSummaryModel._s(json['selectedVendorId'] ?? json['selectedVendor']?['id']),
      selectedVendorName: BidSummaryModel._s(
        json['selectedVendorName'] ??
            json['selectedVendor']?['name'] ??
            json['vendorName'] ??
            json['vendor']?['nameCode'],
      ),
    );
  }
}

class BidSummaryDetail {
  final String? detailId;
  final String? location;
  final String? timeFrom;
  final String? timeTo;
  final num? askingPrice;

  // Handler fields
  final int? handlerCount;
  final String? roleName;
  final String? roleCode;

  // Equipment fields
  final int? quantity;
  final String? equipmentId;
  final String? equipmentName;
  final String? equipmentCode;

  final String? selectedVendorId;
  final String? selectedVendorName;
  final String? selectedBidSupplierId;

  bool get isConfirmed =>
      selectedBidSupplierId != null && selectedBidSupplierId!.isNotEmpty;

  final List<BidSummarySupplier> suppliers;

  const BidSummaryDetail({
    this.detailId,
    this.location,
    this.timeFrom,
    this.timeTo,
    this.askingPrice,
    this.handlerCount,
    this.roleName,
    this.roleCode,
    this.quantity,
    this.equipmentId,
    this.equipmentName,
    this.equipmentCode,
    this.selectedVendorId,
    this.selectedVendorName,
    this.selectedBidSupplierId,
    this.suppliers = const [],
  });

  BidSummaryDetail copyWith({
    List<BidSummarySupplier>? suppliers,
  }) {
    return BidSummaryDetail(
      detailId: detailId,
      location: location,
      timeFrom: timeFrom,
      timeTo: timeTo,
      askingPrice: askingPrice,
      handlerCount: handlerCount,
      roleName: roleName,
      roleCode: roleCode,
      quantity: quantity,
      equipmentId: equipmentId,
      equipmentName: equipmentName,
      equipmentCode: equipmentCode,
      selectedVendorId: selectedVendorId,
      selectedVendorName: selectedVendorName,
      selectedBidSupplierId: selectedBidSupplierId,
      suppliers: suppliers ?? this.suppliers,
    );
  }

  factory BidSummaryDetail.fromJson(Map<String, dynamic> json) {
    // Role parsing
    final roleMap = json['role'] is Map ? json['role'] as Map : null;
    final rName = BidSummaryModel._s(json['roleName'] ?? roleMap?['roleName']);
    final rCode = BidSummaryModel._s(json['roleCode'] ?? roleMap?['roleCode'] ?? roleMap?['code']);

    // Equipment parsing
    final eqMap = json['equipment'] is Map ? json['equipment'] as Map : null;
    final eqName = BidSummaryModel._s(json['equipmentName'] ?? eqMap?['nameCode'] ?? eqMap?['name']);
    final eqCode = BidSummaryModel._s(json['equipmentCode'] ?? eqMap?['code'] ?? eqMap?['itemId']);

    return BidSummaryDetail(
      detailId: BidSummaryModel._s(
        json['detailId'] ??
            json['id'] ??
            json['tripEquipmentDetailId'] ??
            json['tripHandlerDetailId'],
      ),
      location: BidSummaryModel._s(json['location']),
      timeFrom: BidSummaryModel._s(json['timeFrom']),
      timeTo: BidSummaryModel._s(json['timeTo']),
      askingPrice: BidSummaryModel._toNum(json['askingPrice']),
      handlerCount: BidSummaryModel._toInt(json['handlerCount']),
      roleName: rName,
      roleCode: rCode,
      quantity: BidSummaryModel._toInt(json['quantity']),
      equipmentId: BidSummaryModel._s(json['equipmentId'] ?? eqMap?['id']),
      equipmentName: eqName,
      equipmentCode: eqCode,
      selectedVendorId: BidSummaryModel._s(json['selectedVendorId']),
      selectedVendorName: BidSummaryModel._s(
        json['selectedVendorName'] ??
            json['selectedVendor']?['name'] ??
            json['vendorName'],
      ),
      selectedBidSupplierId: BidSummaryModel._s(json['selectedBidSupplierId']),
      suppliers: json['suppliers'] is List
          ? (json['suppliers'] as List)
              .whereType<Map>()
              .map((e) => BidSummarySupplier.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
    );
  }
}

class BidSummarySupplier {
  final String? bidSupplierId;
  final String? vendorId;
  final String? vendorName;
  final String? contactPersonName;
  final String? bidSupplierName;
  final bool interested;
  final String? bidStatus;
  final String? remark;
  final bool isSelected;
  final BidSummarySupplierResponse? response;
  final List<BidSummaryEmployeeInfo> handlerInfo;
  final List<BidSummaryEqInfo> equipmentInfo;
  final BidSummaryVehicleInfo? vehicleInfo;

  const BidSummarySupplier({
    this.bidSupplierId,
    this.vendorId,
    this.vendorName,
    this.contactPersonName,
    this.bidSupplierName,
    this.interested = false,
    this.bidStatus,
    this.remark,
    this.isSelected = false,
    this.response,
    this.handlerInfo = const [],
    this.equipmentInfo = const [],
    this.vehicleInfo,
  });

  BidSummarySupplier copyWith({
    String? bidSupplierId,
    String? vendorId,
    String? vendorName,
    String? contactPersonName,
    String? bidSupplierName,
    bool? interested,
    String? bidStatus,
    String? remark,
    bool? isSelected,
    BidSummarySupplierResponse? response,
    List<BidSummaryEmployeeInfo>? handlerInfo,
    List<BidSummaryEqInfo>? equipmentInfo,
    BidSummaryVehicleInfo? vehicleInfo,
  }) {
    return BidSummarySupplier(
      bidSupplierId: bidSupplierId ?? this.bidSupplierId,
      vendorId: vendorId ?? this.vendorId,
      vendorName: vendorName ?? this.vendorName,
      contactPersonName: contactPersonName ?? this.contactPersonName,
      bidSupplierName: bidSupplierName ?? this.bidSupplierName,
      interested: interested ?? this.interested,
      bidStatus: bidStatus ?? this.bidStatus,
      remark: remark ?? this.remark,
      isSelected: isSelected ?? this.isSelected,
      response: response ?? this.response,
      handlerInfo: handlerInfo ?? this.handlerInfo,
      equipmentInfo: equipmentInfo ?? this.equipmentInfo,
      vehicleInfo: vehicleInfo ?? this.vehicleInfo,
    );
  }

  factory BidSummarySupplier.fromJson(Map<String, dynamic> json) {
    final vendorMap = json['vendor'] is Map ? json['vendor'] as Map : null;
    final vName = BidSummaryModel._s(
      json['vendorName'] ?? vendorMap?['nameCode'] ?? vendorMap?['name'],
    );
    final vId = BidSummaryModel._s(json['vendorId'] ?? vendorMap?['id']);

    final responsesList = json['bidSupplierResponses'] is List
        ? json['bidSupplierResponses'] as List
        : null;
    final responseMap = json['response'] is Map
        ? json['response'] as Map
        : (responsesList != null && responsesList.isNotEmpty && responsesList.first is Map
            ? responsesList.first as Map
            : null);

    final vInfoMap = json['vehicleInfo'] is Map ? json['vehicleInfo'] as Map : null;

    return BidSummarySupplier(
      bidSupplierId: BidSummaryModel._s(json['bidSupplierId'] ?? json['id']),
      vendorId: vId,
      vendorName: vName,
      contactPersonName: BidSummaryModel._s(json['contactPersonName']),
      bidSupplierName: BidSummaryModel._s(json['bidSupplierName']),
      interested: json['interested'] == true ||
          json['interested']?.toString().toLowerCase() == 'true',
      bidStatus: BidSummaryModel._s(json['bidStatus'] ?? json['status']),
      remark: BidSummaryModel._s(json['remark'] ?? json['remarks']),
      isSelected: json['isSelected'] == true ||
          json['isSelected']?.toString().toLowerCase() == 'true',
      response: responseMap != null
          ? BidSummarySupplierResponse.fromJson(
              Map<String, dynamic>.from(responseMap),
            )
          : null,
      vehicleInfo: vInfoMap != null
          ? BidSummaryVehicleInfo.fromJson(Map<String, dynamic>.from(vInfoMap))
          : null,
      handlerInfo: json['handlerInfo'] is List
          ? (json['handlerInfo'] as List)
              .whereType<Map>()
              .map((e) => BidSummaryEmployeeInfo.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      equipmentInfo: json['equipmentInfo'] is List
          ? (json['equipmentInfo'] as List)
              .whereType<Map>()
              .map((e) => BidSummaryEqInfo.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
    );
  }
}

class BidSummarySupplierResponse {
  final String? id;
  final num? price;
  final String? remarks;
  final String? ranking;
  final int? scoreRanking;
  final String? responseDate;

  const BidSummarySupplierResponse({
    this.id,
    this.price,
    this.remarks,
    this.ranking,
    this.scoreRanking,
    this.responseDate,
  });

  factory BidSummarySupplierResponse.fromJson(Map<String, dynamic> json) {
    return BidSummarySupplierResponse(
      id: BidSummaryModel._s(json['id']),
      price: BidSummaryModel._toNum(json['price']),
      remarks: BidSummaryModel._s(json['remarks'] ?? json['remark']),
      ranking: BidSummaryModel._s(json['ranking']),
      scoreRanking: BidSummaryModel._toInt(json['scoreRanking']),
      responseDate: BidSummaryModel._s(json['responseDate'] ?? json['createdAt']),
    );
  }
}

class BidSummaryVehicleInfo {
  final String? id;
  final String? driverName;
  final String? driverContact;
  final String? driverCode;
  final String? vehicleNumber;

  const BidSummaryVehicleInfo({
    this.id,
    this.driverName,
    this.driverContact,
    this.driverCode,
    this.vehicleNumber,
  });

  factory BidSummaryVehicleInfo.fromJson(Map<String, dynamic> json) {
    return BidSummaryVehicleInfo(
      id: BidSummaryModel._s(json['id']),
      driverName: BidSummaryModel._s(json['driverName']),
      driverContact: BidSummaryModel._s(json['driverContact']),
      driverCode: BidSummaryModel._s(json['driverCode']),
      vehicleNumber: BidSummaryModel._s(json['vehicleNumber']),
    );
  }

  String get displayText => [
        if (vehicleNumber != null && vehicleNumber!.isNotEmpty) vehicleNumber,
        if (driverName != null && driverName!.isNotEmpty)
          '$driverName${driverCode != null && driverCode!.isNotEmpty ? ' ($driverCode)' : ''}',
        driverContact,
      ].whereType<String>().join(' · ');
}

class BidSummaryEmployeeInfo {
  final String? id;
  final String? employeeName;
  final String? employeeContact;
  final String? empCode;

  const BidSummaryEmployeeInfo({
    this.id,
    this.employeeName,
    this.employeeContact,
    this.empCode,
  });

  factory BidSummaryEmployeeInfo.fromJson(Map<String, dynamic> json) {
    return BidSummaryEmployeeInfo(
      id: BidSummaryModel._s(json['id']),
      employeeName: BidSummaryModel._s(json['employeeName'] ?? json['name']),
      employeeContact: BidSummaryModel._s(json['employeeContact'] ?? json['mobile']),
      empCode: BidSummaryModel._s(json['empCode']),
    );
  }

  String get displayText => [
        employeeName,
        employeeContact,
        if (empCode != null && empCode!.isNotEmpty) '($empCode)',
      ].whereType<String>().join(' · ');
}

class BidSummaryEqInfo {
  final String? id;
  final String? equipmentSrNo;
  final String? operatorName;
  final String? operatorContact;
  final String? vehicleNumber;

  const BidSummaryEqInfo({
    this.id,
    this.equipmentSrNo,
    this.operatorName,
    this.operatorContact,
    this.vehicleNumber,
  });

  factory BidSummaryEqInfo.fromJson(Map<String, dynamic> json) {
    return BidSummaryEqInfo(
      id: BidSummaryModel._s(json['id']),
      equipmentSrNo: BidSummaryModel._s(json['equipmentSrNo'] ?? json['srNo']),
      operatorName: BidSummaryModel._s(json['operatorName']),
      operatorContact: BidSummaryModel._s(json['operatorContact']),
      vehicleNumber: BidSummaryModel._s(json['vehicleNumber']),
    );
  }

  String get displayText => [
        if (vehicleNumber != null && vehicleNumber!.isNotEmpty) vehicleNumber,
        if (equipmentSrNo != null && equipmentSrNo!.isNotEmpty) 'SR: $equipmentSrNo',
        operatorName,
        operatorContact,
      ].whereType<String>().join(' · ');
}
