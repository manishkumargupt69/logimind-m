class HubLoadingResponse {
  final List<HubLoadingItem>? data;
  final int? totalRecords;

  HubLoadingResponse({this.data, this.totalRecords});

  factory HubLoadingResponse.fromJson(Map<String, dynamic> json) {
    final list = json['data'] is List
        ? json['data'] as List
        : (json['data'] is Map ? json['data']['data'] as List? : null);
    return HubLoadingResponse(
      data: list?.map((e) => HubLoadingItem.fromJson(e)).toList(),
      totalRecords: (json['totalRecords'] as num?)?.toInt() ??
          (json['data'] is Map ? (json['data']['totalRecords'] as num?)?.toInt() : null),
    );
  }
}

class HubLoadingItem {
  final String? id;
  final String? docNumber;
  final String? fcNumber;
  final String? ghuName;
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
  final double? totalVolume;
  final double? totalWeight;
  final List<HubLoadingTransaction>? transactions;
  final LocationInfo? branch;
  final LocationInfo? nextLocation;

  HubLoadingItem({
    this.id,
    this.docNumber,
    this.fcNumber,
    this.ghuName,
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
    final rawTransactions = json['transactions'] as List?;
    final docNum = json['docNumber']?.toString();
    final docTp = json['docType']?.toString();
    final brName = json['branch']?['nameCode']?.toString();
    final nextLoc = json['nextLocation']?['nameCode']?.toString();
    final itemId = json['id']?.toString();
    final custName = json['customerName']?.toString();
    final cName = json['consignorName']?.toString();
    final ceName = json['consigneeName']?.toString();
    final cAddr = json['consignorAddress']?.toString();
    final ceAddr = json['consigneeAddress']?.toString();
    final srcBranch = json['sourceBranchName']?.toString();
    final destBranch = json['destinationBranchName']?.toString();
    final pkgs = (json['totalPackages'] as num?)?.toInt();
    final totWt = (json['totalWeight'] as num?)?.toDouble();
    final totVol = (json['totalVolume'] as num?)?.toDouble();

    List<HubLoadingTransaction> parsedTxns = [];
    if (rawTransactions != null && rawTransactions.isNotEmpty) {
      parsedTxns = rawTransactions
          .map((e) => HubLoadingTransaction.fromJson(
                e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e),
                docNumber: docNum,
                docType: docTp,
                branchName: brName,
                nextLocationName: nextLoc,
                hubCnInvId: itemId,
                customerName: custName,
                consignorName: cName,
                consigneeName: ceName,
                consignorAddress: cAddr,
                consigneeAddress: ceAddr,
                sourceBranchName: srcBranch,
                destinationBranchName: destBranch,
                totalPackages: pkgs,
                parentTotalWeight: totWt,
                parentTotalVolume: totVol,
              ))
          .toList();
    } else {
      // Fallback if item has no transaction array
      parsedTxns.add(HubLoadingTransaction(
        id: itemId ?? '',
        packageNumber: json['ghuName'] ?? docNum ?? '',
        weight: totWt,
        volume: totVol,
        scan: json['scan'] == true,
        damage: json['damage'] == true,
        damageRemarks: json['damageRemarks']?.toString(),
        activityType: 'receipt',
        remarks: null,
        bayNumberId: null,
        docNumber: docNum,
        docType: docTp,
        branchName: brName,
        nextLocationName: nextLoc,
        hubCnInvId: itemId,
        customerName: custName,
        consignorName: cName,
        consigneeName: ceName,
        consignorAddress: cAddr,
        consigneeAddress: ceAddr,
        sourceBranchName: srcBranch,
        destinationBranchName: destBranch,
        totalPackages: pkgs,
        parentTotalWeight: totWt,
        parentTotalVolume: totVol,
      ));
    }

    return HubLoadingItem(
      id: itemId,
      docNumber: docNum,
      fcNumber: json['fcNumber']?.toString(),
      ghuName: json['ghuName']?.toString(),
      docType: docTp,
      scan: json['scan'] == true,
      damage: json['damage'] == true,
      damageRemarks: json['damageRemarks']?.toString(),
      customerName: custName,
      consignorName: cName,
      consigneeName: ceName,
      consignorAddress: cAddr,
      consigneeAddress: ceAddr,
      sourceBranchName: srcBranch,
      destinationBranchName: destBranch,
      totalPackages: pkgs,
      totalVolume: totVol,
      totalWeight: totWt,
      transactions: parsedTxns,
      branch: json['branch'] != null ? LocationInfo.fromJson(json['branch']) : null,
      nextLocation: json['nextLocation'] != null ? LocationInfo.fromJson(json['nextLocation']) : null,
    );
  }
}

