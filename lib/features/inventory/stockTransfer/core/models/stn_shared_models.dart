class SerialItem {
  final String id;
  final String serialNo;
  final String? createdAt;
  final String? internalStockTransferId;
  final String? internalStockLineId;
  final String? itemId;

  const SerialItem({
    required this.id,
    required this.serialNo,
    this.createdAt,
    this.internalStockTransferId,
    this.internalStockLineId,
    this.itemId,
  });

  factory SerialItem.fromJson(Map<String, dynamic> j) {
    return SerialItem(
      id: j['id']?.toString() ?? '',
      serialNo: j['serialNo']?.toString() ?? '',
      createdAt: j['createdAt']?.toString(),
      internalStockTransferId: j['internalStockTransferId']?.toString(),
      internalStockLineId: j['internalStockLineId']?.toString(),
      itemId: j['itemId']?.toString(),
    );
  }
}

class StnLine {
  final String id;
  final String? itemId;
  final String? itemSubGroupId;
  final String itemName;
  final String itemNameCode;
  final String itemSubGroup;
  final String stockStatus;
  final String? stockStatusId;
  final String inventoryStatus;
  final String? inventoryStatusId;
  final int requestedQty;
  final int dispatchedQty;
  final int receivedQty;
  final int availableQty;
  final String uom;
  final String? remarks;
  final bool serialNumber;
  final List<SerialItem> serials;
  final List<SerialItem> dispatchSerials;
  final List<SerialItem> receiveSerials;

  List<String> get serialNumbers => serials.map((s) => s.serialNo).toList();
  List<String> get dispatchSerialNumbers => dispatchSerials.map((s) => s.serialNo).toList();
  List<String> get receiveSerialNumbers => receiveSerials.map((s) => s.serialNo).toList();

  const StnLine({
    required this.id,
    this.itemId,
    this.itemSubGroupId,
    required this.itemName,
    required this.itemNameCode,
    required this.itemSubGroup,
    required this.stockStatus,
    this.stockStatusId,
    this.inventoryStatus = '',
    this.inventoryStatusId,
    required this.requestedQty,
    required this.dispatchedQty,
    required this.receivedQty,
    required this.availableQty,
    required this.uom,
    this.remarks,
    required this.serialNumber,
    required this.serials,
    this.dispatchSerials = const [],
    this.receiveSerials = const [],
  });

  factory StnLine.fromJson(Map<String, dynamic> j, {List<dynamic> rootSerials = const []}) {
    final item = j['item'] is Map ? j['item'] as Map : {};
    final subGroup = j['itemSubGroup'] is Map ? j['itemSubGroup'] as Map : {};
    final stockSt = j['stockStatus'] is Map ? j['stockStatus'] as Map : {};
    final invSt = j['inventoryStatus'] is Map ? j['inventoryStatus'] as Map : {};
    final lineId = j['id']?.toString() ?? '';

    final serialsRaw = j['internalStockSerial'] ?? j['serials'] ?? j['serialNo'];
    final List<SerialItem> serialsList = [];

    if (serialsRaw is List && serialsRaw.isNotEmpty) {
      for (final e in serialsRaw) {
        if (e is Map) {
          serialsList.add(SerialItem.fromJson(Map<String, dynamic>.from(e)));
        } else if (e is String && e.isNotEmpty) {
          serialsList.add(SerialItem(id: '', serialNo: e));
        }
      }
    } else if (rootSerials.isNotEmpty) {
      final matching = rootSerials.whereType<Map>().where(
            (s) => lineId.isEmpty ||
                   s['internalStockTransferLineId']?.toString() == lineId ||
                   s['lineId']?.toString() == lineId,
          );
      for (final m in matching) {
        serialsList.add(SerialItem.fromJson(Map<String, dynamic>.from(m)));
      }
    }

    final dispatchSerialsRaw = j['dispatchSerials'];
    final List<SerialItem> dispatchSerialsList = [];
    if (dispatchSerialsRaw is List && dispatchSerialsRaw.isNotEmpty) {
      for (final e in dispatchSerialsRaw) {
        if (e is Map) {
          dispatchSerialsList.add(SerialItem.fromJson(Map<String, dynamic>.from(e)));
        } else if (e is String && e.isNotEmpty) {
          dispatchSerialsList.add(SerialItem(id: '', serialNo: e));
        }
      }
    }

    final receiveSerialsRaw = j['receiveSerials'];
    final List<SerialItem> receiveSerialsList = [];
    if (receiveSerialsRaw is List && receiveSerialsRaw.isNotEmpty) {
      for (final e in receiveSerialsRaw) {
        if (e is Map) {
          receiveSerialsList.add(SerialItem.fromJson(Map<String, dynamic>.from(e)));
        } else if (e is String && e.isNotEmpty) {
          receiveSerialsList.add(SerialItem(id: '', serialNo: e));
        }
      }
    }

    return StnLine(
      id: lineId,
      itemId: j['itemId']?.toString() ?? item['id']?.toString(),
      itemSubGroupId: j['itemSubGroupId']?.toString() ?? subGroup['id']?.toString(),
      itemName: item['itemName']?.toString() ?? '',
      itemNameCode: item['nameCode']?.toString() ?? '',
      itemSubGroup: subGroup['nameCode']?.toString() ?? '',
      stockStatus: stockSt['status']?.toString() ??
          stockSt['codeValue']?.toString() ??
          stockSt['nameCode']?.toString() ??
          '',
      stockStatusId: j['stockStatusId']?.toString() ?? stockSt['id']?.toString(),
      inventoryStatus: invSt['status']?.toString() ??
          invSt['codeValue']?.toString() ??
          invSt['nameCode']?.toString() ??
          '',
      inventoryStatusId: j['inventoryStatusId']?.toString() ?? invSt['id']?.toString(),
      requestedQty: _parseInt(j['requestedQty']),
      dispatchedQty: _parseInt(j['dispatchedQty']),
      receivedQty: _parseInt(j['receivedQty']),
      availableQty: _parseInt(j['availableQty']),
      uom: j['uom']?.toString() ?? '',
      remarks: j['remarks']?.toString(),
      serialNumber: j['serialNumber'] == true ||
          item['serialNumber'] == true ||
          serialsList.isNotEmpty ||
          dispatchSerialsList.isNotEmpty ||
          receiveSerialsList.isNotEmpty,
      serials: serialsList,
      dispatchSerials: dispatchSerialsList,
      receiveSerials: receiveSerialsList,
    );
  }

