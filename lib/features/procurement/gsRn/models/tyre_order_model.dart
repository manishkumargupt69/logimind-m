import 'gsrn_model.dart';

class TyreOrderDetails {
  final String id, billNo, billDate, vendorId, locationId, storeId, orderType;
  final int noOfTyres;
  final List<TyreOrderLine> tyres;
  final CommonEntity vendor, store, location;

  TyreOrderDetails({
    required this.id,
    required this.billNo,
    required this.billDate,
    required this.vendorId,
    required this.locationId,
    required this.storeId,
    required this.orderType,
    required this.noOfTyres,
    required this.tyres,
    required this.vendor,
    required this.store,
    required this.location,
  });

  factory TyreOrderDetails.fromJson(Map<String, dynamic> json) {
    return TyreOrderDetails(
      id: json['id'] ?? '',
      billNo: json['billNo'] ?? '',
      billDate: json['billDate'] ?? '',
      vendorId: json['vendorId'] ?? '',
      locationId: json['locationId'] ?? '',
      storeId: json['storeId'] ?? '',
      orderType: json['orderType'] ?? '',
      noOfTyres: json['noOfTyres'] ?? 0,
      vendor: CommonEntity(id: json['vendor']?['id'], name: json['vendor']?['nameCode']),
      store: CommonEntity(id: json['store']?['id'], name: json['store']?['storeName']),
      location: CommonEntity(id: json['location']?['id'], name: json['location']?['nameCode']),
      tyres: (json['tyres'] as List? ?? [])
          .map((t) => TyreOrderLine.fromJson(t))
          .toList(),
    );
  }
}

class TyreOrderLine {
  final String id, tyreId;
  final dynamic saleAmount, claimAmount;
  final String? remarks;
  final dynamic initialDepth, currentDepth;
  final dynamic initialKm, currentKm;
  final TyreOrderTyreInfo tyre;

  TyreOrderLine({
    required this.id,
    required this.tyreId,
    this.saleAmount,
    this.claimAmount,
    this.remarks,
    required this.initialDepth,
    required this.currentDepth,
    required this.initialKm,
    required this.currentKm,
    required this.tyre,
  });

  factory TyreOrderLine.fromJson(Map<String, dynamic> json) {
    return TyreOrderLine(
      id: json['id'] ?? '',
      tyreId: json['tyreId'] ?? '',
      saleAmount: json['saleAmount'],
      claimAmount: json['claimAmount'],
      remarks: json['remarks'],
      initialDepth: json['initialDepth'] ?? '',
      currentDepth: json['currentDepth'] ?? '',
      initialKm: json['initialKm'] ?? '',
      currentKm: json['currentKm'] ?? '',
      tyre: TyreOrderTyreInfo.fromJson(json['tyre'] ?? {}),
    );
  }
}

class TyreOrderTyreInfo {
  final String id, tyreNumber, make, model, size, itemMasterId, itemCode, uom, itemName;
  final dynamic totalKms, currentKms, currentDepth, life;
  final CommonEntity? itemGroup;
  final CommonEntity? itemSubGroup;

  TyreOrderTyreInfo({
    required this.id,
    required this.tyreNumber,
    required this.make,
    required this.model,
    required this.size,
    required this.itemMasterId,
    required this.itemCode,
    required this.totalKms,
    required this.currentKms,
    required this.currentDepth,
    required this.life,
    this.itemGroup,
    this.itemSubGroup,
    required this.uom,
    required this.itemName,
  });

  factory TyreOrderTyreInfo.fromJson(Map<String, dynamic> json) {
    final tyreItem = json['tyreItem'] ?? {};
    return TyreOrderTyreInfo(
      id: json['id'] ?? '',
      tyreNumber: json['tyreNumber'] ?? '',
      make: json['make'] ?? '',
      model: json['model'] ?? '',
      size: json['size'] ?? '',
      itemMasterId: tyreItem['id'] ?? '',
      itemCode: tyreItem['itemCode'] ?? '',
      itemName: tyreItem['nameCode'] ?? '',
      uom: tyreItem['uom'] ?? '',
      totalKms: json['totalKms'] ?? '',
      currentKms: json['currentKms'] ?? '',
      currentDepth: json['currentDepth'] ?? '',
      life: json['life'] ?? '',
      itemGroup: tyreItem['itemGroup'] != null
          ? CommonEntity(id: tyreItem['itemGroup']['id'], name: tyreItem['itemGroup']['nameCode'])
          : null,
      itemSubGroup: tyreItem['itemSubGroup'] != null
          ? CommonEntity(id: tyreItem['itemSubGroup']['id'], name: tyreItem['itemSubGroup']['nameCode'])
          : null,
    );
  }
}
