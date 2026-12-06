import 'package:flutter/material.dart';
import '../../../shared/widgets/hub_deps_dialog.dart';
import '../../controllers/de_consolidation_controller.dart';
import '../../models/de_consolidation_model.dart';

class DeConsolidationDepsDialog {
  static Future<void> show({
    required BuildContext context,
    required DeConsolidationItem item,
    required DeConsolidationController controller,
  }) async {
    final effectiveCnId = (item.cnId != null && item.cnId!.isNotEmpty)
        ? item.cnId!
        : (item.cnNumber.isNotEmpty ? item.cnNumber : item.fcNumber);

    await HubDepsDialog.show(
      context: context,
      cnId: effectiveCnId,
      docNumber: item.cnNumber.isNotEmpty ? item.cnNumber : item.fcNumber,
      packageNumber: item.ghuNumber,
      handler: controller,
      onIncidentsLoaded: (count) {
        if (count > 0) {
          item.depsCount = count;
          item.damage = true;
        }
      },
    );
  }
}
