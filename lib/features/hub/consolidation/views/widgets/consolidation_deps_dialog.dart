import 'package:flutter/material.dart';
import '../../../shared/widgets/hub_deps_dialog.dart';
import '../../controllers/consolidation_controller.dart';
import '../../models/consolidation_model.dart';

class ConsolidationDepsDialog {
  static Future<void> show({
    required BuildContext context,
    required ConsolidationGhuDetail detail,
    required ConsolidationController controller,
  }) async {
    final effectiveCnId = (detail.parentGcId != null && detail.parentGcId!.isNotEmpty)
        ? detail.parentGcId!
        : (detail.parentGcNumber ?? '');

    await HubDepsDialog.show(
      context: context,
      cnId: effectiveCnId,
      docNumber: detail.parentGcNumber ?? '',
      packageNumber: detail.displayPackageNumber,
      handler: controller,
      onIncidentsLoaded: (count) {
        if (count > 0) {
          detail.depsCount = count;
          detail.damage = true;
        }
      },
    );
  }
}
