import 'package:transportation/core/constants/uom_enums.dart';

class ConsolidationGhuDetail {
  final String id;
  final String ghuid;
  final String ghuCode;
  final String ghuName;
  final String? ghuDescription;
  final String? ghuSrNo;
  final List<String> labelSerials;
  final num? quantity;
  final num? weight;
  final num? totalWeight;
  final num? volume;
  final num? totalVolume;
  final String? weightUom;
  final String? volumeUom;
  String? parentGcNumber;
  String? parentGcId;
  String? parentDocType;
  String? parentCustomerName;
  String? parentConsignorName;
  String? parentConsigneeName;
  String? parentNextLocationName;
  String? parentNextLocationCode;
  String? parentStatus;
  bool scan;
  bool damage;
  int depsCount;

  ConsolidationGhuDetail({
    required this.id,
    required this.ghuid,
    required this.ghuCode,
    required this.ghuName,
    this.ghuDescription,
    this.ghuSrNo,
    this.labelSerials = const [],
    this.quantity,
    this.weight,
    this.totalWeight,
    this.volume,
    this.totalVolume,
    this.weightUom,
    this.volumeUom,
    this.parentGcNumber,
    this.parentGcId,
    this.parentDocType,
    this.parentCustomerName,
    this.parentConsignorName,
    this.parentConsigneeName,
    this.parentNextLocationName,
    this.parentNextLocationCode,
    this.parentStatus,
    this.scan = false,
    this.damage = false,
    this.depsCount = 0,
  });

  /// Returns unit weight per package. Falls back to calculating totalWeight / quantity if weight is missing.
  num get unitWeight {
    if (weight != null && weight! > 0) return _cleanNum(weight!);
    final qty = (quantity != null && quantity! > 0) ? quantity! : 1;
    if (totalWeight != null && totalWeight! > 0) {
      return _cleanNum(totalWeight! / qty);
    }
    return 0;
  }

  /// Returns unit volume per package. Falls back to calculating totalVolume / quantity if volume is missing.
  num get unitVolume {
    if (volume != null && volume! > 0) return _cleanNum(volume!);
    final qty = (quantity != null && quantity! > 0) ? quantity! : 1;
    if (totalVolume != null && totalVolume! > 0) {
      return _cleanNum(totalVolume! / qty);
    }
    return 0;
  }

  /// Returns unit weight normalized to base KG according to incoming [weightUom].
  num get baseUnitWeightKg {
    final w = unitWeight;
    if (w <= 0) return 0;
    final source = WeightUnit.fromIncomingUom(weightUom, fallback: WeightUnit.kg);
    return w * source.toBaseKg;
  }

  /// Returns unit volume normalized to base CFT according to incoming [volumeUom].
  num get baseUnitVolumeCft {
    final v = unitVolume;
    if (v <= 0) return 0;
    final source = VolumeUnit.fromIncomingUom(volumeUom, fallback: VolumeUnit.cft);
    return v * source.toBaseCft;
  }

  /// Returns total weight across all packages in this detail.
  num get effectiveTotalWeight {
    if (totalWeight != null && totalWeight! > 0) return totalWeight!;
    if (weight != null && weight! > 0) {
      final qty = (quantity != null && quantity! > 0) ? quantity! : 1;
      return weight! * qty;
    }
    return 0;
  }

  /// Returns total volume across all packages in this detail.
  num get effectiveTotalVolume {
    if (totalVolume != null && totalVolume! > 0) return totalVolume!;
    if (volume != null && volume! > 0) {
      final qty = (quantity != null && quantity! > 0) ? quantity! : 1;
      return volume! * qty;
    }
    return 0;
  }

  static num _cleanNum(num value) {
    if (value == value.roundToDouble()) {
      return value.toInt();
    }
    return double.parse(value.toStringAsFixed(2));
  }

  /// Returns the labelSerial / ghuSrNo if available, otherwise falls back to ghuCode.
  String get displayPackageNumber {
    if (ghuSrNo != null && ghuSrNo!.trim().isNotEmpty) {
      return ghuSrNo!.trim();
    }
    if (labelSerials.isNotEmpty && labelSerials.first.trim().isNotEmpty) {
      return labelSerials.first.trim();
    }
    return ghuCode;
  }

