class TyreOrderSearchResponse {
  final String? status;
  final String? message;
  final TyreOrderDataWrapper? data;

  TyreOrderSearchResponse({
    this.status,
    this.message,
    this.data,
  });

  factory TyreOrderSearchResponse.fromJson(Map<String, dynamic> json) {
    return TyreOrderSearchResponse(
      status: json['status']?.toString(),
      message: json['message']?.toString(),
      data: json['data'] != null ? TyreOrderDataWrapper.fromJson(json['data']) : null,
    );
  }
}

class TyreOrderDataWrapper {
  final List<TyreOrderRecord> data;
  final int totalRecords;
  final int totalPages;
  final int currentPage;

  TyreOrderDataWrapper({
    required this.data,
    required this.totalRecords,
    required this.totalPages,
    required this.currentPage,
  });

  factory TyreOrderDataWrapper.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'] as List? ?? [];
    return TyreOrderDataWrapper(
      data: rawList.map((item) => TyreOrderRecord.fromJson(Map<String, dynamic>.from(item))).toList(),
      totalRecords: _asInt(json['totalRecords']),
      totalPages: _asInt(json['totalPages'], defaultValue: 1),
      currentPage: _asInt(json['currentPage'], defaultValue: 1),
    );
  }
}

class TyreOrderRecord {
  final String id;
  final String? billNo;
  final String? billDate;
  final String? vendorId;
  final String? locationId;
  final String? storeId;
  final String? orderType; // 'Claim', 'Remould', 'Scrap'
  final int noOfTyres;
  final int balanceQty;
  final bool submit;
  final String? scrapDate;
  final String? saleRemarks;
  final String? statusId;
  final String? companyId;
  final dynamic clientId;
  final String? createdById;
  final String? createdByRole;
  final String? createdBy;
  final String? createdAt;
  final String? updateBy;
  final String? updateAt;
  final bool deleted;
  final String? statusCodeValue;
  final String? vendorNameCode;
  final String? locationNameCode;
  final String? storeName;
  final List<TyreOrderItem> tyres;

  TyreOrderRecord({
    required this.id,
    this.billNo,
    this.billDate,
    this.vendorId,
    this.locationId,
    this.storeId,
    this.orderType,
    required this.noOfTyres,
    required this.balanceQty,
    required this.submit,
    this.scrapDate,
    this.saleRemarks,
    this.statusId,
    this.companyId,
    this.clientId,
    this.createdById,
    this.createdByRole,
    this.createdBy,
    this.createdAt,
    this.updateBy,
    this.updateAt,
    required this.deleted,
    this.statusCodeValue,
    this.vendorNameCode,
    this.locationNameCode,
    this.storeName,
    required this.tyres,
  });

  factory TyreOrderRecord.fromJson(Map<String, dynamic> json) {
    final statusObj = json['status'] is Map ? json['status'] : null;
    final vendorObj = json['vendor'] is Map ? json['vendor'] : null;
    final locObj = json['location'] is Map ? json['location'] : null;
    final storeObj = json['store'] is Map ? json['store'] : null;

    final rawTyres = json['tyres'] as List? ?? [];

    return TyreOrderRecord(
      id: json['id']?.toString() ?? '',
      billNo: json['billNo']?.toString(),
      billDate: json['billDate']?.toString(),
      vendorId: json['vendorId']?.toString(),
      locationId: json['locationId']?.toString(),
      storeId: json['storeId']?.toString(),
      orderType: json['orderType']?.toString(),
      noOfTyres: _asInt(json['noOfTyres']),
      balanceQty: _asInt(json['balanceQty']),
      submit: json['submit'] == true,
      scrapDate: json['scrapDate']?.toString(),
      saleRemarks: json['saleRemarks']?.toString(),
      statusId: json['statusId']?.toString(),
      companyId: json['companyId']?.toString(),
      clientId: json['clientId'],
      createdById: json['createdById']?.toString(),
      createdByRole: json['createdByRole']?.toString(),
      createdBy: json['createdBy']?.toString(),
      createdAt: json['createdAt']?.toString(),
      updateBy: json['updateBy']?.toString(),
      updateAt: json['updateAt']?.toString(),
      deleted: json['deleted'] == true,
      statusCodeValue: statusObj?['codeValue']?.toString(),
      vendorNameCode: vendorObj?['nameCode']?.toString(),
      locationNameCode: locObj?['nameCode']?.toString(),
      storeName: storeObj?['storeName']?.toString(),
      tyres: rawTyres.map((item) => TyreOrderItem.fromJson(Map<String, dynamic>.from(item))).toList(),
    );
  }
}

