class ConsignmentData {
  String? id;
  String? docType;
  String? docNumber;
  String? status;
  String? receiptDate;
  String? sourceBranchName;
  String? destinationBranchName;
  bool? damage;
  String? damageRemarks;
  String? customerName;
  String? customerCode;

  String? consignorName;
  String? consignorMobile;
  String? consignorEmail;
  String? consignorAddress;

  String? consigneeName;
  String? consigneeMobile;
  String? consigneeEmail;
  String? consigneeAddress;

  num? totalPackages;
  num? totalWeight;
  num? totalVolume;

  ConsignmentData({
    this.id,
    this.docType,
    this.docNumber,
    this.status,
    this.receiptDate,
    this.sourceBranchName,
    this.destinationBranchName,
    this.damage,
    this.damageRemarks,
    this.customerName,
    this.customerCode,
    this.consignorName,
    this.consignorMobile,
    this.consignorEmail,
    this.consignorAddress,
    this.consigneeName,
    this.consigneeMobile,
    this.consigneeEmail,
    this.consigneeAddress,
    this.totalPackages,
    this.totalWeight,
    this.totalVolume,
  });

  static num? _parseNum(dynamic val) {
    if (val == null) return null;
    if (val is num) return val;
    return num.tryParse(val.toString());
  }

  ConsignmentData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    docType = json['docType'];
    docNumber = json['docNumber'];
    status = json['status'];
    receiptDate = json['receiptDate'];
    sourceBranchName = json['sourceBranchName'];
    destinationBranchName = json['destinationBranchName'];
    damage = json['damage'];
    damageRemarks = json['damageRemarks'];
    customerName = json['customerName'];
    customerCode = json['customerCode'];
    consignorName = json['consignorName'];
    consignorMobile = json['consignorMobile'];
    consignorEmail = json['consignorEmail'];
    consignorAddress = json['consignorAddress'];
    consigneeName = json['consigneeName'];
    consigneeMobile = json['consigneeMobile'];
    consigneeEmail = json['consigneeEmail'];
    consigneeAddress = json['consigneeAddress'];
    totalPackages = _parseNum(json['totalPackages']);
    totalWeight = _parseNum(json['totalWeight']);
    totalVolume = _parseNum(json['totalVolume']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['docType'] = docType;
    data['docNumber'] = docNumber;
    data['status'] = status;
    data['receiptDate'] = receiptDate;
    data['sourceBranchName'] = sourceBranchName;
    data['destinationBranchName'] = destinationBranchName;
    data['damage'] = damage;
    data['damageRemarks'] = damageRemarks;
    data['customerName'] = customerName;
    data['customerCode'] = customerCode;
    data['consignorName'] = consignorName;
    data['consignorMobile'] = consignorMobile;
    data['consignorEmail'] = consignorEmail;
    data['consignorAddress'] = consignorAddress;
    data['consigneeName'] = consigneeName;
    data['consigneeMobile'] = consigneeMobile;
    data['consigneeEmail'] = consigneeEmail;
    data['consigneeAddress'] = consigneeAddress;
    data['totalPackages'] = totalPackages;
    data['totalWeight'] = totalWeight;
    data['totalVolume'] = totalVolume;
    return data;
  }
}
