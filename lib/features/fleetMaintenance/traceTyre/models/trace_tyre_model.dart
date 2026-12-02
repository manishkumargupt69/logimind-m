double? _parseDouble(dynamic val) {
  if (val == null) return null;
  if (val is num) return val.toDouble();
  if (val is String) return double.tryParse(val);
  return null;
}

class TraceTyreDetailModel {
  final String id;
  final String? tyreNumber;
  final String? make;
  final String? model;
  final String? size;
  final double? totalKms;
  final double? currentKms;
  final double? currentDepth;
  final double? psi;
  final double? initialKm;
  final String? initialKmDate;
  final String? purchaseDate;
  final String? purchaseBillNo;
  final double? purchaseCost;
  final double? currentCost;
  final String? wheelPositionDate;
  final bool stepney;
  final double? life;
  final String? remarks;
  final String? createdAt;

  // Relationships
  final String? tyreTypeName;
  final String? stockStatusName;
  final String? inventoryStatusName;
  final String? vendorName;
  final String? currentLocationName;
  final String? currentStoreName;
  final String? wheelPositionName;

  // Arrays
  final List<TyreHistory> histories;
  final List<StatusHistory> statusHistories;
  final List<ScrapDetail> scrap;
  final List<RemouldDetail> remoulds;
  final List<ClaimDetail> claims;
  final List<StockTransferDetail> stockTransfers;

  TraceTyreDetailModel({
    required this.id,
    this.tyreNumber,
    this.make,
    this.model,
    this.size,
    this.totalKms,
    this.currentKms,
    this.currentDepth,
    this.psi,
    this.initialKm,
    this.initialKmDate,
    this.purchaseDate,
    this.purchaseBillNo,
    this.purchaseCost,
    this.currentCost,
    this.wheelPositionDate,
    this.stepney = false,
    this.life,
    this.remarks,
    this.createdAt,
    this.tyreTypeName,
    this.stockStatusName,
    this.inventoryStatusName,
    this.vendorName,
    this.currentLocationName,
    this.currentStoreName,
    this.wheelPositionName,
    this.histories = const [],
    this.statusHistories = const [],
    this.scrap = const [],
    this.remoulds = const [],
    this.claims = const [],
    this.stockTransfers = const [],
  });

  factory TraceTyreDetailModel.fromJson(Map<String, dynamic> json) {
    return TraceTyreDetailModel(
      id: json['id']?.toString() ?? '',
      tyreNumber: json['tyreNumber']?.toString(),
      make: json['make']?.toString(),
      model: json['model']?.toString(),
      size: json['size']?.toString(),
      totalKms: _parseDouble(json['totalKms']),
      currentKms: _parseDouble(json['currentKms']),
      currentDepth: _parseDouble(json['currentDepth']),
      psi: _parseDouble(json['psi']),
      initialKm: _parseDouble(json['initialKm']),
      initialKmDate: json['initialKmDate']?.toString(),
      purchaseDate: json['purchaseDate']?.toString(),
      purchaseBillNo: json['purchaseBillNo']?.toString(),
      purchaseCost: _parseDouble(json['purchaseCost']),
      currentCost: _parseDouble(json['currentCost']),
      wheelPositionDate: json['wheelPositionDate']?.toString(),
      stepney: json['stepney'] ?? false,
      life: _parseDouble(json['life']),
      remarks: json['remarks']?.toString(),
      createdAt: json['createdAt']?.toString(),

      tyreTypeName: json['tyreType']?['codeValue']?.toString(),
      stockStatusName: json['stockStatus']?['nameCode']?.toString(),
      inventoryStatusName: json['inventoryStatus']?['nameCode']?.toString(),
      vendorName: json['vendor']?['nameCode']?.toString(),
      currentLocationName: json['currentLocation']?['nameCode']?.toString(),
      currentStoreName: json['currentStore']?['storeName']?.toString(),
      wheelPositionName: json['wheelPosition']?['codeValue']?.toString(),

      histories: (json['histories'] as List? ?? []).map((i) => TyreHistory.fromJson(i)).toList(),
      statusHistories: (json['statusHistories'] as List? ?? []).map((i) => StatusHistory.fromJson(i)).toList(),
      scrap: (json['scrap'] as List? ?? []).map((i) => ScrapDetail.fromJson(i)).toList(),
      remoulds: (json['remoulds'] as List? ?? []).map((i) => RemouldDetail.fromJson(i)).toList(),
      claims: (json['claims'] as List? ?? []).map((i) => ClaimDetail.fromJson(i)).toList(),
      stockTransfers: (json['stockTransfers'] as List? ?? []).map((i) => StockTransferDetail.fromJson(i)).toList(),
    );
  }
}

class TyreHistory {
  final String id;
  final String? movementTypeName;
  final String? receiveDate;
  final String? issueDate;
  final String? vehicleNumber;
  final String? receiptLocationName;
  final String? issueLocationName;
  final double? runKms;
  final double? startKms;
  final double? endKms;
  final double? vehicleStartKms;
  final double? vehicleEndKms;
  final double? receiptNsd;
  final double? issueNsd;
  final String? tyrePositionName;
  final String? stockStatusName;
  final String? inventoryStatusName;
  final String? remarks;

  TyreHistory({
    required this.id,
    this.movementTypeName,
    this.receiveDate,
    this.issueDate,
    this.vehicleNumber,
    this.receiptLocationName,
    this.issueLocationName,
    this.runKms,
    this.startKms,
    this.endKms,
    this.vehicleStartKms,
    this.vehicleEndKms,
    this.receiptNsd,
    this.issueNsd,
    this.tyrePositionName,
    this.stockStatusName,
    this.inventoryStatusName,
    this.remarks,
  });

