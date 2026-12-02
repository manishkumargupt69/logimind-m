import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'package:transportation/features/inventory/stockTransfer/core/widgets/stn_detail_screen.dart';
import 'package:transportation/features/inventory/stockTransfer/receiveStn/controller/receive_stn_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/receiveStn/view/widgets/receive_dialog.dart';

void openStnReceivedPendingDetailSheet(BuildContext context, StnItem item) {
  Get.to(() => ReceiveStnDetailPage(stnId: item.id));
}

class ReceiveStnDetailPage extends StatelessWidget {
  final String? stnId;
  const ReceiveStnDetailPage({super.key, this.stnId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ReceiveStnController>();
    final targetId = stnId ?? '';

    return StnDetailScreen(
      stnId: targetId,
      appBarTitle: 'ST Pending Receipt Details',
      categoryTag: 'INVENTORY • PENDING RECEIPT',
      lineItemsHeaderLabel: 'DISPATCHED ITEMS',
      isLoadingDetails: controller.isLoadingDetails,
      selectedItemDetails: controller.selectedItemDetails,
      onFetchDetails: (id) async {
        if (id.isNotEmpty) {
          await controller.fetchDetails(id);
        }
      },
      bottomActionBuilder: (context, item) {
        final canReceive = (item.dispatchDate ?? '').trim().isNotEmpty &&
            (item.receiveDate ?? '').trim().isEmpty;
        if (!canReceive) return null;

        return CommonFormActionBar(
          showSaveDraft: false,
          showSubmit: true,
          submitLabel: 'Receive Now',
          submitIcon: Icons.inventory_2_outlined,
          onSubmit: () async {
            final result = await ReceiveDialog.show(context, item.id);
            if (result == true) {
              controller.fetchDetails(item.id);
            }
          },
        );
      },
    );
  }
}
