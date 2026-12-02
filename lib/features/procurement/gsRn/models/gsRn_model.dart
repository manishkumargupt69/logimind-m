class GSRNHeader {
  final String id, gsrnNumber, gsrnDate, deliveryChallan, invoice, description, status;
  final bool isPo;
  final String? poId, poNumber, deliveryChallanDate, invoiceDate;
  final String? createdAt, createdBy, createdByRole, updateAt, updateBy;
  final List<GSRNDetail> details;

  // Internal Grouped Entities (renamed to avoid name collision with getters)
  final CommonEntity vendorEntity, itemGroupEntity, branchEntity, storeEntity, gsrnBasisEntity, gsrnTypeEntity;

  // Compatibility Getters
  String get vendorId => vendorEntity.id;
  String get vendorNameCode => vendorEntity.name;
  String get itemGroupId => itemGroupEntity.id;
  String get itemGroupNameCode => itemGroupEntity.name;
  String get branchId => branchEntity.id;
  String get branchNameCode => branchEntity.name;
  String get storeId => storeEntity.id;
  String get storeName => storeEntity.name;
  String get gsrnBasisId => gsrnBasisEntity.id;
  String get gsrnBasis => gsrnBasisEntity.name;
  String get gsrnTypeId => gsrnTypeEntity.id;
  String get gsrnType => gsrnTypeEntity.name;
  String? get updatedAt => updateAt;
  String? get updatedBy => updateBy;

  double get totalGsrnQty => details.fold(0.0, (sum, item) => sum + item.gsrnQty);

  GSRNHeader({
    required this.id,
    required this.gsrnNumber,
    required this.isPo,
    this.poId,
    this.poNumber,
    required this.vendorEntity,
    required this.itemGroupEntity,
    required this.branchEntity,
    required this.storeEntity,
    required this.gsrnDate,
    required this.gsrnBasisEntity,
    required this.gsrnTypeEntity,
    required this.deliveryChallan,
    this.deliveryChallanDate,
    required this.invoice,
    this.invoiceDate,
    required this.description,
    required this.status,
    this.createdAt,
    this.createdBy,
    this.createdByRole,
    this.updateAt,
    this.updateBy,
    required this.details,
  });

  factory GSRNHeader.fromJson(Map<String, dynamic> json) {
    String? parseString(dynamic val) {
      if (val == null) return null;
      if (val is String) {
        final trimmed = val.trim();
        return trimmed.isEmpty ? null : trimmed;
      }
      if (val is Map) {
        final name = val['nameCode'] ?? val['name'] ?? val['fullName'] ?? val['userName'];
        if (name != null && name.toString().trim().isNotEmpty) {
          return name.toString().trim();
        }
      }
      final s = val.toString().trim();
      return s.isEmpty ? null : s;
    }

    return GSRNHeader(
      id: json['id'] ?? '',
      gsrnNumber: json['gsrnNumber'] ?? '',
      isPo: json['isPo'] ?? false,
      poId: json['poId'],
      poNumber: json['po']?['poNumber'],
      vendorEntity: CommonEntity(id: json['vendorId'], name: json['vendor']?['nameCode']),
      itemGroupEntity: CommonEntity(id: json['itemGroupId'], name: json['itemGroup']?['nameCode']),
      branchEntity: CommonEntity(id: json['branchId'], name: json['branch']?['nameCode']),
      storeEntity: CommonEntity(id: json['storeId'], name: json['store']?['storeName']),
      gsrnDate: json['gsrnDate'] ?? '',
      gsrnBasisEntity: CommonEntity(id: json['gsrnBasisId'], name: json['gsrnBasis']?['codeValue']),
      gsrnTypeEntity: CommonEntity(id: json['gsrnTypeId'], name: json['gsrnType']?['codeValue']),
      deliveryChallan: json['deliveryChallan'] ?? '',
      deliveryChallanDate: json['deliveryChallanDate'],
      invoice: json['invoice'] ?? '',
      invoiceDate: json['invoiceDate'],
      description: json['description'] ?? '',
      status: json['status']?['codeValue'] ?? '',
      createdAt: parseString(json['createdAt'] ?? json['created_at'] ?? json['createdDate']),
      createdBy: parseString(json['createdBy'] ?? json['created_by'] ?? json['createdUser']),
      createdByRole: parseString(json['createdByRole'] ?? json['created_by_role']),
      updateAt: parseString(json['updateAt'] ?? json['updatedAt'] ?? json['updated_at'] ?? json['updatedDate']),
      updateBy: parseString(json['updateBy'] ?? json['updatedBy'] ?? json['updated_by'] ?? json['updatedUser']),
      details: (json['gsrnDetails'] as List? ?? [])
          .map((i) => GSRNDetail.fromJson(i, allSerials: json['gsrnSerial'] as List? ?? []))
          .toList(),
    );
  }
}

