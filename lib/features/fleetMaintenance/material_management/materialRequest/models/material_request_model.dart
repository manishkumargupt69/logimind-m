class MaterialRequestModel {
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
  final String? companyName;
  final String? companyNameCode;
  final String? vehicleTypeName;

  MaterialRequestModel({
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
    this.companyName,
    this.companyNameCode,
    this.vehicleTypeName,
  });

  static num? _parseNum(dynamic val) {
    if (val == null) return null;
    if (val is num) return val;
    return num.tryParse(val.toString());
  }

  factory MaterialRequestModel.fromJson(Map<String, dynamic> json) {
    return MaterialRequestModel(
      id: (json['id'] ?? '').toString(),
      mrNumber: (json['mrNumber'] ?? '').toString(),
      mrDate: json['mrDate']?.toString(),
      requestType: json['requestType']?.toString(),
      vehicleId: json['vehicleId']?.toString(),
      vehicleNumber: (json['vehicleNumber'] ?? json['vehicle']?['vehicleNumber'] ?? json['vehicleType']?['vehicleTypeName'] ?? json['vehicleType']?['nameCode'])?.toString(),
      employeeId: json['employeeId']?.toString(),
      statusId: json['statusId']?.toString(),
      jobSheetId: json['jobSheetId']?.toString(),
      remarks: json['remarks']?.toString(),
      submit: json['submit'] == true,
      branchId: json['branchId']?.toString(),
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
      companyName: json['company']?['name']?.toString(),
      companyNameCode: json['company']?['nameCode']?.toString(),
      vehicleTypeName: json['vehicleType']?['vehicleTypeName']?.toString(),
    );
  }
}
