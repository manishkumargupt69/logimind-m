class DepsModel {
  final String id;
  final String depsCaseNumber;
  final String? cnId;
  final String? bookingRequestId;
  final String? depsCaseStatusId;
  final String? bookingBranchId;
  final String? deliveryBranchId;
  final String? customerId;
  final String? consignorId;
  final String? consignorName;
  final String? consigneeId;
  final String? consigneeName;
  final num totalClaimAmount;
  final num totalSettledAmount;
  final int totalIncidents;
  final String? remarks;
  final String? bookingNo;
  final String? gcNumber;
  final String? status;
  final String? bookingBranch;
  final String? deliveryBranch;
  final String? customer;
  final String? consignor;
  final String? consignee;
  final String? createdAt;

  DepsModel({
    required this.id,
    required this.depsCaseNumber,
    this.cnId,
    this.bookingRequestId,
    this.depsCaseStatusId,
    this.bookingBranchId,
    this.deliveryBranchId,
    this.customerId,
    this.consignorId,
    this.consignorName,
    this.consigneeId,
    this.consigneeName,
    this.totalClaimAmount = 0,
    this.totalSettledAmount = 0,
    this.totalIncidents = 0,
    this.remarks,
    this.bookingNo,
    this.gcNumber,
    this.status,
    this.bookingBranch,
    this.deliveryBranch,
    this.customer,
    this.consignor,
    this.consignee,
    this.createdAt,
  });

  factory DepsModel.fromJson(Map<String, dynamic> json) {
    return DepsModel(
      id: json['id']?.toString() ?? '',
      depsCaseNumber: json['depsCaseNumber']?.toString() ?? '',
      cnId: json['cnId']?.toString(),
      bookingRequestId: json['bookingRequestId']?.toString(),
      depsCaseStatusId: json['depsCaseStatusId']?.toString(),
      bookingBranchId: json['bookingBranchId']?.toString(),
      deliveryBranchId: json['deliveryBranchId']?.toString(),
      customerId: json['customerId']?.toString(),
      consignorId: json['consignorId']?.toString(),
      consignorName: json['consignorName']?.toString(),
      consigneeId: json['consigneeId']?.toString(),
      consigneeName: json['consigneeName']?.toString(),
      totalClaimAmount: json['totalClaimAmount'] ?? 0,
      totalSettledAmount: json['totalSettledAmount'] ?? 0,
      totalIncidents: json['totalIncidents'] ?? 0,
      remarks: json['remarks']?.toString(),
      bookingNo: json['bookingRequest']?['bookingNo']?.toString(),
      gcNumber: json['cn']?['gcNumber']?.toString(),
      status: json['depsCaseStatus']?['codeValue']?.toString(),
      bookingBranch: json['bookingBranch']?['nameCode']?.toString(),
      deliveryBranch: json['deliveryBranch']?['nameCode']?.toString(),
      customer: json['customer']?['nameCode']?.toString(),
      consignor: json['consignor']?['nameCode']?.toString(),
      consignee: json['consignee']?['nameCode']?.toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }
}
