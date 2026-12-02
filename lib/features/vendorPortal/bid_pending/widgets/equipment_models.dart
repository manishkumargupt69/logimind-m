part of '../views/bid_pending_screen.dart';

class _EquipmentInfoEntry {
  final TextEditingController srNo;
  final TextEditingController operatorName;
  final TextEditingController operatorContact;

  _EquipmentInfoEntry()
    : srNo = TextEditingController(),
      operatorName = TextEditingController(),
      operatorContact = TextEditingController();

  void dispose() {
    srNo.dispose();
    operatorName.dispose();
    operatorContact.dispose();
  }
}

class _EquipmentDetailRow {
  final String detailId;
  final String equipmentId;
  final String equipmentName;
  final String equipmentCode;
  final int maxQty;
  final String location;
  final String timeFrom;
  final String timeTo;
  final num? askingPrice;
  final TextEditingController priceController;
  final TextEditingController remarksController;
  List<_EquipmentInfoEntry> entries;

  _EquipmentDetailRow({
    required this.detailId,
    required this.equipmentId,
    required this.equipmentName,
    required this.equipmentCode,
    required this.maxQty,
    required this.location,
    required this.timeFrom,
    required this.timeTo,
    this.askingPrice,
  }) : priceController = TextEditingController(),
       remarksController = TextEditingController(),
       entries = [];

  void dispose() {
    priceController.dispose();
    remarksController.dispose();
    for (final e in entries) {
      e.dispose();
    }
  }
}
