import 'package:intl/intl.dart';

class TripExecutionDetail {
  final Map<String, dynamic> rawJson;
  final String id;
  final String tripNumber;
  final String status;
  final List<dynamic> tripEvents;
  final List<TripRouteSegmentItem> routeSegments;
  final Map<String, dynamic>? vehicle;
  final Map<String, dynamic>? driver;

  TripExecutionDetail({
    this.rawJson = const {},
    required this.id,
    required this.tripNumber,
    required this.status,
    required this.tripEvents,
    required this.routeSegments,
    this.vehicle,
    this.driver,
  });

  factory TripExecutionDetail.fromJson(Map<String, dynamic> rawJson) {
    Map<String, dynamic> json = rawJson;
    // Unwrap nested data envelope if present: e.g. data.data or data
    if (json['data'] is Map) {
      final inner = json['data'] as Map;
      if (inner['data'] is Map) {
        json = Map<String, dynamic>.from(inner['data']);
      } else {
        json = Map<String, dynamic>.from(inner);
      }
    }

    String statusCode = '';
    if (json['status'] is Map) {
      statusCode = json['status']['codeValue']?.toString() ?? json['status']['name']?.toString() ?? '';
    } else if (json['status'] != null) {
      statusCode = json['status'].toString();
    }

    final rawSegments = json['routeSegment'] ?? json['routeSegments'] ?? json['route_segments'];
    List<TripRouteSegmentItem> parsedSegments = [];
    if (rawSegments is List) {
      parsedSegments = rawSegments
          .map((e) => TripRouteSegmentItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      // Sort in ascending order by sequence
      parsedSegments.sort((a, b) => a.sequence.compareTo(b.sequence));
    }

    return TripExecutionDetail(
      rawJson: json,
      id: json['id']?.toString() ?? json['tripId']?.toString() ?? '',
      tripNumber: json['tripNumber']?.toString() ?? json['tripNo']?.toString() ?? '',
      status: statusCode,
      tripEvents: json['tripEvents'] is List ? json['tripEvents'] : [],
      routeSegments: parsedSegments,
      vehicle: json['vehicle'] is Map ? Map<String, dynamic>.from(json['vehicle']) : null,
      driver: json['driver'] is Map ? Map<String, dynamic>.from(json['driver']) : null,
    );
  }
}

class TripRouteSegmentItem {
  final Map<String, dynamic> rawJson;
  final String id;
  final String tripId;
  final int sequence;
  final String location;
  final dynamic fromLocation;
  final dynamic toLocation;
  final double pickupWeight;
  final double deliveryWeight;
  final double balanceWeight;
  final double distance;
  final int duration;
  final DateTime? vehicleArrivedAt;
  final DateTime? vehicleDepartedAt;
  final String? lastEventType;
  final DateTime? lastEventAt;
  final List<dynamic> loadCns;
  final List<dynamic> unloadCns;
  final List<TripOperationEventItem> operationEvents;

  TripRouteSegmentItem({
    this.rawJson = const {},
    required this.id,
    required this.tripId,
    required this.sequence,
    required this.location,
    this.fromLocation,
    this.toLocation,
    required this.pickupWeight,
    required this.deliveryWeight,
    required this.balanceWeight,
    required this.distance,
    required this.duration,
    this.vehicleArrivedAt,
    this.vehicleDepartedAt,
    this.lastEventType,
    this.lastEventAt,
    required this.loadCns,
    required this.unloadCns,
    required this.operationEvents,
  });

  factory TripRouteSegmentItem.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic val) {
      if (val == null || val.toString().isEmpty) return null;
      try {
        return DateTime.parse(val.toString());
      } catch (_) {
        return null;
      }
    }