  factory TyreHistory.fromJson(Map<String, dynamic> json) {
    return TyreHistory(
      id: json['id']?.toString() ?? '',
      movementTypeName: json['movementType']?['codeValue']?.toString(),
      receiveDate: json['receiveDate']?.toString(),
      issueDate: json['issueDate']?.toString(),
      vehicleNumber: json['vehicle']?['vehicleNumber']?.toString(),
      receiptLocationName: json['receiptLocation']?['nameCode']?.toString(),
      issueLocationName: json['issueLocation']?['nameCode']?.toString(),
      runKms: _parseDouble(json['runKms']),
      startKms: _parseDouble(json['startKms']),
      endKms: _parseDouble(json['endKms']),
      vehicleStartKms: _parseDouble(json['vehicleStartKms']),
      vehicleEndKms: _parseDouble(json['vehicleEndKms']),
      receiptNsd: _parseDouble(json['receiptNsd']),
      issueNsd: _parseDouble(json['issueNsd']),
      tyrePositionName: json['tyrePosition']?['codeValue']?.toString(),
      stockStatusName: json['stockStatus']?['nameCode']?.toString(),
      inventoryStatusName: json['inventoryStatus']?['nameCode']?.toString(),
      remarks: json['remarks']?.toString(),
    );
  }
}

class StatusHistory {
  final String id;
  final String? fromStatusName;
  final String? toStatusName;
  final String? createdAt;
  final String? createdBy;
  final String? remarks;

  StatusHistory({
    required this.id,
    this.fromStatusName,
    this.toStatusName,
    this.createdAt,
    this.createdBy,
    this.remarks,
  });

  factory StatusHistory.fromJson(Map<String, dynamic> json) {
    return StatusHistory(
      id: json['id']?.toString() ?? '',
      fromStatusName: json['fromStatus']?['nameCode']?.toString(),
      toStatusName: json['toStatus']?['nameCode']?.toString(),
      createdAt: json['changeAt']?.toString() ?? json['createdAt']?.toString(),
      createdBy: json['changedBy']?.toString() ?? json['createdBy']?.toString(),
      remarks: json['remarks']?.toString(),
    );
  }
}

class ScrapDetail {
  final String id;
  final String? scrapDate;
  final String? locationName;
  final String? storeName;
  final String? vendorName;
  final String? remarks;

  ScrapDetail({
    required this.id,
    this.scrapDate,
    this.locationName,
    this.storeName,
    this.vendorName,
    this.remarks,
  });

  factory ScrapDetail.fromJson(Map<String, dynamic> json) {
    return ScrapDetail(
      id: json['id']?.toString() ?? '',
      scrapDate: json['createdAt']?.toString(),
      locationName: json['location']?['nameCode']?.toString(),
      storeName: json['store']?['storeName']?.toString(),
      vendorName: json['vendor']?['nameCode']?.toString(),
      remarks: json['remarks']?.toString(),
    );
  }
}

class RemouldDetail {
  final String id;
  final String? remouldDate;
  final String? locationName;
  final String? storeName;
  final String? vendorName;
  final double? cost;

  RemouldDetail({
    required this.id,
    this.remouldDate,
    this.locationName,
    this.storeName,
    this.vendorName,
    this.cost,
  });

  factory RemouldDetail.fromJson(Map<String, dynamic> json) {
    return RemouldDetail(
      id: json['id']?.toString() ?? '',
      remouldDate: json['createdAt']?.toString(),
      locationName: json['location']?['nameCode']?.toString(),
      storeName: json['store']?['storeName']?.toString(),
      vendorName: json['vendor']?['nameCode']?.toString(),
      cost: _parseDouble(json['cost']),
    );
  }
}

class ClaimDetail {
  final String id;
  final String? claimDate;
  final String? locationName;
  final String? storeName;
  final String? vendorName;
  final String? status;

  ClaimDetail({
    required this.id,
    this.claimDate,
    this.locationName,
    this.storeName,
    this.vendorName,
    this.status,
  });

  factory ClaimDetail.fromJson(Map<String, dynamic> json) {
    return ClaimDetail(
      id: json['id']?.toString() ?? '',
      claimDate: json['createdAt']?.toString(),
      locationName: json['location']?['nameCode']?.toString(),
      storeName: json['store']?['storeName']?.toString(),
      vendorName: json['vendor']?['nameCode']?.toString(),
      status: json['status']?.toString(),
    );
  }
}

class StockTransferDetail {
  final String id;
  final String? transferDate;
  final String? fromLocationName;
  final String? toLocationName;
  final String? fromStoreName;
  final String? toStoreName;
  final String? stnNumber;

  StockTransferDetail({
    required this.id,
    this.transferDate,
    this.fromLocationName,
    this.toLocationName,
    this.fromStoreName,
    this.toStoreName,
    this.stnNumber,
  });

  factory StockTransferDetail.fromJson(Map<String, dynamic> json) {
    return StockTransferDetail(
      id: json['id']?.toString() ?? '',
      transferDate: json['createdAt']?.toString(),
      fromLocationName: json['fromLocation']?['nameCode']?.toString(),
      toLocationName: json['toLocation']?['nameCode']?.toString(),
      fromStoreName: json['fromStore']?['storeName']?.toString(),
      toStoreName: json['toStore']?['storeName']?.toString(),
      stnNumber: json['stnNumber']?.toString(),
    );
  }
}