class HubLoadingTransaction {
  final String id;
  final String? packageNumber;
  final double? weight;
  final double? volume;
  final bool scan;
  final bool damage;
  final String? damageRemarks;
  final String? activityType;
  final String? remarks;
  final String? bayNumberId;
  final String? docNumber;
  final String? docType;
  final String? branchName;
  final String? nextLocationName;
  final String? hubCnInvId;
  final String? customerName;
  final String? consignorName;
  final String? consigneeName;
  final String? consignorAddress;
  final String? consigneeAddress;
  final String? sourceBranchName;
  final String? destinationBranchName;
  final int? totalPackages;
  final double? parentTotalWeight;
  final double? parentTotalVolume;

  HubLoadingTransaction({
    required this.id,
    this.packageNumber,
    this.weight,
    this.volume,
    this.scan = false,
    this.damage = false,
    this.damageRemarks,
    this.activityType,
    this.remarks,
    this.bayNumberId,
    this.docNumber,
    this.docType,
    this.branchName,
    this.nextLocationName,
    this.hubCnInvId,
    this.customerName,
    this.consignorName,
    this.consigneeName,
    this.consignorAddress,
    this.consigneeAddress,
    this.sourceBranchName,
    this.destinationBranchName,
    this.totalPackages,
    this.parentTotalWeight,
    this.parentTotalVolume,
  });

  factory HubLoadingTransaction.fromJson(
    Map<String, dynamic> json, {
    String? docNumber,
    String? docType,
    String? branchName,
    String? nextLocationName,
    String? hubCnInvId,
    String? customerName,
    String? consignorName,
    String? consigneeName,
    String? consignorAddress,
    String? consigneeAddress,
    String? sourceBranchName,
    String? destinationBranchName,
    int? totalPackages,
    double? parentTotalWeight,
    double? parentTotalVolume,
  }) {
    final txnId = json['id']?.toString() ?? '${hubCnInvId ?? ""}_${json['packageNumber'] ?? ""}';
    return HubLoadingTransaction(
      id: txnId,
      packageNumber: json['packageNumber']?.toString(),
      weight: (json['weight'] as num?)?.toDouble() ?? parentTotalWeight,
      volume: (json['volume'] as num?)?.toDouble() ?? parentTotalVolume,
      scan: json['scan'] == true,
      damage: json['damage'] == true,
      damageRemarks: json['damageRemarks']?.toString(),
      activityType: json['activityType']?.toString(),
      remarks: json['remarks']?.toString(),
      bayNumberId: json['bayNumberId']?.toString(),
      docNumber: docNumber,
      docType: docType,
      branchName: branchName,
      nextLocationName: nextLocationName,
      hubCnInvId: hubCnInvId,
      customerName: customerName,
      consignorName: consignorName,
      consigneeName: consigneeName,
      consignorAddress: consignorAddress,
      consigneeAddress: consigneeAddress,
      sourceBranchName: sourceBranchName,
      destinationBranchName: destinationBranchName,
      totalPackages: totalPackages,
      parentTotalWeight: parentTotalWeight,
      parentTotalVolume: parentTotalVolume,
    );
  }

  String get status {
    if (damage) return 'Damaged';
    if (scan) return 'Scanned';
    return 'Eligible';
  }
}

class LocationInfo {
  final String? nameCode;

  LocationInfo({this.nameCode});

  factory LocationInfo.fromJson(Map<String, dynamic> json) {
    return LocationInfo(
      nameCode: json['nameCode']?.toString(),
    );
  }
}
