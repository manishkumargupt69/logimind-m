class GatePassSearchResponse {
  final String? status;
  final String? message;
  final GatePassDataWrapper? data;

  GatePassSearchResponse({
    this.status,
    this.message,
    this.data,
  });

  factory GatePassSearchResponse.fromJson(Map<String, dynamic> json) {
    return GatePassSearchResponse(
      status: json['status']?.toString(),
      message: json['message']?.toString(),
      data: json['data'] != null ? GatePassDataWrapper.fromJson(json['data']) : null,
    );
  }
}

class GatePassDataWrapper {
  final List<GatePassRecord> data;
  final int totalRecords;
  final int totalPages;
  final int currentPage;

  GatePassDataWrapper({
    required this.data,
    required this.totalRecords,
    required this.totalPages,
    required this.currentPage,
  });

  factory GatePassDataWrapper.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'] as List? ?? [];
    return GatePassDataWrapper(
      data: rawList.map((item) => GatePassRecord.fromJson(Map<String, dynamic>.from(item))).toList(),
      totalRecords: _asInt(json['totalRecords']),
      totalPages: _asInt(json['totalPages'], defaultValue: 1),
      currentPage: _asInt(json['currentPage'], defaultValue: 1),
    );
  }
}

class GatePassRecord {
  final String id;
  final String? gpNumber;
  final String? gpDate;
  final String? locationId;
  final String? storeId;
  final String? vendorId;
  final String? vendorName;
  final String? vendorAddress;
  final String? orderType; // 'Remould', 'Scrap', 'Claim'
  final String? purposeId;
  final String? statusId;
  final String? remarks;
  final num totalValue;
  final bool isReturnable;
  final String? companyId;
  final dynamic clientId;
  final String? createdByRole;
  final String? createdById;
  final String? createdBy;
  final String? createdAt;
  final String? updateBy;
  final String? updateAt;
  final String? dispatchDate;
  final String? dispatchBy;
  final String? dispatchById;
  final String? dispatchAt;
  final String? deletedBy;
  final String? deletedAt;
  final bool deleted;
  final String? locationNameCode;
  final String? storeName;
  final String? vendorNameCode;
  final String? purposeCodeValue;
  final String? statusCodeValue;

  GatePassRecord({
    required this.id,
    this.gpNumber,
    this.gpDate,
    this.locationId,
    this.storeId,
    this.vendorId,
    this.vendorName,
    this.vendorAddress,
    this.orderType,
    this.purposeId,
    this.statusId,
    this.remarks,
    required this.totalValue,
    required this.isReturnable,
    this.companyId,
    this.clientId,
    this.createdByRole,
    this.createdById,
    this.createdBy,
    this.createdAt,
    this.updateBy,
    this.updateAt,
    this.dispatchDate,
    this.dispatchBy,
    this.dispatchById,
    this.dispatchAt,
    this.deletedBy,
    this.deletedAt,
    required this.deleted,
    this.locationNameCode,
    this.storeName,
    this.vendorNameCode,
    this.purposeCodeValue,
    this.statusCodeValue,
  });

  factory GatePassRecord.fromJson(Map<String, dynamic> json) {
    // Nested Location
    String? locName;
    if (json['location'] is Map) {
      locName = json['location']['nameCode']?.toString();
    }

    // Nested Store
    String? sName;
    if (json['store'] is Map) {
      sName = json['store']['storeName']?.toString();
    }

    // Nested Vendor
    String? vName;
    if (json['vendor'] is Map) {
      vName = json['vendor']['nameCode']?.toString();
    }
    vName ??= json['vendorName']?.toString();

    // Nested Purpose
    String? purp;
    if (json['purpose'] is Map) {
      purp = json['purpose']['codeValue']?.toString();
    }

    // Nested Status
    String? stat;
    if (json['status'] is Map) {
      stat = json['status']['codeValue']?.toString();
    }

    return GatePassRecord(
      id: json['id']?.toString() ?? '',
      gpNumber: json['gpNumber']?.toString(),
      gpDate: json['gpDate']?.toString(),
      locationId: json['locationId']?.toString(),
      storeId: json['storeId']?.toString(),
      vendorId: json['vendorId']?.toString(),
      vendorName: json['vendorName']?.toString(),
      vendorAddress: json['vendorAddress']?.toString(),
      orderType: json['orderType']?.toString(),
      purposeId: json['purposeId']?.toString(),
      statusId: json['statusId']?.toString(),
      remarks: json['remarks']?.toString(),
      totalValue: (json['totalValue'] as num?) ?? 0,
      isReturnable: json['isReturnable'] == true,
      companyId: json['companyId']?.toString(),
      clientId: json['clientId'],
      createdByRole: json['createdByRole']?.toString(),
      createdById: json['createdById']?.toString(),
      createdBy: json['createdBy']?.toString(),
      createdAt: json['createdAt']?.toString(),
      updateBy: json['updateBy']?.toString(),
      updateAt: json['updateAt']?.toString(),
      dispatchDate: json['dispatchDate']?.toString(),
      dispatchBy: json['dispatchBy']?.toString(),
      dispatchById: json['dispatchById']?.toString(),
      dispatchAt: json['dispatchAt']?.toString(),
      deletedBy: json['deletedBy']?.toString(),
      deletedAt: json['deletedAt']?.toString(),
      deleted: json['deleted'] == true,
      locationNameCode: locName,
      storeName: sName,
      vendorNameCode: vName,
      purposeCodeValue: purp,
      statusCodeValue: stat,
    );
  }
}

int _asInt(dynamic value, {int defaultValue = 0}) {
  if (value == null) return defaultValue;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? defaultValue;
}
