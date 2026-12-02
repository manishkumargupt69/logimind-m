class DeConsolidationItem {
  final String id;
  final String fcId;
  final String fcNumber;
  final String cnNumber;
  final String ghuNumber;
  final String ghuName;
  final String? inputType;
  final String? origin;
  final String? originCode;
  final String? destination;
  final String? destinationCode;
  final String? branchId;
  final String? destnation;
  final String? outputGHUType;
  final String? outputGHUNumber;
  final String? fcDate;
  final num? quantity;
  final num? weight;
  final num? volume;
  final num? totalWeight;
  final num? totalVolume;
  final num? originalPackageCount;
  final num? deconsolidatedPackageCount;
  final num? remainingPackageCount;
  final String? deconsolidationStatus;
  bool scan;
  bool damage;
  final List<dynamic> details;
  final List<dynamic> gcs;
  final Map<String, dynamic> rawJson;

  DeConsolidationItem({
    required this.id,
    this.fcId = '',
    this.fcNumber = '',
    this.cnNumber = '',
    this.ghuNumber = '',
    this.ghuName = '',
    this.inputType,
    this.origin,
    this.originCode,
    this.destination,
    this.destinationCode,
    this.branchId,
    this.destnation,
    this.outputGHUType,
    this.outputGHUNumber,
    this.fcDate,
    this.quantity,
    this.weight,
    this.volume,
    this.totalWeight,
    this.totalVolume,
    this.originalPackageCount,
    this.deconsolidatedPackageCount,
    this.remainingPackageCount,
    this.deconsolidationStatus,
    this.scan = false,
    this.damage = false,
    this.details = const [],
    this.gcs = const [],
    required this.rawJson,
  });

  factory DeConsolidationItem.fromJson(
    Map<String, dynamic> json, {
    String? parentFcId,
    String? parentFcNumber,
  }) {
    final isScanned = json['scan'] == true;
    final isDamaged = json['damage'] == true;
    final dest = json['destination']?.toString() ??
        json['nextLocationName']?.toString() ??
        json['destnation']?.toString();
    final destCode = json['destinationCode']?.toString() ??
        json['nextLocationCode']?.toString() ??
        json['destnationCode']?.toString();

    return DeConsolidationItem(
      id: json['id']?.toString() ?? '',
      fcId: json['fcId']?.toString() ?? parentFcId ?? '',
      fcNumber: json['fcNumber']?.toString() ?? parentFcNumber ?? '',
      cnNumber: json['cnNumber']?.toString() ??
          json['gcNumber']?.toString() ??
          json['docNumber']?.toString() ??
          '',
      ghuNumber: json['ghuNumber']?.toString() ??
          json['packageNumber']?.toString() ??
          json['serialNo']?.toString() ??
          json['ghuSrNo']?.toString() ??
          json['ghuCode']?.toString() ??
          json['outputGHUNumber']?.toString() ??
          '',
      ghuName: json['ghuName']?.toString() ?? '',
      inputType: json['inputType']?.toString(),
      origin: json['origin']?.toString(),
      originCode: json['originCode']?.toString(),
      destination: dest,
      destinationCode: destCode,
      branchId: json['branchId']?.toString(),
      destnation: dest,
      outputGHUType: json['outputGHUType']?.toString(),
      outputGHUNumber: json['outputGHUNumber']?.toString(),
      fcDate: json['fcDate']?.toString(),
      quantity: json['quantity'] as num?,
      weight: (json['totalWeight'] ?? json['weight']) as num?,
      volume: (json['totalVolume'] ?? json['volume']) as num?,
      totalWeight: (json['totalWeight'] ?? json['weight']) as num?,
      totalVolume: (json['totalVolume'] ?? json['volume']) as num?,
      originalPackageCount: json['originalPackageCount'] as num?,
      deconsolidatedPackageCount: json['deconsolidatedPackageCount'] as num?,
      remainingPackageCount: json['remainingPackageCount'] as num?,
      deconsolidationStatus: json['deconsolidationStatus']?.toString(),
      scan: isScanned,
      damage: isDamaged,
      details: (json['details'] as List?) ?? [],
      gcs: (json['gcs'] as List?) ?? [],
      rawJson: json,
    );
  }

  Map<String, dynamic> toJson() {
    final map = Map<String, dynamic>.from(rawJson);
    map['scan'] = scan;
    map['damage'] = damage;
    return map;
  }
}
