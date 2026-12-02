import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';

import '../../controllers/mechanic_assignment_controller.dart';
import '../../models/mechanic_assignment_model.dart';
import 'mechanic_search_dropdown.dart';

class ReassignMechanicDialog extends StatefulWidget {
  final JobSheetWorkItem item;

  const ReassignMechanicDialog({super.key, required this.item});

  @override
  State<ReassignMechanicDialog> createState() => _ReassignMechanicDialogState();
}

class _ReassignMechanicDialogState extends State<ReassignMechanicDialog> {
  late final TextEditingController reasonCtrl;

  @override
  void initState() {
    super.initState();
    reasonCtrl = TextEditingController();
    final controller = Get.find<MechanicAssignmentController>();
    controller.selectedMechanicInSheet.value = null;
  }

  @override
  void dispose() {
    reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MechanicAssignmentController>();

    return Obx(() => CommonFormDialog(
          title: "Reassign Mechanic",
          onClose: () => Get.back(),
          showCloseButton: true,
          closeButtonText: "Cancel",
          showSaveAndCloseButton: true,
          saveAndCloseButtonText: "Reassign",
          isSavingAndClosing: controller.isSubmitting.value,
          onSaveAndClose: () async {
            if (controller.selectedMechanicInSheet.value == null) {
              showCommonDialog(title: "Validation Error", message: "Please select a new mechanic", isError: true);
              return;
            }
            if (reasonCtrl.text.trim().isEmpty) {
              showCommonDialog(title: "Validation Error", message: "Reason is mandatory", isError: true);
              return;
            }
            await controller.submitReassignment(widget.item, reasonCtrl.text.trim());
          },
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MechanicSearchDropdown(
                label: "New Mechanic",
                hint: "Select New Mechanic",
                value: controller.selectedMechanicInSheet.value?.id,
                workSubGroupId: controller.selectedWorkItem.value?.workSubGroupId,
                onMechanicSelected: (mechanic) {
                  controller.selectedMechanicInSheet.value = mechanic;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: reasonCtrl,
                label: "Reason",
                hintText: "Enter reason for reassignment...",
                isRequired: true,
                maxLines: 1,
              ),
            ],
          ),
        ));
  }
}
