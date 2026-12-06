import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../shared/widgets/hub_barcode_scanner_sheet.dart';
import '../../controllers/de_consolidation_controller.dart';

class DeConsolidationScannerSheet extends StatelessWidget {
  final DeConsolidationController controller;

  const DeConsolidationScannerSheet({
    super.key,
    required this.controller,
  });

  static Future<void> show({
    required BuildContext context,
    required DeConsolidationController controller,
  }) {
    return HubBarcodeScannerSheet.show(
      context: context,
      title: 'scan_ghu_cn_barcode'.tr,
      instruction: 'scanner_instruction_deconsolidation'.tr,
      hintText: 'enter_ghu_or_cn'.tr,
      onScanCode: controller.scanByBarcode,
      getScannedCount: () => controller.scannedItemsCount,
      getTotalCount: () => controller.totalItemsCount,
    );
  }

  @override
  Widget build(BuildContext context) {
    return HubBarcodeScannerSheet(
      title: 'scan_ghu_cn_barcode'.tr,
      instruction: 'scanner_instruction_deconsolidation'.tr,
      hintText: 'enter_ghu_or_cn'.tr,
      onScanCode: controller.scanByBarcode,
      getScannedCount: () => controller.scannedItemsCount,
      getTotalCount: () => controller.totalItemsCount,
    );
  }
}
