import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../views/ticket_details_page.dart';

export '../views/ticket_details_page.dart';

class TicketDetailsBottomSheet {
  static void show(BuildContext context, Map<String, dynamic> ticket) {
    Get.to(() => TicketDetailsPage(ticket: ticket));
  }
}