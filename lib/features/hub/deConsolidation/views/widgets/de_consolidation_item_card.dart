import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../shared/widgets/hub_package_card.dart';
import '../../controllers/de_consolidation_controller.dart';
import '../../models/de_consolidation_model.dart';
import 'de_consolidation_deps_dialog.dart';

class DeConsolidationItemCard extends StatelessWidget {
  final DeConsolidationItem item;
  final DeConsolidationController controller;

  const DeConsolidationItemCard({
    super.key,
    required this.item,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isScanned = item.scan;
      final isSelected = controller.selectedItemIds.contains(item.id);

      final cnText = item.cnNumber.isNotEmpty
          ? 'CN: ${item.cnNumber}'
          : (item.fcNumber.isNotEmpty ? 'FC: ${item.fcNumber}' : 'CN: N/A');

      final ghuCodeText = item.ghuNumber.isNotEmpty ? item.ghuNumber : '-';
      final ghuTitle = item.ghuName.isNotEmpty ? item.ghuName : ghuCodeText;
      final nextLoc = item.destination ?? item.destnation ?? '';

      return HubPackageCard(
        cnText: cnText,
        packageNumber: item.ghuNumber,
        title: ghuTitle,
        destination: nextLoc,
        weight: item.unitWeight,
        volume: item.unitVolume,
        quantity: item.quantity ?? 1,
        branchCode: item.destinationCode,
        statusText: isScanned ? 'scanned'.tr : 'eligible'.tr,
        isScanned: isScanned,
        isSelected: isSelected,
        hasDamage: item.damage || item.depsCount > 0,
        depsCount: item.depsCount,
        onTap: isScanned ? null : () => controller.toggleItemSelection(item),
        onUndo: () => controller.undoScanItem(item),
        onDepsTap: () => DeConsolidationDepsDialog.show(
          context: context,
          item: item,
          controller: controller,
        ),
      );
    });
  }
}
