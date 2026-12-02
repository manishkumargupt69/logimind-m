class BidDetailModel {
  final String bidId;
  final String bidNumber;
  final String bidType;
  final num? askingPrice;
  final String? remark;
  final String? lastResponseDate;
  final String? tripNumber;
  final String? source;
  final String? destination;
  final String? startDate;
  final String? endDate;
  final String? tripStatus;
  final String? driverName;
  final String? driverContact;
  final String? driverCode;
  final String? vehicleNumber;
  final String? via;
  final String? mode;
  final String? legBehavior;
  final String? vehicleType;
  final String? totalWeight;
  final String? totalVolume;
  // RFQ fields
  final String? rfqNumber;
  final String? rfqDate;
  final String? rfqStatus;
  final String? department;
  final String? deliveryLocation;
  final String? contactName;
  final String? contactEmail;
  final String? contactPhone;

  final BidDetailSupplier? supplier;
  final List<BidDetailItem> details;

  const BidDetailModel({
    required this.bidId,
    required this.bidNumber,
    required this.bidType,
    this.askingPrice,
    this.remark,
    this.lastResponseDate,
    this.tripNumber,
    this.source,
    this.destination,
    this.startDate,
    this.endDate,
    this.tripStatus,
    this.driverName,
    this.driverContact,
    this.driverCode,
    this.vehicleNumber,
    this.via,
    this.mode,
    this.legBehavior,
    this.vehicleType,
    this.totalWeight,
    this.totalVolume,

    this.rfqNumber,
    this.rfqDate,
    this.rfqStatus,
    this.department,
    this.deliveryLocation,
    this.contactName,
    this.contactEmail,
    this.contactPhone,
    this.supplier,
    this.details = const [],
  });

  factory BidDetailModel.fromJson(Map<String, dynamic> json) {
    return BidDetailModel(
      bidId: _s(json['bidId']) ?? '',
      bidNumber: _s(json['bidNumber']) ?? '',
      bidType: _s(json['bidType']) ?? '',
      askingPrice: json['askingPrice'] is num
          ? json['askingPrice'] as num
          : num.tryParse(json['askingPrice']?.toString() ?? ''),
      remark: _s(json['remark']),
      lastResponseDate: _s(json['lastResponseDate']),
      tripNumber: _s(json['tripNumber']),
      source: _s(json['source']),
      destination: _s(json['destination']),
      startDate: _s(json['startDate']),
      endDate: _s(json['endDate']),
      tripStatus: _s(json['tripStatus']),
      driverName: _s(json['driverName']),
      driverContact: _s(json['driverContact']),
      driverCode: _s(json['driverCode']),
      vehicleNumber: _s(json['vehicleNumber']),
      via: _s(json['via']),
      mode: _s(json['mode']),
      legBehavior: _s(json['legBehavior']),
      vehicleType: _s(json['vehicleType']),
      totalWeight: _s(json['totalWeight']),
      totalVolume: _s(json['totalVolume']),
      rfqNumber: _s(json['rfqNumber']),
      rfqDate: _s(json['rfqDate']),
      rfqStatus: _s(json['rfqStatus']),
      department: _s(json['department']),
      deliveryLocation: _s(json['deliveryLocation']),
      contactName: _s(json['contactName']),
      contactEmail: _s(json['contactEmail']),
      contactPhone: _s(json['contactPhone']),
      supplier: json['supplier'] is Map
          ? BidDetailSupplier.fromJson(
              Map<String, dynamic>.from(json['supplier'] as Map),
            )
          : null,
      details: (json['details'] ?? json['items']) is List
          ? ((json['details'] ?? json['items']) as List)
                .whereType<Map>()
                .map(
                  (e) => BidDetailItem.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
    );
  }

  static String? _s(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty || s.toLowerCase() == 'null' ? null : s;
  }
}

// ── Supplier ──────────────────────────────────────────────────────────────────

class BidDetailSupplier {
  final String? bidSupplierId;
  final bool interested;
  final String? remark;
  final String? bidStatus;
  final BidDetailResponse? response;
  final num? price;
  final BidDetailVehicleInfo? myVehicleInfo;

  const BidDetailSupplier({
    this.bidSupplierId,
    this.interested = false,
    this.remark,
    this.bidStatus,
    this.response,
    this.price,
    this.myVehicleInfo,
  });

  factory BidDetailSupplier.fromJson(Map<String, dynamic> json) {
    return BidDetailSupplier(
      bidSupplierId: BidDetailModel._s(json['bidSupplierId']),
      interested: json['interested'] as bool? ?? false,
      remark: BidDetailModel._s(json['remark']),
      bidStatus: BidDetailModel._s(json['bidStatus']),
      response: json['response'] is Map
          ? BidDetailResponse.fromJson(
              Map<String, dynamic>.from(json['response'] as Map),
            )
          : null,
      price: json['price'] is num
          ? json['price'] as num
          : num.tryParse(json['price']?.toString() ?? ''),
      myVehicleInfo: json['myVehicleInfo'] is Map
          ? BidDetailVehicleInfo.fromJson(
              Map<String, dynamic>.from(json['myVehicleInfo'] as Map),
            )
          : null,
    );
  }
}

// ── Supplier response ─────────────────────────────────────────────────────────

class BidDetailResponse {
  final String? id;
  final num? price;
  final String? remarks;
  final String? ranking;
  final int? scoreRanking;
  final String? responseDate;
  final String? tripHandlerDetailId;
  final String? tripEquipmentDetailId;
  final String? itemId;

  const BidDetailResponse({
    this.id,
    this.price,
    this.remarks,
    this.ranking,
    this.scoreRanking,
    this.responseDate,
    this.tripHandlerDetailId,
    this.tripEquipmentDetailId,
    this.itemId,
  });

  factory BidDetailResponse.fromJson(Map<String, dynamic> json) {
    return BidDetailResponse(
      id: BidDetailModel._s(json['id']),
      price: json['price'] is num
          ? json['price'] as num
          : num.tryParse(json['price']?.toString() ?? ''),
      remarks: BidDetailModel._s(json['remarks']),
      ranking: BidDetailModel._s(json['ranking']),
      scoreRanking: int.tryParse(json['scoreRanking']?.toString() ?? ''),
      responseDate: BidDetailModel._s(json['responseDate']),
      tripHandlerDetailId: BidDetailModel._s(json['tripHandlerDetailId']),
      tripEquipmentDetailId: BidDetailModel._s(json['tripEquipmentDetailId']),
      itemId: BidDetailModel._s(json['itemId']),
    );
  }
}

// ── Vehicle info ──────────────────────────────────────────────────────────────

class BidDetailVehicleInfo {
  final String? driverName;
  final String? driverContact;
  final String? driverCode;
  final String? vehicleNumber;

  const BidDetailVehicleInfo({
    this.driverName,
    this.driverContact,
    this.driverCode,
    this.vehicleNumber,
  });

  factory BidDetailVehicleInfo.fromJson(Map<String, dynamic> json) {
    return BidDetailVehicleInfo(
      driverName: BidDetailModel._s(json['driverName']),
      driverContact: BidDetailModel._s(json['driverContact']),
      driverCode: BidDetailModel._s(json['driverCode']),
      vehicleNumber: BidDetailModel._s(json['vehicleNumber']),
    );
  }

  bool get hasAnyData =>
      driverName != null ||
      driverContact != null ||
      driverCode != null ||
      vehicleNumber != null;
}

// ── Detail item (HANDLER or EQUIPMENT row) ────────────────────────────────────

class BidDetailItem {
  final String? detailId;
  final String? location;
  final String? timeFrom;
  final String? timeTo;
  final num? askingPrice;
  final BidDetailResponse? response;

  // HANDLER fields
  final int? handlerCount;
  final String? roleId;
  final String? roleName;
  final String? roleCode;
  final bool? isSelected;
  final List<HandlerPersonInfo> handlerInfo;

  // EQUIPMENT fields
  final String? equipmentId;
  final String? equipmentName;
  final String? equipmentCode;
  final int? quantity;
  final List<EquipmentInfo> equipmentInfo;

  // GOODS_AND_SERVICES fields
  final String? rfqItemId;
  final String? itemId;
  final String? itemName;
  final String? itemDescription;
  final String? uom;
  final String? specifications;
  final String? expectedDeliveryDate;

  const BidDetailItem({
    this.detailId,
    this.location,
    this.timeFrom,
    this.timeTo,
    this.askingPrice,
    this.response,
    this.handlerCount,
    this.roleId,
    this.roleName,
    this.roleCode,
    this.isSelected,
    this.handlerInfo = const [],
    this.equipmentId,
    this.equipmentName,
    this.equipmentCode,
    this.quantity,
    this.equipmentInfo = const [],
    this.rfqItemId,
    this.itemId,
    this.itemName,
    this.itemDescription,
    this.uom,
    this.specifications,
    this.expectedDeliveryDate,
  });

  factory BidDetailItem.fromJson(Map<String, dynamic> json) {
    return BidDetailItem(
      detailId: BidDetailModel._s(json['detailId']),
      location: BidDetailModel._s(json['location']),
      timeFrom: BidDetailModel._s(json['timeFrom']),
      timeTo: BidDetailModel._s(json['timeTo']),
      askingPrice: json['askingPrice'] is num
          ? json['askingPrice'] as num
          : num.tryParse(json['askingPrice']?.toString() ?? ''),
      response: json['response'] is Map
          ? BidDetailResponse.fromJson(
              Map<String, dynamic>.from(json['response'] as Map),
            )
          : null,
      // HANDLER
      handlerCount: int.tryParse(json['handlerCount']?.toString() ?? ''),
      roleId: BidDetailModel._s(json['roleId']),
      roleName: BidDetailModel._s(json['roleName']),
      roleCode: BidDetailModel._s(json['roleCode']),
      isSelected: json['isSelected'] as bool?,
      handlerInfo: json['handlerInfo'] is List
          ? (json['handlerInfo'] as List)
                .whereType<Map>()
                .map(
                  (e) =>
                      HandlerPersonInfo.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
      // EQUIPMENT
      equipmentId: BidDetailModel._s(json['equipmentId']),
      equipmentName: BidDetailModel._s(json['equipmentName']),
      equipmentCode: BidDetailModel._s(json['equipmentCode']),
      quantity: int.tryParse(json['quantity']?.toString() ?? ''),
      equipmentInfo: json['equipmentInfo'] is List
          ? (json['equipmentInfo'] as List)
                .whereType<Map>()
                .map(
                  (e) => EquipmentInfo.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
      // GOODS_AND_SERVICES
      rfqItemId: BidDetailModel._s(json['rfqItemId']),
      itemId: BidDetailModel._s(json['itemId']),
      itemName: BidDetailModel._s(json['itemName']),
      itemDescription: BidDetailModel._s(json['itemDescription']),
      uom: BidDetailModel._s(json['uom']),
      specifications: BidDetailModel._s(json['specifications']),
      expectedDeliveryDate: BidDetailModel._s(json['expectedDeliveryDate']),
    );
  }
}

// ── Handler person ────────────────────────────────────────────────────────────

class HandlerPersonInfo {
  final String? handlerName;
  final String? mobileNumber;
  final String? empCode;

  const HandlerPersonInfo({this.handlerName, this.mobileNumber, this.empCode});

  factory HandlerPersonInfo.fromJson(Map<String, dynamic> json) {
    return HandlerPersonInfo(
      handlerName: BidDetailModel._s(json['handlerName']),
      mobileNumber: BidDetailModel._s(json['mobileNumber']),
      empCode: BidDetailModel._s(json['empCode']),
    );
  }

  String get displayText => [
    handlerName,
    mobileNumber,
    if (empCode != null) '($empCode)',
  ].whereType<String>().join(' · ');
}

// ── Equipment info ────────────────────────────────────────────────────────────

class EquipmentInfo {
  final String? equipmentSrNo;
  final String? operatorName;
  final String? operatorContact;

  const EquipmentInfo({
    this.equipmentSrNo,
    this.operatorName,
    this.operatorContact,
  });

  factory EquipmentInfo.fromJson(Map<String, dynamic> json) {
    return EquipmentInfo(
      equipmentSrNo: BidDetailModel._s(json['equipmentSrNo']),
      operatorName: BidDetailModel._s(json['operatorName']),
      operatorContact: BidDetailModel._s(json['operatorContact']),
    );
  }

  String get displayText => [
    if (equipmentSrNo != null) 'SR: $equipmentSrNo',
    operatorName,
    operatorContact,
  ].whereType<String>().join(' · ');
}
