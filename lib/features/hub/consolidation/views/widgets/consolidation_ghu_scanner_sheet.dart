import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../shared/widgets/hub_barcode_scanner_sheet.dart';
import '../../controllers/consolidation_controller.dart';

class ConsolidationGhuScannerSheet extends StatelessWidget {
  final ConsolidationController controller;

  const ConsolidationGhuScannerSheet({
    super.key,
    required this.controller,
  });

  static Future<void> show({
    required BuildContext context,
    required ConsolidationController controller,
  }) {
    return HubBarcodeScannerSheet.show(
      context: context,
      title: 'scan_ghu_barcode'.tr,
      instruction: 'scanner_instruction_consolidation'.tr,
      hintText: 'enter_ghu_or_gc'.tr,
      onScanCode: controller.scanByBarcode,
      getScannedCount: () => controller.scannedGhusCount,
      getTotalCount: () => controller.totalGhusCount,
    );
  }

  @override
  Widget build(BuildContext context) {
    return HubBarcodeScannerSheet(
      title: 'scan_ghu_barcode'.tr,
      instruction: 'scanner_instruction_consolidation'.tr,
      hintText: 'enter_ghu_or_gc'.tr,
      onScanCode: controller.scanByBarcode,
      getScannedCount: () => controller.scannedGhusCount,
      getTotalCount: () => controller.totalGhusCount,
    );
  }
}