  static String _extractSerialString(dynamic item) {
    if (item == null) return '';
    if (item is Map) {
      return (item['serialNo'] ??
              item['labelSerial'] ??
              item['serialNumber'] ??
              item['serial'] ??
              item['packageNumber'] ??
              item['number'] ??
              '')
          .toString()
          .trim();
    }
    return item.toString().trim();
  }

  static List<String> extractLabelSerials(Map<String, dynamic> json) {
    final raw = json['labelSerials'];
    if (raw is List && raw.isNotEmpty) {
      return raw
          .map(_extractSerialString)
          .where((s) => s.isNotEmpty && s != 'null')
          .toList();
    }
    return const [];
  }

  factory ConsolidationGhuDetail.fromJson(Map<String, dynamic> json) {
    final parsedSerials = extractLabelSerials(json);
    final explicitSrNo = json['ghuSrNo']?.toString().trim();
    final effectiveSrNo = (explicitSrNo != null && explicitSrNo.isNotEmpty && explicitSrNo != 'null')
        ? explicitSrNo
        : (parsedSerials.isNotEmpty ? parsedSerials.first : null);

    int count = 0;
    if (json['depsCount'] is num) {
      count = (json['depsCount'] as num).toInt();
    } else if (json['damage'] == true) {
      count = 1;
    }

    return ConsolidationGhuDetail(
      id: json['id']?.toString() ?? '',
      ghuid: json['ghuid']?.toString() ?? '',
      ghuCode: json['ghuCode']?.toString() ?? '',
      ghuName: json['ghuName']?.toString() ?? '',
      ghuDescription: json['ghuDescription']?.toString(),
      ghuSrNo: effectiveSrNo,
      labelSerials: parsedSerials,
      quantity: json['quantity'] as num?,
      weight: (json['weight'] ?? json['unitWeight']) as num?,
      totalWeight: json['totalWeight'] as num?,
      volume: (json['volume'] ?? json['unitVolume']) as num?,
      totalVolume: json['totalVolume'] as num?,
      weightUom: json['weightUom']?.toString() ??
          json['uom']?.toString() ??
          json['loadWeightUom']?.toString(),
      volumeUom: json['volumeUom']?.toString(),
      parentGcNumber: json['parentGcNumber']?.toString(),
      parentGcId: json['parentGcId']?.toString(),
      parentDocType: json['parentDocType']?.toString(),
      parentCustomerName: json['parentCustomerName']?.toString(),
      parentConsignorName: json['parentConsignorName']?.toString(),
      parentConsigneeName: json['parentConsigneeName']?.toString(),
      parentNextLocationName: json['parentNextLocationName']?.toString(),
      parentNextLocationCode: json['parentNextLocationCode']?.toString(),
      parentStatus: json['parentStatus']?.toString(),
      scan: json['scan'] == true,
      damage: json['damage'] == true || count > 0,
      depsCount: count,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ghuid': ghuid,
      'ghuCode': ghuCode,
      'ghuName': ghuName,
      'ghuDescription': ghuDescription,
      'ghuSrNo': ghuSrNo,
      'labelSerials': labelSerials,
      'quantity': quantity,
      'weight': weight,
      'totalWeight': totalWeight,
      'volume': volume,
      'totalVolume': totalVolume,
      'weightUom': weightUom,
      'volumeUom': volumeUom,
      'parentGcNumber': parentGcNumber,
      'parentGcId': parentGcId,
      'parentDocType': parentDocType,
      'scan': scan,
      'damage': damage,
      'depsCount': depsCount,
    };
  }
}

class ConsolidationGc {
  final String gcId;
  final String gcNumber;
  final String? docType;
  final String? docNumber;
  final String? branchId;
  final String? nextLocationId;
  final String? nextLocationName;
  final String? nextLocationCode;
  final String? status;
  final int? totalPackages;
  final num? totalWeight;
  final num? totalVolume;
  final String? weightUom;
  final String? volumeUom;
  final String? customerName;
  final String? consignorName;
  final String? consigneeName;
  bool scan;
  bool damage;
  final List<ConsolidationGhuDetail> details;

