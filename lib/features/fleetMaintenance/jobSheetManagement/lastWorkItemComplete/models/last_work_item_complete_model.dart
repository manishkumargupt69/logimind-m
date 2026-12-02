class LastWorkItemCompleteResponse {
  final String status;
  final String message;
  final LastWorkItemData? data;

  LastWorkItemCompleteResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory LastWorkItemCompleteResponse.fromJson(Map<String, dynamic> json) {
    return LastWorkItemCompleteResponse(
      status: json['status']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      data: json['data'] != null ? LastWorkItemData.fromJson(json['data']) : null,
    );
  }
}

class LastWorkItemData {
  final List<LastWorkItemCompleteModel> data;
  final int total;
  final int page;
  final int limit;

  LastWorkItemData({
    required this.data,
    required this.total,
    required this.page,
    required this.limit,
  });

  factory LastWorkItemData.fromJson(Map<String, dynamic> json) {
    var list = json['data'] as List? ?? [];
    return LastWorkItemData(
      data: list.map((i) => LastWorkItemCompleteModel.fromJson(i)).toList(),
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
    );
  }
}

class LastWorkItemCompleteModel {
  final String id;
  final String? jobSheetId;
  final String? workShopType;
  final String? workShopVendor;
  final String? workItemId;
  final double? kmReading;
  final String? currentDate;
  final String? vehicleNumber;
  final String? vehicleId;
  final dynamic nextServiceKm;
  final String? remarks;
  final String? jobSheetNumber;
  final String? workItemName;

  LastWorkItemCompleteModel({
    required this.id,
    this.jobSheetId,
    this.workShopType,
    this.workShopVendor,
    this.workItemId,
    this.kmReading,
    this.currentDate,
    this.vehicleNumber,
    this.vehicleId,
    this.nextServiceKm,
    this.remarks,
    this.jobSheetNumber,
    this.workItemName,
  });

  factory LastWorkItemCompleteModel.fromJson(Map<String, dynamic> json) {
    return LastWorkItemCompleteModel(
      id: json['id']?.toString() ?? '',
      jobSheetId: json['jobSheetId']?.toString(),
      workShopType: json['workShopType']?.toString(),
      workShopVendor: json['workShopVendor']?.toString(),
      workItemId: json['workItemId']?.toString(),
      kmReading: double.tryParse(json['kmReading']?.toString() ?? ''),
      currentDate: json['currentDate']?.toString(),
      vehicleNumber: json['vehicleNumber']?.toString(),
      vehicleId: json['vehicleId']?.toString(),
      nextServiceKm: json['nextServiceKm'],
      remarks: json['remarks']?.toString(),
      jobSheetNumber: json['jobSheet']?['jobSheetNumber']?.toString(),
      workItemName: json['workItem']?['itemName']?.toString(),
    );
  }
}