    final rawEvents = json['operationEvents'];
    List<TripOperationEventItem> parsedEvents = [];
    if (rawEvents is List) {
      parsedEvents = rawEvents
          .map((e) => TripOperationEventItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    String loc = json['location']?.toString() ?? '';
    if (loc.isEmpty) {
      if (json['fromLocation'] is Map) {
        loc = json['fromLocation']['name']?.toString() ??
            json['fromLocation']['nameCode']?.toString() ??
            json['fromLocation']['address']?.toString() ??
            '';
      } else if (json['fromLocation'] is String) {
        loc = json['fromLocation'];
      }
    }
    if (loc.isEmpty) {
      if (json['toLocation'] is Map) {
        loc = json['toLocation']['name']?.toString() ??
            json['toLocation']['nameCode']?.toString() ??
            json['toLocation']['address']?.toString() ??
            '';
      } else if (json['toLocation'] is String) {
        loc = json['toLocation'];
      }
    }

    return TripRouteSegmentItem(
      rawJson: json,
      id: json['id']?.toString() ?? json['routeSegmentId']?.toString() ?? '',
      tripId: json['tripId']?.toString() ?? '',
      sequence: (json['sequence'] as num?)?.toInt() ?? 0,
      location: loc.isNotEmpty ? loc : 'Segment',
      fromLocation: json['fromLocation'],
      toLocation: json['toLocation'],
      pickupWeight: (json['pickupWeight'] as num?)?.toDouble() ?? 0.0,
      deliveryWeight: (json['deliveryWeight'] as num?)?.toDouble() ?? 0.0,
      balanceWeight: (json['balanceWeight'] as num?)?.toDouble() ?? 0.0,
      distance: (json['distance'] as num?)?.toDouble() ?? 0.0,
      duration: (json['duration'] as num?)?.toInt() ?? 0,
      vehicleArrivedAt: parseDate(json['vehicleArrivedAt']),
      vehicleDepartedAt: parseDate(json['vehicleDepartedAt']),
      lastEventType: json['lastEventType']?.toString(),
      lastEventAt: parseDate(json['lastEventAt']),
      loadCns: json['loadCns'] is List ? json['loadCns'] : [],
      unloadCns: json['unloadCns'] is List ? json['unloadCns'] : [],
      operationEvents: parsedEvents,
    );
  }

  bool get hasArrived => vehicleArrivedAt != null;
  bool get hasDeparted => vehicleDepartedAt != null;
  bool get isCompleted => hasDeparted;

  bool canArrive(bool isPreviousDeparted) => !hasArrived && isPreviousDeparted;
  bool get canDepart => hasArrived && !hasDeparted;

  String get displaySequenceAndLocation => sequence > 0 ? '$sequence. $location' : location;

  String? get formattedArrivedAt {
    if (vehicleArrivedAt == null) return null;
    final dt = vehicleArrivedAt!;
    return DateFormat('dd-MMM-yyyy hh:mm a').format(dt.isUtc ? dt.toLocal() : dt);
  }

  String? get formattedDepartedAt {
    if (vehicleDepartedAt == null) return null;
    final dt = vehicleDepartedAt!;
    return DateFormat('dd-MMM-yyyy hh:mm a').format(dt.isUtc ? dt.toLocal() : dt);
  }

  String? get formattedLastEventAt {
    final dt = lastEventAt ?? vehicleDepartedAt ?? vehicleArrivedAt;
    if (dt == null) return null;
    return DateFormat('dd-MMM-yyyy hh:mm a').format(dt.isUtc ? dt.toLocal() : dt);
  }

  List<TripConsignmentItem>? _cachedConsignments;
  List<TripConsignmentItem> get consignments {
    if (_cachedConsignments != null) return _cachedConsignments!;
    List<TripConsignmentItem> list = [];
    int idx = 1;
    for (var cn in loadCns) {
      list.add(TripConsignmentItem.fromDynamic(cn, idx++, 'Load', pickupWeight));
    }
    for (var cn in unloadCns) {
      list.add(TripConsignmentItem.fromDynamic(cn, idx++, 'Unload', deliveryWeight));
    }
    _cachedConsignments = list;
    return list;
  }

  List<TripGhuExecutionItem>? _cachedGhuItems;
  List<TripGhuExecutionItem> get ghuItems {
    if (_cachedGhuItems != null) return _cachedGhuItems!;
    List<TripGhuExecutionItem> list = [];
    int idx = 1;
    for (var cn in consignments) {
      final targetType = cn.isLoad ? 'LOAD' : 'UNLOAD';
      final matchingEvents = operationEvents.where((ev) =>
          ev.cnNumber?.trim().toUpperCase() == cn.cnNumber.trim().toUpperCase() &&
          ev.eventType.toUpperCase() == targetType).toList();
      final totalCompletedQty = matchingEvents.fold<int>(
        0,
        (sum, ev) => sum + ((ev.qty as num?)?.toInt() ?? 1),
      );
      final totalPkgs = cn.ghus.isNotEmpty
          ? cn.ghus.length
          : ((cn.totalPackages is num)
              ? (cn.totalPackages as num).toInt()
              : int.tryParse(cn.totalPackages?.toString() ?? '') ?? 1);
      final isDone = totalCompletedQty >= totalPkgs && totalPkgs > 0;

      if (cn.ghus.isEmpty) {
        final initialNum = cn.effectiveGhuNumber.isNotEmpty
            ? cn.effectiveGhuNumber
            : (cn.ghuNumber ?? '—');
        list.add(TripGhuExecutionItem(
          index: idx++,
          ghu: TripGhuItem(
            id: '1',
            ghuNumber: initialNum,
            ghuName: cn.ghuName ?? 'Standard Package',
            type: 'Standard',
          ),
          consignment: cn,
          isCompleted: isDone,
        ));
      } else {
        for (int i = 0; i < cn.ghus.length; i++) {
          final ghu = cn.ghus[i];
          final isGhuDone = i < totalCompletedQty;
          list.add(TripGhuExecutionItem(
            index: idx++,
            ghu: ghu,
            consignment: cn,
            isCompleted: isGhuDone,
          ));
        }
      }
    }
    _cachedGhuItems = list;
    return list;
  }
}

class TripGhuExecutionItem {
  final int index;
  final TripGhuItem ghu;
  final TripConsignmentItem consignment;
  final bool isCompleted;

