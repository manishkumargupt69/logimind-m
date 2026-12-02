import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/features/inventory/stockTransfer/core/widgets/stn_detail_screen.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchedStn/controller/dispatched_stn_controller.dart';

void openStnDispatchDetailSheet(BuildContext context, String id) {
  Get.to(() => DispatchedStnDetailSheet(stnId: id));
}

class DispatchedStnDetailSheet extends StatelessWidget {
  final String stnId;
  const DispatchedStnDetailSheet({super.key, required this.stnId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DispatchedStnController>();

    return StnDetailScreen(
      stnId: stnId,
      appBarTitle: 'Dispatched STN Details',
      categoryTag: 'INVENTORY • DISPATCHED STN',
      lineItemsHeaderLabel: 'DISPATCHED ITEMS',
      isLoadingDetails: controller.isLoadingDetails,
      selectedItemDetails: controller.selectedItemDetails,
      onFetchDetails: controller.fetchDetails,
    );
  }
}
