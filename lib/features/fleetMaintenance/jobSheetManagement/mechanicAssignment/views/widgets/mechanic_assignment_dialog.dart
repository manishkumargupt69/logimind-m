import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:transportation/core/widgets/widgets.dart';
import '../../controllers/mechanic_assignment_controller.dart';
import '../../models/mechanic_assignment_model.dart';
import 'mechanic_card.dart';
import 'mechanic_search_dropdown.dart';

class MechanicAssignmentDialog extends StatelessWidget {
  final JobSheetWorkItem item;

  const MechanicAssignmentDialog({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MechanicAssignmentController>();

    return Obx(() => CommonFormDialog(
      title: "Assign Mechanic - ${item.jobSheetNumber}",
      onClose: () {
        controller.clearAssignment();
        Get.back();
      },
      showCloseButton: true,
      closeButtonText: "Clear",
      onCloseButton: () => controller.clearAssignment(),
      showSaveAndCloseButton: true,
      saveAndCloseButtonText: "Assign",
      isSavingAndClosing: controller.isSubmitting.value,
      onSaveAndClose: controller.assignedMechanicsToSubmit.isEmpty
          ? null
          : () => controller.submitAssignment(),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Assign New Mechanic",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 12),
          MechanicSearchDropdown(
            label: "Mechanic Name",
            hint: "Select Mechanic",
            value: controller.selectedMechanicInSheet.value?.id,
            workSubGroupId: controller.selectedWorkItem.value?.workSubGroupId,
            onMechanicSelected: (mechanic) {
              controller.selectedMechanicInSheet.value = mechanic;
              controller.addMechanicToAssignment();
            },
          ),
          const SizedBox(height: 20),
          if (controller.assignedMechanicsToSubmit.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  "No mechanics added yet",
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                ),
              ),
            )
          else
            Column(
              children: controller.assignedMechanicsToSubmit
                  .map((m) => MechanicCard(
                        mechanic: m,
                        onDelete: () =>
                            controller.removeMechanicFromAssignment(m.id),
                      ))
                  .toList(),
            ),
        ],
      ),
    ));
  }
}