  TripGhuExecutionItem({
    required this.index,
    required this.ghu,
    required this.consignment,
    required this.isCompleted,
  });

  String get ghuNumber => ghu.ghuNumber;
  String get ghuName => ghu.ghuName;
  String get cnNumber => consignment.cnNumber;
  String get type => ghu.type;
  String get operationType => consignment.type;
  bool get isLoad => consignment.isLoad;
  bool get isUnload => consignment.isUnload;
  String get uniqueKey => '${consignment.type.toUpperCase()}_${consignment.cnNumber}_${ghu.ghuNumber}_$index';

  String get displayGhuNumber {
    if (ghu.ghuNumber.isNotEmpty && ghu.ghuNumber != '-' && ghu.ghuNumber != '—') {
      return ghu.ghuNumber;
    }
    if (consignment.ghuNumber != null &&
        consignment.ghuNumber!.isNotEmpty &&
        consignment.ghuNumber != '-' &&
        consignment.ghuNumber != '—' &&
        !consignment.ghuNumber!.contains(',')) {
      return consignment.ghuNumber!;
    }
    if (consignment.ghuCode != null &&
        consignment.ghuCode!.isNotEmpty &&
        consignment.ghuCode != '-' &&
        consignment.ghuCode != '—') {
      return consignment.ghuCode!;
    }
    final name = displayGhuName;
    if (name.contains('(') && name.contains(')')) {
      final match = RegExp(r'\(([^)]+)\)').firstMatch(name);
      if (match != null) {
        final extracted = match.group(1)?.trim() ?? '';
        if (extracted.isNotEmpty) return extracted;
      }
    }
    return '';
  }

  String get displayGhuName {
    if (ghu.ghuName.isNotEmpty && ghu.ghuName != '-' && ghu.ghuName != '—') {
      return ghu.ghuName;
    }
    if (consignment.ghuName != null &&
        consignment.ghuName!.isNotEmpty &&
        consignment.ghuName != '-' &&
        consignment.ghuName != '—') {
      return consignment.ghuName!;
    }
    return 'Standard Package';
  }
}

class TripOperationEventItem {
  final String id;
  final String eventType;
  final DateTime? eventDateTime;
  final String remarks;
  final String? cnNumber;
  final String createdBy;
  final List<dynamic> podDocuments;
  final num? qty;

  TripOperationEventItem({
    required this.id,
    required this.eventType,
    this.eventDateTime,
    required this.remarks,
    this.cnNumber,
    this.createdBy = '',
    required this.podDocuments,
    this.qty,
  });

  factory TripOperationEventItem.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic val) {
      if (val == null || val.toString().isEmpty) return null;
      try {
        return DateTime.parse(val.toString());
      } catch (_) {
        return null;
      }
    }

