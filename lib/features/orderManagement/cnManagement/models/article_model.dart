class ArticleModel {
  final String id;
  final String articleCategoryId;
  final String articleCode;
  final String articleName;
  final String nameCode;
  final String? articleDescription;
  final String articleLocationId;
  final bool fragile;
  final bool cratingRequired;
  final double weightKg;
  final int pieces;
  final double? dimensionLength;
  final double? dimensionWidth;
  final double? dimensionHeight;
  final String? dimensionUom;
  final double? volumeCalculated;
  final String? volumeUom;
  final double? volumeWithoutPacking;
  final double? volumeWithPacking;
  final bool installationRequired;
  final bool deinstallationRequired;
  final double? deinstallationEffortHrs;
  final double? deinstallationCost;
  final double? installationEffortHrs;
  final double? installationCostPerUnit;
  final String? remarks;
  final bool isActive;

  ArticleModel({
    required this.id,
    required this.articleCategoryId,
    required this.articleCode,
    required this.articleName,
    required this.nameCode,
    this.articleDescription,
    required this.articleLocationId,
    required this.fragile,
    required this.cratingRequired,
    required this.weightKg,
    required this.pieces,
    this.dimensionLength,
    this.dimensionWidth,
    this.dimensionHeight,
    this.dimensionUom,
    this.volumeCalculated,
    this.volumeUom,
    this.volumeWithoutPacking,
    this.volumeWithPacking,
    required this.installationRequired,
    required this.deinstallationRequired,
    this.deinstallationEffortHrs,
    this.deinstallationCost,
    this.installationEffortHrs,
    this.installationCostPerUnit,
    this.remarks,
    required this.isActive,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: json['id']?.toString() ?? '',
      articleCategoryId: json['articleCategoryId']?.toString() ?? '',
      articleCode: json['articleCode']?.toString() ?? '',
      articleName: json['articleName']?.toString() ?? '',
      nameCode: json['nameCode']?.toString() ?? '',
      articleDescription: json['articleDescription']?.toString(),
      articleLocationId: json['articleLocationId']?.toString() ?? '',
      fragile: json['fragile'] ?? false,
      cratingRequired: json['cratingRequired'] ?? false,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0,
      pieces: json['pieces'] ?? 1,
      dimensionLength: (json['dimensionLength'] as num?)?.toDouble(),
      dimensionWidth: (json['dimensionWidth'] as num?)?.toDouble(),
      dimensionHeight: (json['dimensionHeight'] as num?)?.toDouble(),
      dimensionUom: json['dimensionUom']?.toString(),
      volumeCalculated: (json['volumeCalculated'] as num?)?.toDouble(),
      volumeUom: json['volumeUom']?.toString(),
      volumeWithoutPacking: (json['volumeWithoutPacking'] as num?)?.toDouble(),
      volumeWithPacking: (json['volumeWithPacking'] as num?)?.toDouble(),
      installationRequired: json['installationRequired'] ?? false,
      deinstallationRequired: json['deinstallationRequired'] ?? false,
      deinstallationEffortHrs: (json['deinstallationEffortHrs'] as num?)?.toDouble(),
      deinstallationCost: (json['deinstallationCost'] as num?)?.toDouble(),
      installationEffortHrs: (json['installationEffortHrs'] as num?)?.toDouble(),
      installationCostPerUnit: (json['installationCostPerUnit'] as num?)?.toDouble(),
      remarks: json['remarks']?.toString(),
      isActive: json['isActive'] ?? true,
    );
  }

  ArticleModel copyWith({
    String? id,
    String? articleCategoryId,
    String? articleCode,
    String? articleName,
    String? nameCode,
    String? articleDescription,
    String? articleLocationId,
    bool? fragile,
    bool? cratingRequired,
    double? weightKg,
    int? pieces,
    double? dimensionLength,
    double? dimensionWidth,
    double? dimensionHeight,
    String? dimensionUom,
    double? volumeCalculated,
    String? volumeUom,
    double? volumeWithoutPacking,
    double? volumeWithPacking,
    bool? installationRequired,
    bool? deinstallationRequired,
    double? deinstallationEffortHrs,
    double? deinstallationCost,
    double? installationEffortHrs,
    double? installationCostPerUnit,
    String? remarks,
    bool? isActive,
  }) {
    return ArticleModel(
      id: id ?? this.id,
      articleCategoryId: articleCategoryId ?? this.articleCategoryId,
      articleCode: articleCode ?? this.articleCode,
      articleName: articleName ?? this.articleName,
      nameCode: nameCode ?? this.nameCode,
      articleDescription: articleDescription ?? this.articleDescription,
      articleLocationId: articleLocationId ?? this.articleLocationId,
      fragile: fragile ?? this.fragile,
      cratingRequired: cratingRequired ?? this.cratingRequired,
      weightKg: weightKg ?? this.weightKg,
      pieces: pieces ?? this.pieces,
      dimensionLength: dimensionLength ?? this.dimensionLength,
      dimensionWidth: dimensionWidth ?? this.dimensionWidth,
      dimensionHeight: dimensionHeight ?? this.dimensionHeight,
      dimensionUom: dimensionUom ?? this.dimensionUom,
      volumeCalculated: volumeCalculated ?? this.volumeCalculated,
      volumeUom: volumeUom ?? this.volumeUom,
      volumeWithoutPacking: volumeWithoutPacking ?? this.volumeWithoutPacking,
      volumeWithPacking: volumeWithPacking ?? this.volumeWithPacking,
      installationRequired: installationRequired ?? this.installationRequired,
      deinstallationRequired: deinstallationRequired ?? this.deinstallationRequired,
      deinstallationEffortHrs: deinstallationEffortHrs ?? this.deinstallationEffortHrs,
      deinstallationCost: deinstallationCost ?? this.deinstallationCost,
      installationEffortHrs: installationEffortHrs ?? this.installationEffortHrs,
      installationCostPerUnit: installationCostPerUnit ?? this.installationCostPerUnit,
      remarks: remarks ?? this.remarks,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'articleCategoryId': articleCategoryId,
      'articleCode': articleCode,
      'articleName': articleName,
      'nameCode': nameCode,
      'articleDescription': articleDescription,
      'articleLocationId': articleLocationId,
      'fragile': fragile,
      'cratingRequired': cratingRequired,
      'weightKg': weightKg,
      'pieces': pieces,
      'dimensionLength': dimensionLength,
      'dimensionWidth': dimensionWidth,
      'dimensionHeight': dimensionHeight,
      'dimensionUom': dimensionUom,
      'volumeCalculated': volumeCalculated,
      'volumeUom': volumeUom,
      'volumeWithoutPacking': volumeWithoutPacking,
      'volumeWithPacking': volumeWithPacking,
      'installationRequired': installationRequired,
      'deinstallationRequired': deinstallationRequired,
      'deinstallationEffortHrs': deinstallationEffortHrs,
      'deinstallationCost': deinstallationCost,
      'installationEffortHrs': installationEffortHrs,
      'installationCostPerUnit': installationCostPerUnit,
      'remarks': remarks,
      'isActive': isActive,
    };
  }
}

class ArticleItem {
  final String id;
  final String articleName;
  final String articleCode;
  final String articleCategory;
  final String articleLocation;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final bool packingRequired;
  final ArticleModel? details;

  ArticleItem({
    required this.id,
    required this.articleName,
    required this.articleCode,
    required this.articleCategory,
    required this.articleLocation,
    this.quantity = 1,
    this.unitPrice = 0,
    this.totalPrice = 0,
    this.packingRequired = false,
    this.details,
  });

  ArticleItem copyWith({
    String? id,
    String? articleName,
    String? articleCode,
    String? articleCategory,
    String? articleLocation,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
    bool? packingRequired,
    ArticleModel? details,
  }) {
    return ArticleItem(
      id: id ?? this.id,
      articleName: articleName ?? this.articleName,
      articleCode: articleCode ?? this.articleCode,
      articleCategory: articleCategory ?? this.articleCategory,
      articleLocation: articleLocation ?? this.articleLocation,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      packingRequired: packingRequired ?? this.packingRequired,
      details: details ?? this.details,
    );
  }
}