import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'package:transportation/features/inventory/stockTransfer/core/widgets/stn_detail_screen.dart';
import '../controllers/generate_stock_transfer_controller.dart';

void openStnDetailSheet(BuildContext context, StnItem item) {
  Get.to(() => GenerateStockTransferDetailSheet(stnId: item.id));
}

class GenerateStockTransferDetailSheet extends StatelessWidget {
  final String stnId;
  const GenerateStockTransferDetailSheet({super.key, required this.stnId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GenerateStockTransferController>();

    return StnDetailScreen(
      stnId: stnId,
      appBarTitle: 'Stock Transfer Details',
      categoryTag: 'INVENTORY • STOCK TRANSFER',
      lineItemsHeaderLabel: 'LINE ITEMS',
      isLoadingDetails: controller.isLoadingDetails,
      selectedItemDetails: controller.selectedItemDetails,
      detailsErrorMessage: controller.detailsErrorMessage,
      onFetchDetails: controller.fetchDetails,
    );
  }
}
