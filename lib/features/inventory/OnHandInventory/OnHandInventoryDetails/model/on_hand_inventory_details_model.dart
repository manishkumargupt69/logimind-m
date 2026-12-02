// on_hand_inventory_model.dart

class OnHandInventoryModel {
  final String id;
  final String itemGroupName;
  final String storeName;
  final String itemSubGroupName;
  final String locationName;
  final String stockStatus;
  final String itemName;
  final String inventoryStatus;
  final dynamic stockQty;
  final dynamic totalValue;
  final String uom;
  final String? description;
  final String? createdAt;
  final List<OnHandInventorySerial> serials;
  final List<OnHandInventoryLot> lots;
  final String? companyName;

  OnHandInventoryModel({
    required this.id,
    required this.itemGroupName,
    required this.storeName,
    required this.itemSubGroupName,
    required this.locationName,
    required this.stockStatus,
    required this.itemName,
    required this.inventoryStatus,
    required this.stockQty,
    required this.totalValue,
    required this.uom,
    this.description,
    this.createdAt,
    required this.serials,
    required this.lots,
    this.companyName,
  });

  factory OnHandInventoryModel.fromJson(Map<String, dynamic> json) {
    return OnHandInventoryModel(
      id: json['id']?.toString() ?? '',
      itemGroupName: json['itemGroup']?['nameCode']?.toString() ?? '',
      storeName: json['store']?['storeName']?.toString() ?? '',
      itemSubGroupName: json['itemSubGroup']?['nameCode']?.toString() ?? '',
      locationName: json['location']?['nameCode']?.toString() ?? '',
      stockStatus: json['stockStatus']?['nameCode']?.toString() ?? '',
      itemName: json['item']?['nameCode']?.toString() ?? '',
      inventoryStatus: json['inventoryStatus']?['nameCode']?.toString() ?? '',
      stockQty: json['stockQty'],
      totalValue: json['totalValue'],
      uom: json['uom']?.toString() ?? '',
      description: json['description']?.toString(),
      createdAt: json['createdAt']?.toString(),
      companyName: json['company']?['nameCode']?.toString(),
      serials: (json['onHandInventorySerial'] as List?)
              ?.map((e) => OnHandInventorySerial.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          [],
      lots: (json['onHandInventoryLot'] as List?)
              ?.map((e) => OnHandInventoryLot.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          [],
    );
  }


}

class OnHandInventorySerial {
  final String id;
  final String serialNo;
  final String itemName;
  final String locationName;
  final String inventoryStatus;
  final String stockStatus;
  final String storeName;

  OnHandInventorySerial({
    required this.id,
    required this.serialNo,
    required this.itemName,
    required this.locationName,
    required this.inventoryStatus,
    required this.stockStatus,
    required this.storeName,
  });

  factory OnHandInventorySerial.fromJson(Map<String, dynamic> json) {
    return OnHandInventorySerial(
      id: json['id']?.toString() ?? '',
      serialNo: json['serialNo']?.toString() ?? '',
      itemName: json['item']?['nameCode']?.toString() ?? '',
      locationName: json['location']?['nameCode']?.toString() ?? '',
      inventoryStatus: json['inventoryStatus']?['codeValue']?.toString() ?? '',
      stockStatus: json['stockStatus']?['codeValue']?.toString() ?? '',
      storeName: json['store']?['storeName']?.toString() ?? '',
    );
  }
}

class OnHandInventoryLot {
  final String id;
  final String lotNo;
  final dynamic qty;
  final dynamic rate;
  final dynamic totalValue;
  final String itemName;
  final String locationName;
  final String inventoryStatus;
  final String stockStatus;

  OnHandInventoryLot({
    required this.id,
    required this.lotNo,
    required this.qty,
    required this.rate,
    required this.totalValue,
    required this.itemName,
    required this.locationName,
    required this.inventoryStatus,
    required this.stockStatus,
  });

  factory OnHandInventoryLot.fromJson(Map<String, dynamic> json) {
    return OnHandInventoryLot(
      id: json['id']?.toString() ?? '',
      lotNo: json['lotNo']?.toString() ?? '',
      qty: json['qty'],
      rate: json['rate'],
      totalValue: json['totalValue'],
      itemName: json['item']?['nameCode']?.toString() ?? '',
      locationName: json['location']?['nameCode']?.toString() ?? '',
      inventoryStatus: json['inventoryStatus']?['codeValue']?.toString() ?? '',
      stockStatus: json['stockStatus']?['codeValue']?.toString() ?? '',
    );
  }

}