    return TripOperationEventItem(
      id: json['id']?.toString() ?? '',
      eventType: json['eventType']?.toString() ?? '',
      eventDateTime: parseDate(json['eventDateTime']),
      remarks: json['remarks']?.toString() ?? '',
      cnNumber: json['cnNumber']?.toString(),
      createdBy: json['createdBy']?.toString() ?? '',
      podDocuments: json['podDocuments'] is List ? json['podDocuments'] : [],
      qty: (json['qty'] as num?) ??
          (json['loadQty'] as num?) ??
          (json['unloadQty'] as num?) ??
          (json['quantity'] as num?),
    );
  }

  String? get formattedDateTime {
    if (eventDateTime == null) return null;
    return DateFormat('dd-MMM-yyyy hh:mm a').format(eventDateTime!.toLocal());
  }
}

class TripConsignmentItem {
  final String id;
  final int index;
  final String cnNumber;
  final String type; // 'Load' or 'Unload'
  final dynamic totalPackages;
  final String? ghuName;
  final String? ghuNumber;
  final String? ghuCode;
  final double? weight;
  final dynamic rawData;
  final List<TripGhuItem> ghus;

  TripConsignmentItem({
    this.id = '',
    required this.index,
    required this.cnNumber,
    required this.type,
    this.totalPackages,
    this.ghuName,
    this.ghuNumber,
    this.ghuCode,
    this.weight,
    this.rawData,
    this.ghus = const [],
  });

  bool get isLoad => type == 'Load';
  bool get isUnload => type == 'Unload';

  String get effectiveGhuNumber {
    if (ghuNumber != null &&
        ghuNumber!.isNotEmpty &&
        ghuNumber != '-' &&
        ghuNumber != '—' &&
        !ghuNumber!.contains(',')) {
      return ghuNumber!;
    }
    if (ghuCode != null &&
        ghuCode!.isNotEmpty &&
        ghuCode != '-' &&
        ghuCode != '—') {
      return ghuCode!;
    }
    if (ghuName != null && ghuName!.contains('(') && ghuName!.contains(')')) {
      final match = RegExp(r'\(([^)]+)\)').firstMatch(ghuName!);
      if (match != null) {
        final extracted = match.group(1)?.trim() ?? '';
        if (extracted.isNotEmpty) return extracted;
      }
    }
    return '';
  }

  String get effectiveCnId {
    if (id.isNotEmpty) return id;
    if (rawData is Map) {
      final raw = rawData as Map;
      final cid = raw['cnId'] ?? raw['id'] ?? raw['consignmentId'] ?? raw['_id'];
      if (cid != null && cid.toString().isNotEmpty) return cid.toString();
    }
    return '';
  }

