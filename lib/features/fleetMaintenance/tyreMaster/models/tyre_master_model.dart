class TyreMasterResponse {
  final String status;
  final String message;
  final TyreMasterData? data;

  TyreMasterResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory TyreMasterResponse.fromJson(Map<String, dynamic> json) {
    return TyreMasterResponse(
      status: json['status']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      data: json['data'] != null ? TyreMasterData.fromJson(json['data']) : null,
    );
  }
}

class TyreMasterData {
  final List<TyreMasterModel> data;
  final int totalRecords;
  final int totalPages;
  final int currentPage;

  TyreMasterData({
    required this.data,
    required this.totalRecords,
    required this.totalPages,
    required this.currentPage,
  });

  factory TyreMasterData.fromJson(Map<String, dynamic> json) {
    var list = json['data'] as List? ?? [];
    List<TyreMasterModel> tyreList = list.map((i) => TyreMasterModel.fromJson(i)).toList();

    return TyreMasterData(
      data: tyreList,
      totalRecords: json['totalRecords'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      currentPage: json['currentPage'] ?? 0,
    );
  }
}

class TyreMasterModel {
  final String id;
  final String? tyreNumber;
  final String? tyreItemId;
  final String? tyreTypeId;
  final String? make;
  final String? model;
  final String? size;
  final String? stockStatusId;
  final String? inventoryStatusId;
  final double? totalKms;
  final double? currentKms;
  final double? currentDepth;
  final double? initialKm;
  final String? initialKmDate;
  final String? purchaseDate;
  final String? purchaseBillNo;
  final double? purchaseCost;
  final double? currentCost;
  final String? vendorId;
  final String? oemVehicleId;
  final String? currentVehicleId;
  final String? currentLocationId;
  final String? currentStoreId;
  final String? wheelPositionId;
  final String? wheelPositionDate;
  final bool stepney;
  final double? life;
  final String? remarks;
  final double? tyreKm;
  final String? tyreDate;
  final String? replacedTyreId;
  final String? companyId;
  final int? clientId;
  final String? createdByRole;
  final String? createdById;
  final String? createdBy;
  final String? createdAt;
  final String? updateBy;
  final String? updateAt;
  final bool deleted;

  // Relationships
  final String? tyreItemName;
  final String? tyreTypeName;
  final String? stockStatusName;
  final String? vendorName;
  final String? oemVehicleNumber;
  final String? currentVehicleNumber;
  final String? currentLocationName;
  final String? currentStoreName;
  final String? wheelPositionName;
  final String? inventoryStatusName;

  TyreMasterModel({
    required this.id,
    this.tyreNumber,
    this.tyreItemId,
    this.tyreTypeId,
    this.make,
    this.model,
    this.size,
    this.stockStatusId,
    this.inventoryStatusId,
    this.totalKms,
    this.currentKms,
    this.currentDepth,
    this.initialKm,
    this.initialKmDate,
    this.purchaseDate,
    this.purchaseBillNo,
    this.purchaseCost,
    this.currentCost,
    this.vendorId,
    this.oemVehicleId,
    this.currentVehicleId,
    this.currentLocationId,
    this.currentStoreId,
    this.wheelPositionId,
    this.wheelPositionDate,
    this.stepney = false,
    this.life,
    this.remarks,
    this.tyreKm,
    this.tyreDate,
    this.replacedTyreId,
    this.companyId,
    this.clientId,
    this.createdByRole,
    this.createdById,
    this.createdBy,
    this.createdAt,
    this.updateBy,
    this.updateAt,
    this.deleted = false,
    this.tyreItemName,
    this.tyreTypeName,
    this.stockStatusName,
    this.vendorName,
    this.oemVehicleNumber,
    this.currentVehicleNumber,
    this.currentLocationName,
    this.currentStoreName,
    this.wheelPositionName,
    this.inventoryStatusName,
  });

  factory TyreMasterModel.fromJson(Map<String, dynamic> json) {
    return TyreMasterModel(
      id: json['id']?.toString() ?? '',
      tyreNumber: json['tyreNumber']?.toString(),
      tyreItemId: json['tyreItemId']?.toString(),
      tyreTypeId: json['tyreTypeId']?.toString(),
      make: json['make']?.toString(),
      model: json['model']?.toString(),
      size: json['size']?.toString(),
      stockStatusId: json['stockStatusId']?.toString(),
      inventoryStatusId: json['inventoryStatusId']?.toString(),
      totalKms: json['totalKms'] != null ? (json['totalKms'] as num).toDouble() : null,
      currentKms: json['currentKms'] != null ? (json['currentKms'] as num).toDouble() : null,
      currentDepth: json['currentDepth'] != null ? (json['currentDepth'] as num).toDouble() : null,
      initialKm: json['initialKm'] != null ? (json['initialKm'] as num).toDouble() : null,
      initialKmDate: json['initialKmDate']?.toString(),
      purchaseDate: json['purchaseDate']?.toString(),
      purchaseBillNo: json['purchaseBillNo']?.toString(),
      purchaseCost: json['purchaseCost'] != null ? (json['purchaseCost'] as num).toDouble() : null,
      currentCost: json['currentCost'] != null ? (json['currentCost'] as num).toDouble() : null,
      vendorId: json['vendorId']?.toString(),
      oemVehicleId: json['oemVehicleId']?.toString(),
      currentVehicleId: json['currentVehicleId']?.toString(),
      currentLocationId: json['currentLocationId']?.toString(),
      currentStoreId: json['currentStoreId']?.toString(),
      wheelPositionId: json['wheelPositionId']?.toString(),
      wheelPositionDate: json['wheelPositionDate']?.toString(),
      stepney: json['stepney'] ?? false,
      life: json['life'] != null ? (json['life'] as num).toDouble() : null,
      remarks: json['remarks']?.toString(),
      tyreKm: json['tyreKm'] != null ? (json['tyreKm'] as num).toDouble() : null,
      tyreDate: json['tyreDate']?.toString(),
      replacedTyreId: json['replacedTyreId']?.toString(),
      companyId: json['companyId']?.toString(),
      clientId: json['clientId'] != null ? (json['clientId'] as num).toInt() : null,
      createdByRole: json['createdByRole']?.toString(),
      createdById: json['createdById']?.toString(),
      createdBy: json['createdBy']?.toString(),
      createdAt: json['createdAt']?.toString(),
      updateBy: json['updateBy']?.toString(),
      updateAt: json['updateAt']?.toString(),
      deleted: json['deleted'] ?? false,
      
      // Relations
      tyreItemName: json['tyreItem']?['nameCode']?.toString(),
      tyreTypeName: json['tyreType']?['codeValue']?.toString(),
      stockStatusName: json['stockStatus']?['nameCode']?.toString(),
      vendorName: json['vendor']?['nameCode']?.toString(),
      oemVehicleNumber: json['oemVehicle']?['vehicleNumber']?.toString(),
      currentVehicleNumber: json['currentVehicle']?['vehicleNumber']?.toString(),
      currentLocationName: json['currentLocation']?['nameCode']?.toString(),
      currentStoreName: json['currentStore']?['storeName']?.toString(),
      wheelPositionName: json['wheelPosition']?['codeValue']?.toString(),
      inventoryStatusName: json['inventoryStatus']?['nameCode']?.toString(),
    );
  }
}
