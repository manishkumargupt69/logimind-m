import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/features/hub/consolidation/controllers/consolidation_controller.dart';

/// Clean & Minimal Consolidation Summary Dialog
class ConsolidationDetailsDialog extends StatelessWidget {
  final ConsolidationController controller;

  const ConsolidationDetailsDialog({
    super.key,
    required this.controller,
  });

  static void show(BuildContext context, ConsolidationController controller) {
    Get.dialog(
      CommonFormDialog(
        title: 'consolidation_summary'.tr,
        showSaveButton: false,
        showSaveAndCloseButton: false,
        showCloseButton: true,
        closeButtonText: 'close'.tr,
        maxWidth: 380,
        contentPadding: const EdgeInsets.all(12),
        content: ConsolidationDetailsDialog(controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final totalGhus = controller.totalGhusCount;
      final totalGcs = controller.totalGcsCount;
      final totalWeight = controller.totalWeight;
      final totalVolume = controller.totalVolume;

      final formattedWeight = totalWeight.toStringAsFixed(totalWeight is int ? 0 : 1);
      final formattedVolume = totalVolume.toStringAsFixed(totalVolume is int ? 0 : 1);

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _buildMetricItem(context, label: 'total_ghus'.tr, value: '$totalGhus'),
                _buildDivider(theme),
                _buildMetricItem(context, label: 'total_cns'.tr, value: '$totalGcs'),
              ],
            ),
            const SizedBox(height: 10),
            Divider(height: 1, thickness: 0.6, color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildMetricItem(context, label: 'total_weight'.tr, value: '$formattedWeight kg'),
                _buildDivider(theme),
                _buildMetricItem(context, label: 'total_volume'.tr, value: '$formattedVolume CFT'),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildMetricItem(BuildContext context, {required String label, required String value}) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(ThemeData theme) {
    return Container(
      height: 20,
      width: 1,
      color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
      margin: const EdgeInsets.symmetric(horizontal: 12),
    );
  }
}