  ConsolidationGc({
    required this.gcId,
    required this.gcNumber,
    this.docType,
    this.docNumber,
    this.branchId,
    this.nextLocationId,
    this.nextLocationName,
    this.nextLocationCode,
    this.status,
    this.totalPackages,
    this.totalWeight,
    this.totalVolume,
    this.weightUom,
    this.volumeUom,
    this.customerName,
    this.consignorName,
    this.consigneeName,
    this.scan = false,
    this.damage = false,
    required this.details,
  });

  factory ConsolidationGc.fromJson(Map<String, dynamic> json) {
    final gcId = json['gcId']?.toString() ?? json['id']?.toString() ?? '';
    final gcNumber = json['gcNumber']?.toString() ?? json['docNumber']?.toString() ?? '';
    final docType = json['docType']?.toString();
    final customerName = json['customerName']?.toString();
    final consignorName = json['consignorName']?.toString();
    final consigneeName = json['consigneeName']?.toString();
    final nextLocationName = json['nextLocationName']?.toString();
    final nextLocationCode = json['nextLocationCode']?.toString();
    final status = json['status']?.toString();
    final gcWeightUom = json['weightUom']?.toString() ??
        json['loadWeightUom']?.toString() ??
        json['uom']?.toString();
    final gcVolumeUom = json['volumeUom']?.toString();

    final List<ConsolidationGhuDetail> detailsList = [];
    final rawDetails = json['details'] as List?;

    if (rawDetails != null) {
      for (final d in rawDetails) {
        if (d is! Map) continue;
        final baseMap = Map<String, dynamic>.from(d);
        baseMap['parentGcNumber'] = gcNumber;
        baseMap['parentGcId'] = gcId;
        baseMap['parentDocType'] = docType;
        baseMap['parentCustomerName'] = customerName;
        baseMap['parentConsignorName'] = consignorName;
        baseMap['parentConsigneeName'] = consigneeName;
        baseMap['parentNextLocationName'] = nextLocationName;
        baseMap['parentNextLocationCode'] = nextLocationCode;
        baseMap['parentStatus'] = status;
        baseMap['weightUom'] = baseMap['weightUom'] ??
            baseMap['uom'] ??
            baseMap['loadWeightUom'] ??
            gcWeightUom;
        baseMap['volumeUom'] = baseMap['volumeUom'] ?? gcVolumeUom;

        final rawLabelSerials = baseMap['labelSerials'];
        if (rawLabelSerials is List && rawLabelSerials.isNotEmpty) {
          final count = rawLabelSerials.length;
          final baseId = baseMap['id']?.toString() ?? '';
          final totalWt = baseMap['totalWeight'] as num?;
          final unitWt = baseMap['weight'] as num?;
          final totalVol = baseMap['totalVolume'] as num?;

          for (int i = 0; i < count; i++) {
            final itemEntry = rawLabelSerials[i];
            final serialStr = ConsolidationGhuDetail._extractSerialString(itemEntry);
            if (serialStr.isEmpty) continue;

            final serialMap = Map<String, dynamic>.from(baseMap);
            serialMap['id'] = count > 1 ? '${baseId}_$serialStr' : baseId;
            serialMap['ghuSrNo'] = serialStr;
            serialMap['labelSerials'] = [serialStr];

            if (itemEntry is Map) {
              if (itemEntry['scan'] != null) {
                serialMap['scan'] = itemEntry['scan'] == true;
              }
              if (itemEntry['damage'] != null) {
                serialMap['damage'] = itemEntry['damage'] == true;
              }
              if (itemEntry['depsCount'] is num) {
                serialMap['depsCount'] = (itemEntry['depsCount'] as num).toInt();
              }
              if (itemEntry['weight'] is num) {
                serialMap['weight'] = itemEntry['weight'];
                serialMap['totalWeight'] = itemEntry['weight'];
              }
              if (itemEntry['volume'] is num) {
                serialMap['volume'] = itemEntry['volume'];
                serialMap['totalVolume'] = itemEntry['volume'];
              }
              if (itemEntry['weightUom'] != null || itemEntry['uom'] != null) {
                serialMap['weightUom'] = itemEntry['weightUom']?.toString() ??
                    itemEntry['uom']?.toString();
              }
              if (itemEntry['volumeUom'] != null) {
                serialMap['volumeUom'] = itemEntry['volumeUom']?.toString();
              }
            }

            if (count > 1) {
              serialMap['quantity'] = 1;
              if (itemEntry is! Map || itemEntry['weight'] == null) {
                final effectiveUnitWt = unitWt ?? (totalWt != null ? totalWt / count : null);
                serialMap['weight'] = effectiveUnitWt;
                serialMap['totalWeight'] = effectiveUnitWt;
              }
              if (itemEntry is! Map || itemEntry['volume'] == null) {
                final effectiveUnitVol = totalVol != null ? totalVol / count : null;
                serialMap['volume'] = effectiveUnitVol;
                serialMap['totalVolume'] = effectiveUnitVol;
              }
            }

            detailsList.add(ConsolidationGhuDetail.fromJson(serialMap));
          }
        } else {
          detailsList.add(ConsolidationGhuDetail.fromJson(baseMap));
        }
      }
    }

    return ConsolidationGc(
      gcId: gcId,
      gcNumber: gcNumber,
      docType: docType,
      docNumber: json['docNumber']?.toString(),
      branchId: json['branchId']?.toString(),
      nextLocationId: json['nextLocationId']?.toString(),
      nextLocationName: nextLocationName,
      nextLocationCode: nextLocationCode,
      status: status,
      totalPackages: json['totalPackages'] is num ? (json['totalPackages'] as num).toInt() : null,
      totalWeight: json['totalWeight'] as num?,
      totalVolume: json['totalVolume'] as num?,
      weightUom: gcWeightUom,
      volumeUom: gcVolumeUom,
      customerName: customerName,
      consignorName: consignorName,
      consigneeName: consigneeName,
      scan: json['scan'] == true,
      damage: json['damage'] == true,
      details: detailsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gcId': gcId,
      'gcNumber': gcNumber,
      'docType': docType,
      'docNumber': docNumber,
      'branchId': branchId,
      'nextLocationId': nextLocationId,
      'nextLocationName': nextLocationName,
      'nextLocationCode': nextLocationCode,
      'status': status,
      'totalPackages': totalPackages,
      'totalWeight': totalWeight,
      'totalVolume': totalVolume,
      'weightUom': weightUom,
      'volumeUom': volumeUom,
      'customerName': customerName,
      'consignorName': consignorName,
      'consigneeName': consigneeName,
      'scan': scan,
      'damage': damage,
      'details': details.map((d) => d.toJson()).toList(),
    };
  }
}