class TyreOrderItem {
  final String id;
  final String? tyreId;
  final String? remarks;
  final num? saleAmount;
  final num? currentDepth;
  final num? initialDepth;
  final num? currentKm;
  final num? initialKm;
  final TyreDetail? tyre;

  TyreOrderItem({
    required this.id,
    this.tyreId,
    this.remarks,
    this.saleAmount,
    this.currentDepth,
    this.initialDepth,
    this.currentKm,
    this.initialKm,
    this.tyre,
  });

  factory TyreOrderItem.fromJson(Map<String, dynamic> json) {
    return TyreOrderItem(
      id: json['id']?.toString() ?? '',
      tyreId: json['tyreId']?.toString(),
      remarks: json['remarks']?.toString(),
      saleAmount: _asNum(json['saleAmount']),
      currentDepth: _asNum(json['currentDepth']),
      initialDepth: _asNum(json['initialDepth']),
      currentKm: _asNum(json['currentKm']),
      initialKm: _asNum(json['initialKm']),
      tyre: json['tyre'] != null ? TyreDetail.fromJson(Map<String, dynamic>.from(json['tyre'])) : null,
    );
  }
}

class TyreDetail {
  final String id;
  final String? tyreNumber;
  final String? make;
  final String? model;
  final String? size;
  final num? totalKms;
  final num? currentDepth;
  final num? initialDepth;
  final num? initialKm;
  final String? purchaseDate;
  final num? currentCost;
  final num? purchaseCost;
  final num? life;
  final String? stockStatus;
  final String? stockStatusNameCode;
  final String? inventoryStatus;
  final String? inventoryStatusNameCode;

  TyreDetail({
    required this.id,
    this.tyreNumber,
    this.make,
    this.model,
    this.size,
    this.totalKms,
    this.currentDepth,
    this.initialDepth,
    this.initialKm,
    this.purchaseDate,
    this.currentCost,
    this.purchaseCost,
    this.life,
    this.stockStatus,
    this.stockStatusNameCode,
    this.inventoryStatus,
    this.inventoryStatusNameCode,
  });

  factory TyreDetail.fromJson(Map<String, dynamic> json) {
    final stockObj = json['stockStatus'] is Map ? json['stockStatus'] : null;
    final invObj = json['inventoryStatus'] is Map ? json['inventoryStatus'] : null;

    return TyreDetail(
      id: json['id']?.toString() ?? '',
      tyreNumber: json['tyreNumber']?.toString(),
      make: json['make']?.toString(),
      model: json['model']?.toString(),
      size: json['size']?.toString(),
      totalKms: _asNum(json['totalKms']),
      currentDepth: _asNum(json['currentDepth']),
      initialDepth: _asNum(json['initialDepth']),
      initialKm: _asNum(json['initialKm']),
      purchaseDate: json['purchaseDate']?.toString(),
      currentCost: _asNum(json['currentCost']),
      purchaseCost: _asNum(json['purchaseCost']),
      life: _asNum(json['life']),
      stockStatus: stockObj?['status']?.toString(),
      stockStatusNameCode: stockObj?['nameCode']?.toString(),
      inventoryStatus: invObj?['status']?.toString(),
      inventoryStatusNameCode: invObj?['nameCode']?.toString(),
    );
  }
}

int _asInt(dynamic val, {int defaultValue = 0}) {
  if (val == null) return defaultValue;
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val.toString()) ?? defaultValue;
}

num? _asNum(dynamic val) {
  if (val == null) return null;
  if (val is num) return val;
  return num.tryParse(val.toString());
}
