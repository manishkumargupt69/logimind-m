class HandlerDetail {
  String? employeeId;
  Map<String, dynamic>? employeeData;
  String? employeeCode;
  String? contactNumber;

  HandlerDetail({
    this.employeeId,
    this.employeeData,
    this.employeeCode,
    this.contactNumber,
  });
}

class HandlerEntry {
  String? roleId;
  Map<String, dynamic>? roleData;
  int? count;
  double? askingPrice;
  DateTime? timeFrom;
  DateTime? timeTo;
  String? locationId;
  Map<String, dynamic>? locationData;
  List<HandlerDetail> details;

  HandlerEntry({
    this.roleId,
    this.roleData,
    this.count,
    this.askingPrice,
    this.timeFrom,
    this.timeTo,
    this.locationId,
    this.locationData,
    List<HandlerDetail>? details,
  }) : details = details ?? [];
}

class EquipmentDetail {
  String? serialId;
  String? serialNumber;
  String? operatorName;
  String? operatorContact;

  EquipmentDetail({
    this.serialId,
    this.serialNumber,
    this.operatorName,
    this.operatorContact,
  });
}

class EquipmentEntry {
  String? itemId;
  Map<String, dynamic>? itemData;
  String? itemCode;
  int? quantity;
  double? askingPrice;
  DateTime? timeFrom;
  DateTime? timeTo;
  String? locationId;
  List<EquipmentDetail> details;

  EquipmentEntry({
    this.itemId,
    this.itemData,
    this.itemCode,
    this.quantity,
    this.askingPrice,
    this.timeFrom,
    this.timeTo,
    this.locationId,
    List<EquipmentDetail>? details,
  }) : details = details ?? [];
}