  factory TripConsignmentItem.fromDynamic(
    dynamic item,
    int index,
    String type,
    double defaultWeight,
  ) {
    if (item is Map) {
      final map = Map<String, dynamic>.from(item);
      final cnId = (map['cnId'] ?? map['id'] ?? map['consignmentId'] ?? map['_id'] ?? '').toString();

      final cn = (map['cnNumber'] ??
              map['gcNumber'] ??
              map['gcId'] ??
              map['cn'] ??
              map['consignmentNumber'] ??
              map['number'] ??
              '-')
          .toString();

      final pkgs = map['totalPackages'] ??
          map['packages'] ??
          map['packageCount'] ??
          map['totalPackage'] ??
          map['qty'] ??
          map['noOfPackages'] ??
          map['quantity'];

      // Determine canonical Consignment GHU Name - e.g. "Cartoon Box (GHU002)"
      final parentGhuName = (map['ghuNameCode'] ??
              (map['ghuName'] != null && map['ghuCode'] != null
                  ? '${map['ghuName']} (${map['ghuCode']})'
                  : null) ??
              map['ghuName'] ??
              map['nameCode'] ??
              map['name'])
          ?.toString();

      // Determine canonical Consignment GHU Code - e.g. "GHU001"
      String? gCode = (map['ghuCode'] ??
              map['code'] ??
              map['ghuSrNo'] ??
              map['packageNumber'] ??
              map['serialNo'] ??
              map['ghuNumber'] ??
              map['ghuNo'])
          ?.toString()
          .trim();
      if (gCode != null && (gCode.isEmpty || gCode == '-' || gCode == '—')) {
        gCode = null;
      }
      if (gCode == null && parentGhuName != null && parentGhuName.contains('(') && parentGhuName.contains(')')) {
        final match = RegExp(r'\(([^)]+)\)').firstMatch(parentGhuName);
        if (match != null) {
          final extracted = match.group(1)?.trim() ?? '';
          if (extracted.isNotEmpty) {
            gCode = extracted;
          }
        }
      }

      // Parse GHUs strictly from labelSerials so goods serials are not shown as GHU labels.
      List<TripGhuItem> parsedGhus = [];
      String? firstDetailGhuName;
      final ghuDetails = map['ghuDetails'] ??
          map['serialDetails'] ??
          map['ghuList'] ??
          map['ghus'] ??
          map['consignmentGhus'] ??
          map['consignmentGhuList'] ??
          map['cnsGhu'] ??
          map['cnsGhus'] ??
          map['units'] ??
          map['items'];

      if (ghuDetails is List && ghuDetails.isNotEmpty) {
        for (var g in ghuDetails) {
          if (g is Map) {
            final detailName = (g['ghuNameCode'] ??
                    (g['ghuName'] != null && g['ghuCode'] != null
                        ? '${g['ghuName']} (${g['ghuCode']})'
                        : null) ??
                    g['ghuName'] ??
                    g['nameCode'] ??
                    g['name'])
                ?.toString()
                .trim();
            if (firstDetailGhuName == null &&
                detailName != null &&
                detailName.isNotEmpty &&
                detailName != '-' &&
                detailName != '—') {
              firstDetailGhuName = detailName;
            }

            final rawSerials = (g['labelSerials'] is List && (g['labelSerials'] as List).isNotEmpty)
                ? g['labelSerials'] as List
                : null;

            if (rawSerials != null && rawSerials.isNotEmpty) {
              for (var s in rawSerials) {
                final sNum = s is Map
                    ? (s['serialNo'] ?? s['serialNumber'] ?? s['serial'] ?? s['number'] ?? '').toString().trim()
                    : s.toString().trim();
                if (sNum.isEmpty || sNum == '-' || sNum == '—') continue;
                parsedGhus.add(TripGhuItem.fromDynamic(
                  g,
                  fallbackGhuName: parentGhuName ?? firstDetailGhuName,
                  overrideSerial: sNum,
                ));
              }
            }
          }
        }
      } else {
        final serialsList = map['labelSerials'];
        if (serialsList is List && serialsList.isNotEmpty) {
          for (var s in serialsList) {
            if (s is Map) {
              final sNum = (s['serialNo'] ?? s['serialNumber'] ?? s['serial'] ?? s['number'] ?? '').toString().trim();
              if (sNum.isNotEmpty && sNum != '-' && sNum != '—') {
                parsedGhus.add(TripGhuItem.fromDynamic(s, fallbackGhuName: parentGhuName));
              }
            } else {
              final sNum = s.toString().trim();
              if (sNum.isNotEmpty && sNum != '-' && sNum != '—') {
                parsedGhus.add(TripGhuItem(
                  id: '',
                  ghuNumber: sNum,
                  ghuName: parentGhuName ?? 'Standard Package',
                  type: 'Standard',
                  isSelected: true,
                ));
              }
            }
          }
        }
      }

      // Determine GHU Number strictly from parsed labelSerials, falling back to gCode
      String? gNum;
      if (parsedGhus.isNotEmpty) {
        final validNums = parsedGhus
            .map((g) => g.ghuNumber.trim())
            .where((n) => n.isNotEmpty && n != '-' && n != '—')
            .toList();
        if (validNums.isNotEmpty) {
          gNum = validNums.join(', ');
        }
      } else if (gCode != null && gCode.isNotEmpty) {
        gNum = gCode;
      }

      // Determine GHU Name - e.g. "Cartoon Box (GHU002)"
      String? gName;
      if (parentGhuName != null &&
          parentGhuName.isNotEmpty &&
          parentGhuName != '-' &&
          parentGhuName != '—') {
        gName = parentGhuName;
      } else if (firstDetailGhuName != null && firstDetailGhuName.isNotEmpty) {
        gName = firstDetailGhuName;
      } else if (parsedGhus.isNotEmpty &&
          parsedGhus.first.ghuName.isNotEmpty &&
          parsedGhus.first.ghuName != '-' &&
          parsedGhus.first.ghuName != '—') {
        gName = parsedGhus.first.ghuName;
      }

      if (parsedGhus.isNotEmpty) {
        // Ensure any parsed GHUs with missing name inherit canonical gName
        parsedGhus = parsedGhus.map((g) {
          if (g.ghuName.isEmpty || g.ghuName == '-' || g.ghuName == '—' || g.ghuName == 'GHU') {
            if (gName != null && gName.isNotEmpty && gName != '-' && gName != '—') {
              return g.copyWith(ghuName: gName);
            }
          }
          return g;
        }).toList();
      }

      final wt = (map['weight'] as num?)?.toDouble() ??
          (map['totalWeight'] as num?)?.toDouble() ??
          (map['actualWeight'] as num?)?.toDouble() ??
          (map['chargedWeight'] as num?)?.toDouble() ??
          (defaultWeight > 0 ? defaultWeight : null);

      return TripConsignmentItem(
        id: cnId,
        index: index,
        cnNumber: cn,
        type: type,
        totalPackages: pkgs,
        ghuName: gName,
        ghuNumber: gNum,
        ghuCode: gCode,
        weight: wt,
        rawData: map,
        ghus: parsedGhus,
      );
    }

    return TripConsignmentItem(
      index: index,
      cnNumber: item.toString(),
      type: type,
      totalPackages: null,
      ghuName: null,
      ghuNumber: null,
      ghuCode: null,
      weight: defaultWeight > 0 ? defaultWeight : null,
      rawData: item,
      ghus: const [],
    );
  }
}

