part of '../views/bid_pending_screen.dart';

class _HandlerPersonEntry {
  final TextEditingController handlerName;
  final TextEditingController mobileNumber;
  final TextEditingController empCode;

  _HandlerPersonEntry()
    : handlerName = TextEditingController(),
      mobileNumber = TextEditingController(),
      empCode = TextEditingController();

  void dispose() {
    handlerName.dispose();
    mobileNumber.dispose();
    empCode.dispose();
  }
}

class _HandlerDetailRow {
  final String detailId;
  final String location;
  final String role;
  final int maxHandlers;
  final String timeFrom;
  final String timeTo;
  final num? askingPrice;
  final int? scoreRanking;
  final TextEditingController priceController;
  final TextEditingController remarksController;
  List<_HandlerPersonEntry> entries;

  _HandlerDetailRow({
    required this.detailId,
    required this.location,
    required this.role,
    required this.maxHandlers,
    required this.timeFrom,
    required this.timeTo,
    this.askingPrice,
    this.scoreRanking,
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
