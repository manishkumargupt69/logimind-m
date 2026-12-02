import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/inventory/stockTransfer/core/widgets/stn_detail_screen.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchStn/controller/dispatch_stn_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchStn/view/widgets/dispatch_dialog.dart';

void openStnPendingDetailSheet(BuildContext context, String id) {
  Get.to(() => DispatchStnDetailPage(stnId: id));
}

class DispatchStnDetailPage extends StatelessWidget {
  final String stnId;
  const DispatchStnDetailPage({super.key, required this.stnId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DispatchStnController>();

    return StnDetailScreen(
      stnId: stnId,
      appBarTitle: 'Dispatch STN Details',
      categoryTag: 'INVENTORY • PENDING DISPATCH',
      lineItemsHeaderLabel: 'REQUESTED ITEMS',
      isLoadingDetails: controller.isLoadingDetails,
      selectedItemDetails: controller.selectedItemDetails,
      onFetchDetails: controller.fetchDetails,
      bottomActionBuilder: (context, item) {
        final isSubmitted = item.status.toLowerCase() == 'submitted';
        if (!isSubmitted) return null;

        return CommonFormActionBar(
          showSaveDraft: false,
          showSubmit: true,
          submitLabel: 'Dispatch Now',
          submitIcon: Icons.local_shipping_outlined,
          onSubmit: () async {
            final result = await DispatchDialog.show(context, item.id);
            if (result == true) {
              controller.fetchDetails(item.id);
            }
          },
        );
      },
    );
  }
}
