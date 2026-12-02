class VendorEquipmentSearchResponse {
  final String? status;
  final String? message;
  final VendorEquipmentSearchData? data;

  VendorEquipmentSearchResponse({
    this.status,
    this.message,
    this.data,
  });

  factory VendorEquipmentSearchResponse.fromJson(Map<String, dynamic> json) {
    return VendorEquipmentSearchResponse(
      status: json['status']?.toString(),
      message: json['message']?.toString(),
      data: json['data'] is Map<String, dynamic>
          ? VendorEquipmentSearchData.fromJson(Map<String, dynamic>.from(json['data']))
          : null,
    );
  }
}

class VendorEquipmentSearchData {
  final List<VendorEquipment> data;
  final int totalRecords;
  final int totalPages;
  final int currentPage;

  VendorEquipmentSearchData({
    required this.data,
    required this.totalRecords,
    required this.totalPages,
    required this.currentPage,
  });

  factory VendorEquipmentSearchData.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final list = rawList is List
        ? rawList
            .whereType<Map>()
            .map((e) => VendorEquipment.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <VendorEquipment>[];
    return VendorEquipmentSearchData(
      data: list,
      totalRecords: _toInt(json['totalRecords']) ?? 0,
      totalPages: _toInt(json['totalPages']) ?? 1,
      currentPage: _toInt(json['currentPage']) ?? 1,
    );
  }
}

class VendorEquipment {
  final String id;
  final String vendorId;
  final String equipmentId;
  final bool isActive;
  final int quantity;
  final int clientId;
  final String createdByRole;
  final String createdById;
  final String createdBy;
  final String createdAt;
  final String? updateBy;
  final String? updateAt;
  final VendorEquipmentVendor? vendor;
  final List<EquipmentSerial> serials;
  final VendorEquipmentDetails? equipment;

  VendorEquipment({
    required this.id,
    required this.vendorId,
    required this.equipmentId,
    required this.isActive,
    required this.quantity,
    required this.clientId,
    required this.createdByRole,
    required this.createdById,
    required this.createdBy,
    required this.createdAt,
    required this.updateBy,
    required this.updateAt,
    required this.vendor,
    required this.serials,
    this.equipment,
  });

  String get displayName => vendor?.nameCode ?? 'Equipment ${equipmentId.substring(0, 8)}...';

  factory VendorEquipment.fromJson(Map<String, dynamic> json) {
    final rawSerials = json['serials'];
    final serials = rawSerials is List
        ? rawSerials
            .whereType<Map>()
            .map((e) => EquipmentSerial.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <EquipmentSerial>[];

    return VendorEquipment(
      id: json['id']?.toString() ?? '',
      vendorId: json['vendorId']?.toString() ?? '',
      equipmentId: json['equipmentId']?.toString() ?? '',
      isActive: json['isActive'] == true,
      quantity: _toInt(json['quantity']) ?? 0,
      clientId: _toInt(json['clientId']) ?? 0,
      createdByRole: json['createdByRole']?.toString() ?? '',
      createdById: json['createdById']?.toString() ?? '',
      createdBy: json['createdBy']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updateBy: json['updateBy']?.toString(),
      updateAt: json['updateAt']?.toString(),
      vendor: json['vendor'] is Map<String, dynamic>
          ? VendorEquipmentVendor.fromJson(Map<String, dynamic>.from(json['vendor']))
          : null,
      serials: serials,
      equipment: json['equipment'] is Map
          ? VendorEquipmentDetails.fromJson(Map<String, dynamic>.from(json['equipment']))
          : null,
    );
  }
}

class VendorEquipmentVendor {
  final String nameCode;

  VendorEquipmentVendor({required this.nameCode});

  factory VendorEquipmentVendor.fromJson(Map<String, dynamic> json) {
    return VendorEquipmentVendor(
      nameCode: json['nameCode']?.toString() ?? '',
    );
  }
}

class EquipmentSerial {
  final String id;
  final String vendorEquipmentId;
  final String serialNumber;

  EquipmentSerial({
    required this.id,
    required this.vendorEquipmentId,
    required this.serialNumber,
  });

  factory EquipmentSerial.fromJson(Map<String, dynamic> json) {
    return EquipmentSerial(
      id: json['id']?.toString() ?? '',
      vendorEquipmentId: json['vendorEquipmentId']?.toString() ?? '',
      serialNumber: json['serialNumber']?.toString() ?? '',
    );
  }
}

class VendorEquipmentDetails {
  final String id;
  final String itemId;
  final String itemCode;
  final String itemName;
  final String nameCode;
  final String? description;
  final String? uom;

  VendorEquipmentDetails({
    required this.id,
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    required this.nameCode,
    this.description,
    this.uom,
  });

  factory VendorEquipmentDetails.fromJson(Map<String, dynamic> json) {
    return VendorEquipmentDetails(
      id: json['id']?.toString() ?? '',
      itemId: json['itemId']?.toString() ?? '',
      itemCode: json['itemCode']?.toString() ?? '',
      itemName: json['itemName']?.toString() ?? '',
      nameCode: json['nameCode']?.toString() ?? '',
      description: json['description']?.toString(),
      uom: json['uom']?.toString(),
    );
  }
}

int? _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '');
}