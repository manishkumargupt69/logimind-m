import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/uom/uom_service.dart';
import '../../../shared/widgets/hub_package_card.dart';
import '../../controllers/consolidation_controller.dart';
import '../../models/consolidation_model.dart';
import 'consolidation_deps_dialog.dart';

class ConsolidationGhuCard extends StatelessWidget {
  final ConsolidationGhuDetail detail;
  final ConsolidationController controller;

  const ConsolidationGhuCard({
    super.key,
    required this.detail,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isScanned = detail.scan;
      final isSelected = controller.selectedGhuIds.contains(detail.id);

      final cnText = (detail.parentGcNumber != null && detail.parentGcNumber!.isNotEmpty)
          ? 'CN: ${detail.parentGcNumber}'
          : 'CN: N/A';

      final nextLoc = (detail.parentNextLocationName != null && detail.parentNextLocationName!.isNotEmpty)
          ? detail.parentNextLocationName!
          : (detail.ghuDescription ?? '');

      final uom = UomService.maybeTo;
      final weightText = uom != null
          ? uom.formatWeight(detail.unitWeight, fromUom: detail.weightUom)
          : '${detail.unitWeight} ${detail.weightUom ?? 'kg'}';
      final volumeText = uom != null
          ? uom.formatVolume(detail.unitVolume, fromUom: detail.volumeUom)
          : '${detail.unitVolume} ${detail.volumeUom ?? 'CFT'}';

      return HubPackageCard(
        cnText: cnText,
        packageNumber: detail.displayPackageNumber,
        title: detail.ghuName,
        destination: nextLoc,
        weight: detail.unitWeight,
        volume: detail.unitVolume,
        weightDisplay: weightText,
        volumeDisplay: volumeText,
        quantity: detail.quantity ?? 0,
        branchCode: detail.parentNextLocationCode,
        statusText: detail.parentStatus,
        isScanned: isScanned,
        isSelected: isSelected,
        hasDamage: detail.damage || detail.depsCount > 0,
        depsCount: detail.depsCount,
        onTap: isScanned ? null : () => controller.toggleGhuSelection(detail),
        onUndo: () => controller.undoScanGhu(detail),
        onDepsTap: () => ConsolidationDepsDialog.show(
          context: context,
          detail: detail,
          controller: controller,
        ),
      );
    });
  }
}