class GSRNDetail {
  final String id, poUom, gsrnUom, remarks, make, tyreNumber;
  final int srNo;
  final double poQuantity, receivedQty, balanceQty, gsrnQty, gsrnRate, amount;
  final bool needsSerial;
  final List<String> serialNumbers;

  final ItemInfo item;
  final CommonEntity stockStatusEntity, itemSubGroupEntity, invStatusEntity;

  // Compatibility Getters
  String get itemId => item.id;
  String get itemCode => item.code;
  String get itemDescription => item.description;
  String get itemNameCode => item.nameCode;
  String get stockStatusId => stockStatusEntity.id;
  String get stockStatus => stockStatusEntity.name;
  String get itemSubGroupId => itemSubGroupEntity.id;
  String get itemSubGroupNameCode => itemSubGroupEntity.name;
  String get invStatusId => invStatusEntity.id;
  String get invStatus => invStatusEntity.name;

  GSRNDetail({
    required this.id,
    required this.srNo,
    required this.item,
    required this.poQuantity,
    required this.poUom,
    required this.receivedQty,
    required this.balanceQty,
    required this.gsrnQty,
    required this.gsrnUom,
    required this.gsrnRate,
    required this.amount,
    required this.stockStatusEntity,
    required this.itemSubGroupEntity,
    required this.invStatusEntity,
    required this.remarks,
    required this.make,
    this.needsSerial = false,
    this.serialNumbers = const [],
    this.tyreNumber = '',
  });

  factory GSRNDetail.fromJson(Map<String, dynamic> json, {List<dynamic> allSerials = const []}) {
    final detailId = json['id'] ?? '';
    final itemMap = json['item'] is Map ? json['item'] : null;
    final tyreMap = json['tyre'] is Map ? json['tyre'] : null;

    final nestedSerials = json['gsrnSerial'] as List? ?? [];
    final matchingAllSerials = allSerials.where((serial) => serial is Map && serial['gsrnDetailId'] == detailId).toList();

    final serials = [
      ...nestedSerials.map((serial) => serial is Map ? (serial['serialNo'] ?? '').toString() : serial.toString()),
      ...matchingAllSerials.map((serial) => serial is Map ? (serial['serialNo'] ?? '').toString() : serial.toString()),
    ].where((serial) => serial.isNotEmpty).toSet().toList();

    return GSRNDetail(
      id: detailId,
      srNo: json['srNo'] ?? 0,
      item: ItemInfo(
        id: json['itemId'],
        code: json['itemCode'],
        description: json['itemDescription'],
        nameCode: itemMap?['nameCode'],
        serialNumber: itemMap?['serialNumber'],
      ),
      poQuantity: (json['poQuantity'] ?? 0).toDouble(),
      poUom: json['poUom'] ?? '',
      receivedQty: (json['receivedQty'] ?? 0).toDouble(),
      balanceQty: (json['balanceQty'] ?? 0).toDouble(),
      gsrnQty: (json['gsrnQty'] ?? 0).toDouble(),
      gsrnUom: json['gsrnUom'] ?? '',
      gsrnRate: (json['gsrnRate'] ?? 0).toDouble(),
      amount: (json['amount'] ?? 0).toDouble(),
      stockStatusEntity: CommonEntity(id: json['itemStatusId'], name: json['itemStatus']?['status']),
      itemSubGroupEntity: CommonEntity(id: json['itemSubGroupId'], name: json['itemSubGroup']?['nameCode']),
      invStatusEntity: CommonEntity(id: json['invStatusId'], name: json['invStatus']?['status']),
      remarks: json['remarks'] ?? '',
      make: json['make'] ?? '',
      needsSerial: itemMap?['serialNumber'] == true || serials.isNotEmpty,
      serialNumbers: serials,
      tyreNumber: tyreMap?['tyreNumber']?.toString() ?? '',
    );
  }
}

class CommonEntity {
  final String id, name;
  CommonEntity({dynamic id, dynamic name})
      : id = id?.toString() ?? '',
        name = name?.toString() ?? '';
}

class ItemInfo {
  final String id, code, description, nameCode;
  final bool serialNumber;
  ItemInfo({dynamic id, dynamic code, dynamic description, dynamic nameCode, dynamic serialNumber})
      : id = id?.toString() ?? '',
        code = code?.toString() ?? '',
        description = description?.toString() ?? '',
        nameCode = nameCode?.toString() ?? '',
        serialNumber = serialNumber == true;
}