class ConsolidationNextLocation {
  final String id;
  final String? branchName;
  final String? branchCode;

  ConsolidationNextLocation({
    required this.id,
    this.branchName,
    this.branchCode,
  });

  factory ConsolidationNextLocation.fromJson(Map<String, dynamic> json) {
    return ConsolidationNextLocation(
      id: json['id']?.toString() ?? '',
      branchName: json['branchName']?.toString() ?? json['nameCode']?.toString(),
      branchCode: json['branchCode']?.toString() ?? json['code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'branchName': branchName,
      'branchCode': branchCode,
    };
  }
}

class ConsolidationData {
  final String? branchId;
  final String? nextLocationId;
  final List<ConsolidationNextLocation> availableNextLocations;
  final List<ConsolidationGc> gcs;

  ConsolidationData({
    this.branchId,
    this.nextLocationId,
    required this.availableNextLocations,
    required this.gcs,
  });

  factory ConsolidationData.fromJson(Map<String, dynamic> json) {
    return ConsolidationData(
      branchId: json['branchId']?.toString(),
      nextLocationId: json['nextLocationId']?.toString(),
      availableNextLocations: (json['availableNextLocations'] as List?)
              ?.map((e) => ConsolidationNextLocation.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      gcs: (json['gcs'] as List?)
              ?.map((e) => ConsolidationGc.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