  static int _parseInt(dynamic v) =>
      v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;
}

class StnItem {
  final String id;
  final String stnNo;
  final String fromLocationId;
  final String fromLocation;
  final String toLocationId;
  final String toLocation;
  final String fromStoreId;
  final String fromStore;
  final String toStoreId;
  final String toStore;
  final String itemGroup;
  final String status;
  final String? stockTransferDate;
  final String? dispatchDate;
  final String? receiveDate;
  final String? createdAt;
  final String createdBy;
  final String reason;
  final String remarks;
  final dynamic clientId;
  final String? receiveBy;
  final List<SerialItem> rootSerials;
  final List<StnLine> lines;

  const StnItem({
    required this.id,
    required this.stnNo,
    this.fromLocationId = '',
    required this.fromLocation,
    this.toLocationId = '',
    required this.toLocation,
    this.fromStoreId = '',
    required this.fromStore,
    this.toStoreId = '',
    required this.toStore,
    required this.itemGroup,
    required this.status,
    this.stockTransferDate,
    this.dispatchDate,
    this.receiveDate,
    this.createdAt,
    required this.createdBy,
    required this.reason,
    required this.remarks,
    this.clientId = 0,
    this.receiveBy,
    this.rootSerials = const [],
    required this.lines,
  });

  factory StnItem.fromJson(Map<String, dynamic> j) {
    final fromLoc = j['fromLocation'] is Map ? j['fromLocation'] as Map : {};
    final toLoc = j['toLocation'] is Map ? j['toLocation'] as Map : {};
    final fromSt = j['fromStore'] is Map ? j['fromStore'] as Map : {};
    final toSt = j['toStore'] is Map ? j['toStore'] as Map : {};
    final ig = j['itemGroup'] is Map ? j['itemGroup'] as Map : {};
    final st = j['status'] is Map ? j['status'] as Map : {};

    final List<SerialItem> rootSerials = [];
    final rootSerialsRaw = j['internalStockSerial'];
    if (rootSerialsRaw is List) {
      for (final e in rootSerialsRaw) {
        if (e is Map) {
          rootSerials.add(SerialItem.fromJson(Map<String, dynamic>.from(e)));
        }
      }
    }

    final invTransRaw = j['InventoryTransaction'];
    if (invTransRaw is List) {
      for (final tx in invTransRaw) {
        if (tx is Map) {
          final txSerialsRaw = tx['inventoryTransactionSerial'];
          if (txSerialsRaw is List) {
            for (final e in txSerialsRaw) {
              if (e is Map) {
                rootSerials.add(SerialItem.fromJson(Map<String, dynamic>.from(e)));
              }
            }
          }
        }
      }
    }

    final linesRaw = j['lines'];
    final lines = (linesRaw is List)
        ? linesRaw
            .whereType<Map>()
            .map((e) => StnLine.fromJson(Map<String, dynamic>.from(e), rootSerials: rootSerials))
            .toList()
        : <StnLine>[];

    return StnItem(
      id: j['id']?.toString() ?? '',
      stnNo: j['stnNo']?.toString() ?? '',
      fromLocationId: j['fromLocationId']?.toString() ?? fromLoc['id']?.toString() ?? '',
      fromLocation: fromLoc['nameCode']?.toString() ??
          fromLoc['branchName']?.toString() ??
          '',
      toLocationId: j['toLocationId']?.toString() ?? toLoc['id']?.toString() ?? '',
      toLocation: toLoc['nameCode']?.toString() ??
          toLoc['branchName']?.toString() ??
          '',
      fromStoreId: j['fromStoreId']?.toString() ?? fromSt['id']?.toString() ?? '',
      fromStore: fromSt['storeName']?.toString() ?? '',
      toStoreId: j['toStoreId']?.toString() ?? toSt['id']?.toString() ?? '',
      toStore: toSt['storeName']?.toString() ?? '',
      itemGroup: ig['nameCode']?.toString() ?? '',
      status: st['codeValue']?.toString() ?? '',
      stockTransferDate: j['stockTransferDate']?.toString(),
      dispatchDate: j['dispatchDate']?.toString(),
      receiveDate: j['receiveDate']?.toString(),
      createdAt: j['createdAt']?.toString(),
      createdBy: j['createdBy']?.toString() ?? '',
      reason: j['reason']?.toString() ?? '',
      remarks: j['remarks']?.toString() ?? '',
      clientId: j['clientId'],
      receiveBy: j['receiveBy']?.toString(),
      rootSerials: rootSerials,
      lines: lines,
    );
  }

  int get totalRequestedQty => lines.fold(0, (sum, line) => sum + line.requestedQty);
  int get totalDispatchedQty => lines.fold(0, (sum, line) => sum + line.dispatchedQty);
}
