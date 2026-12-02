class HubLoadingResponse {
  final List<HubLoadingItem>? data;
  final int? totalRecords;

  HubLoadingResponse({this.data, this.totalRecords});

  factory HubLoadingResponse.fromJson(Map<String, dynamic> json) {
    return HubLoadingResponse(
      data: (json['data'] as List?)?.map((e) => HubLoadingItem.fromJson(e)).toList(),
      totalRecords: (json['totalRecords'] as num?)?.toInt(),
    );
  }
}

class HubLoadingItem {
  final String? id;
  final String? docNumber;
  final String? docType;
  final bool? scan;
  final bool? damage;
  final String? damageRemarks;
  final String? customerName;
  final String? consignorName;
  final String? consigneeName;
  final String? consignorAddress;
  final String? consigneeAddress;
  final String? sourceBranchName;
  final String? destinationBranchName;
  final int? totalPackages;
  final int? totalVolume;
  final int? totalWeight;
  final List<HubLoadingTransaction>? transactions;
  final LocationInfo? branch;
  final LocationInfo? nextLocation;

  HubLoadingItem({
    this.id,
    this.docNumber,
    this.docType,
    this.scan,
    this.damage,
    this.damageRemarks,
    this.customerName,
    this.consignorName,
    this.consigneeName,
    this.consignorAddress,
    this.consigneeAddress,
    this.sourceBranchName,
    this.destinationBranchName,
    this.totalPackages,
    this.totalVolume,
    this.totalWeight,
    this.transactions,
    this.branch,
    this.nextLocation,
  });

  factory HubLoadingItem.fromJson(Map<String, dynamic> json) {
    return HubLoadingItem(
      id: json['id'],
      docNumber: json['docNumber'],
      docType: json['docType'],
      scan: json['scan'],
      damage: json['damage'],
      damageRemarks: json['damageRemarks'],
      customerName: json['customerName'],
      consignorName: json['consignorName'],
      consigneeName: json['consigneeName'],
      consignorAddress: json['consignorAddress'],
      consigneeAddress: json['consigneeAddress'],
      sourceBranchName: json['sourceBranchName'],
      destinationBranchName: json['destinationBranchName'],
      totalPackages: (json['totalPackages'] as num?)?.toInt(),
      totalVolume: (json['totalVolume'] as num?)?.toInt(),
      totalWeight: (json['totalWeight'] as num?)?.toInt(),
      transactions: (json['transactions'] as List?)
          ?.map((e) => HubLoadingTransaction.fromJson(
                e,
                json['docNumber'],
                json['branch']?['nameCode'],
                json['nextLocation']?['nameCode'],
                json['id'],
                json['customerName'],
                json['consignorName'],
                json['consigneeName'],
                json['sourceBranchName'],
                json['destinationBranchName'],
                (json['totalPackages'] as num?)?.toInt(),
                (json['totalWeight'] as num?)?.toInt(),
                (json['totalVolume'] as num?)?.toInt(),
              ))
          .toList(),
      branch: json['branch'] != null ? LocationInfo.fromJson(json['branch']) : null,
      nextLocation: json['nextLocation'] != null ? LocationInfo.fromJson(json['nextLocation']) : null,
    );
  }
}

class HubLoadingTransaction {
  final String? id;
  final String? packageNumber;
  final int? weight;
  final int? volume;
  final bool? scan;
  final bool? damage;
  final String? damageRemarks;
  final String? activityType;
  final String? remarks;
  final String? docNumber;
  final String? branchName;
  final String? nextLocationName;
  final String? hubCnInvId;
  final String? customerName;
  final String? consignorName;
  final String? consigneeName;
  final String? sourceBranchName;
  final String? destinationBranchName;
  final int? totalPackages;
  final int? parentTotalWeight;
  final int? parentTotalVolume;

  HubLoadingTransaction({
    this.id,
    this.packageNumber,
    this.weight,
    this.volume,
    this.scan,
    this.damage,
    this.damageRemarks,
    this.activityType,
    this.remarks,
    this.docNumber,
    this.branchName,
    this.nextLocationName,
    this.hubCnInvId,
    this.customerName,
    this.consignorName,
    this.consigneeName,
    this.sourceBranchName,
    this.destinationBranchName,
    this.totalPackages,
    this.parentTotalWeight,
    this.parentTotalVolume,
  });

  factory HubLoadingTransaction.fromJson(
    Map<String, dynamic> json,
    String? docNumber,
    String? branchName,
    String? nextLocationName,
    String? hubCnInvId,
    String? customerName,
    String? consignorName,
    String? consigneeName,
    String? sourceBranchName,
    String? destinationBranchName,
    int? totalPackages,
    int? parentTotalWeight,
    int? parentTotalVolume,
  ) {
    return HubLoadingTransaction(
      id: json['id'],
      packageNumber: json['packageNumber'],
      weight: (json['weight'] as num?)?.toInt(),
      volume: (json['volume'] as num?)?.toInt(),
      scan: json['scan'],
      damage: json['damage'],
      damageRemarks: json['damageRemarks'],
      activityType: json['activityType'],
      remarks: json['remarks'],
      docNumber: docNumber,
      branchName: branchName,
      nextLocationName: nextLocationName,
      hubCnInvId: hubCnInvId,
      customerName: customerName,
      consignorName: consignorName,
      consigneeName: consigneeName,
      sourceBranchName: sourceBranchName,
      destinationBranchName: destinationBranchName,
      totalPackages: totalPackages,
      parentTotalWeight: parentTotalWeight,
      parentTotalVolume: parentTotalVolume,
    );
  }

  String get status {
    if (damage == true) return 'Damaged';
    if (scan == true) return 'Scanned';
    return 'Eligible';
  }
}

class LocationInfo {
  final String? nameCode;

  LocationInfo({this.nameCode});

  factory LocationInfo.fromJson(Map<String, dynamic> json) {
    return LocationInfo(
      nameCode: json['nameCode'],
    );
  }
}
