import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'package:transportation/features/inventory/stockTransfer/core/widgets/stn_detail_screen.dart';
import 'package:transportation/features/inventory/stockTransfer/receivedStn/controller/received_stn_controller.dart';

void openStnReceivedDetailSheet(BuildContext context, StnItem item) {
  Get.to(() => ReceivedStnDetailSheet(stnId: item.id));
}

class ReceivedStnDetailSheet extends StatelessWidget {
  final String stnId;
  const ReceivedStnDetailSheet({super.key, required this.stnId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ReceivedStnController>();

    return StnDetailScreen(
      stnId: stnId,
      appBarTitle: 'Received Transfer Details',
      categoryTag: 'INVENTORY • RECEIVED STOCK TRANSFER',
      lineItemsHeaderLabel: 'RECEIVED ITEMS',
      isLoadingDetails: controller.isLoadingDetails,
      selectedItemDetails: controller.selectedItemDetails,
      onFetchDetails: controller.fetchDetails,
    );
  }
}
