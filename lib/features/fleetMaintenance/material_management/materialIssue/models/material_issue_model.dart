num? _parseNum(dynamic val) {
  if (val == null) return null;
  if (val is num) return val;
  return num.tryParse(val.toString());
}

class MaterialIssueModel {
  final String id;
  final String mrNumber;
  final String? mrDate;
  final String? requestType;
  final String? vehicleId;
  final String? vehicleNumber;
  final String? employeeId;
  final String? statusId;
  final String? jobSheetId;
  final String? remarks;
  final bool submit;
  final String? branchId;
  final String? storeId;
  final num? totalRequestedQty;
  final num? totalApprovedQty;
  final num? totalIssuedQty;
  final num? totalConsumedQty;
  final num? totalReturnedQty;
  final String? jobSheetNumber;
  final String? ormNumber;
  final String? employeeFullName;
  final String? storeName;
  final String? statusCodeValue;
  final String? createdAt;

  MaterialIssueModel({
    required this.id,
    required this.mrNumber,
    this.mrDate,
    this.requestType,
    this.vehicleId,
    this.vehicleNumber,
    this.employeeId,
    this.statusId,
    this.jobSheetId,
    this.remarks,
    required this.submit,
    this.branchId,
    this.storeId,
    this.totalRequestedQty,
    this.totalApprovedQty,
    this.totalIssuedQty,
    this.totalConsumedQty,
    this.totalReturnedQty,
    this.jobSheetNumber,
    this.ormNumber,
    this.employeeFullName,
    this.storeName,
    this.statusCodeValue,
    this.createdAt,
  });

  factory MaterialIssueModel.fromJson(Map<String, dynamic> json) {
    return MaterialIssueModel(
      id: (json['id'] ?? '').toString(),
      mrNumber: (json['mrNumber'] ?? '').toString(),
      mrDate: json['mrDate']?.toString(),
      requestType: json['requestType']?.toString(),
      vehicleId: json['vehicleId']?.toString(),
      vehicleNumber: (json['vehicleNumber'] ?? json['vehicle']?['vehicleNumber'])?.toString(),
      employeeId: json['employeeId']?.toString(),
      statusId: json['statusId']?.toString(),
      jobSheetId: json['jobSheetId']?.toString(),
      remarks: json['remarks']?.toString(),
      submit: json['submit'] == true,
      branchId: json['branchId']?.toString(),
      storeId: json['storeId']?.toString(),
      totalRequestedQty: _parseNum(json['totalRequestedQty']),
      totalApprovedQty: _parseNum(json['totalApprovedQty']),
      totalIssuedQty: _parseNum(json['totalIssuedQty']),
      totalConsumedQty: _parseNum(json['totalConsumedQty']),
      totalReturnedQty: _parseNum(json['totalReturnedQty']),
      jobSheetNumber: json['jobSheet']?['jobSheetNumber']?.toString(),
      ormNumber: json['orm']?['ormNumber']?.toString(),
      employeeFullName: json['employee']?['fullName']?.toString(),
      storeName: json['store']?['storeName']?.toString(),
      statusCodeValue: json['status']?['codeValue']?.toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }

}

class MaterialIssueDetailModel {
  final String id;
  final String? materialRequestId;
  final String? itemId;
  final String? itemName;
  final String? itemCode;
  final String? itemDescription;
  final num? requestedQty;
  final num? approvedQty;
  final num? issuedQty;
  final num? consumedQty;
  final num? returnedQty;
  final bool? isIssued;
  final num? totalAmount;
  final String? uom;
  final String? remarks;
  final String? needDate;
  final String? issuedBy;
  final String? stockStatusId;
  final String? stockStatusName;
  final String? inventoryStatusId;
  final String? inventoryStatusName;
  final bool? serialNumber;

  MaterialIssueDetailModel({
    required this.id,
    this.materialRequestId,
    this.itemId,
    this.itemName,
    this.itemCode,
    this.itemDescription,
    this.requestedQty,
    this.approvedQty,
    this.issuedQty,
    this.consumedQty,
    this.returnedQty,
    this.isIssued,
    this.totalAmount,
    this.uom,
    this.remarks,
    this.needDate,
    this.issuedBy,
    this.stockStatusId,
    this.stockStatusName,
    this.inventoryStatusId,
    this.inventoryStatusName,
    this.serialNumber,
  });

  factory MaterialIssueDetailModel.fromJson(Map<String, dynamic> json, Map<String, dynamic> parent) {
    return MaterialIssueDetailModel(
      id: json['id'] ?? '',
      materialRequestId: parent['id']?.toString(),
      itemId: (json['itemId'] ?? json['item']?['id'])?.toString(),
      itemName: json['itemName']?.toString(),
      itemCode: (json['item']?['itemCode'] ?? json['itemDescription'])?.toString(),
      itemDescription: json['itemDescription']?.toString(),
      requestedQty: _parseNum(json['requestedQty']),
      approvedQty: _parseNum(json['approvedQty']),
      issuedQty: _parseNum(json['issuedQty']),
      consumedQty: _parseNum(json['consumedQty']),
      returnedQty: _parseNum(json['returnedQty']),
      isIssued: json['isIssued'] == true,
      totalAmount: _parseNum(json['totalAmount']),
      uom: json['uom']?.toString(),
      remarks: json['remarks']?.toString(),
      needDate: json['needDate']?.toString(),
      issuedBy: json['issuedBy']?.toString(),
      stockStatusId: json['stockStatus']?['id']?.toString(),
      stockStatusName: json['stockStatus']?['status']?.toString(),
      inventoryStatusId: json['inventoryStatus']?['id']?.toString(),
      inventoryStatusName: json['inventoryStatus']?['status']?.toString(),
      serialNumber: json['item']?['serialNumber'] == true,
    );
  }

}