class TripGhuItem {
  final String id;
  final String ghuNumber;
  final String ghuName;
  final String type; // e.g. 'Standard'
  bool isSelected;
  final dynamic rawData;

  TripGhuItem({
    required this.id,
    required this.ghuNumber,
    required this.ghuName,
    this.type = 'Standard',
    this.isSelected = true,
    this.rawData,
  });

  TripGhuItem copyWith({
    String? id,
    String? ghuNumber,
    String? ghuName,
    String? type,
    bool? isSelected,
    dynamic rawData,
  }) {
    return TripGhuItem(
      id: id ?? this.id,
      ghuNumber: ghuNumber ?? this.ghuNumber,
      ghuName: ghuName ?? this.ghuName,
      type: type ?? this.type,
      isSelected: isSelected ?? this.isSelected,
      rawData: rawData ?? this.rawData,
    );
  }

  factory TripGhuItem.fromDynamic(dynamic data, {String? fallbackGhuName, String? overrideSerial}) {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final id = (map['id'] ?? map['ghuId'] ?? '').toString();
      final gNum = overrideSerial ??
          (map['serialNo'] ??
              map['serialNumber'] ??
              map['serial'] ??
              map['ghuSerialNo'] ??
              map['ghuSerial'] ??
              map['packageNumber'] ??
              map['ghuSrNo'] ??
              map['ghuNumber'] ??
              map['ghuNo'] ??
              map['barcode'] ??
              map['ghuBarcode'] ??
              map['unitNumber'] ??
              map['unitNo'] ??
              map['number'] ??
              map['ghuCode'] ??
              map['code'] ??
              '-')
          .toString();
      final gName = (map['ghuNameCode'] ??
              (map['ghuName'] != null && map['ghuCode'] != null
                  ? '${map['ghuName']} (${map['ghuCode']})'
                  : null) ??
              map['ghuName'] ??
              map['nameCode'] ??
              map['name'] ??
              fallbackGhuName ??
              '-')
          .toString();
      final gType = (map['type'] ?? map['ghuType'] ?? 'Standard').toString();
      return TripGhuItem(
        id: id,
        ghuNumber: gNum,
        ghuName: gName,
        type: gType.isNotEmpty ? gType : 'Standard',
        isSelected: true,
        rawData: map,
      );
    }
    return TripGhuItem(
      id: '',
      ghuNumber: data.toString(),
      ghuName: fallbackGhuName ?? 'GHU',
      type: 'Standard',
      isSelected: true,
      rawData: data,
    );
  }
}

class GhuOptionItem {
  final String id;
  final String code;
  final String nameCode;
  final String description;

  GhuOptionItem({
    required this.id,
    required this.code,
    required this.nameCode,
    this.description = '',
  });

  factory GhuOptionItem.fromJson(Map<String, dynamic> json) {
    return GhuOptionItem(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      nameCode: json['nameCode']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'nameCode': nameCode,
    'description': description,
  };
}
