import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';

import '../../controllers/mechanic_assignment_controller.dart';
import 'mechanic_card.dart';
import 'mechanic_search_dropdown.dart';

class FabReassignDialog extends StatefulWidget {
  const FabReassignDialog({super.key});

  @override
  State<FabReassignDialog> createState() => _FabReassignDialogState();
}

class _FabReassignDialogState extends State<FabReassignDialog> {
  late final TextEditingController remarkCtrl;

  @override
  void initState() {
    super.initState();
    remarkCtrl = TextEditingController();
    final controller = Get.find<MechanicAssignmentController>();
    controller.selectedMechanicsForFAB.clear();

    if (controller.selectedJobSheetIds.length == 1) {
      final selectedId = controller.selectedJobSheetIds.first;
      final selectedItem = controller.items.where((item) => item.id == selectedId).firstOrNull;
      if (selectedItem != null && selectedItem.jobSheetId.isNotEmpty) {
        controller.selectedJobSheetIdForFAB.value = selectedItem.jobSheetId;
      } else {
        controller.selectedJobSheetIdForFAB.value = selectedId;
      }
    } else {
      controller.selectedJobSheetIdForFAB.value = null;
    }
  }

  @override
  void dispose() {
    remarkCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MechanicAssignmentController>();

    final Set<String> seenIds = {};
    final List<SearchableDropdownItem<String>> localJobSheetItems = [];
    for (var item in controller.jobSheets) {
      if (item.jobSheetId.isNotEmpty && !seenIds.contains(item.jobSheetId)) {
        seenIds.add(item.jobSheetId);
        localJobSheetItems.add(
          SearchableDropdownItem<String>(
            label: "${item.vehicleNumber ?? ''} (${item.jobSheetNumber ?? ''})",
            value: item.jobSheetId,
          ),
        );
      }
    }

    return Obx(() => CommonFormDialog(
          title: "Reassign Mechanics",
          onClose: () => Get.back(),
          showCloseButton: true,
          closeButtonText: "Cancel",
          showSaveAndCloseButton: true,
          saveAndCloseButtonText: "Submit",
          isSavingAndClosing: controller.isSubmitting.value,
          onSaveAndClose: () async {
            if (controller.selectedJobSheetIdForFAB.value == null) {
              showCommonDialog(title: "Validation Error", message: "Please select a job sheet", isError: true);
              return;
            }
            if (controller.selectedMechanicsForFAB.isEmpty) {
              showCommonDialog(title: "Validation Error", message: "Please select at least one mechanic", isError: true);
              return;
            }
            if (remarkCtrl.text.trim().isEmpty) {
              showCommonDialog(title: "Validation Error", message: "Remark is mandatory", isError: true);
              return;
            }
            await controller.submitFABReassignment(remarkCtrl.text.trim());
          },
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SearchableDropdown<String>(
                label: "Job Sheet Number",
                hint: "Select Job Sheet Number",
                items: localJobSheetItems,
                value: controller.selectedJobSheetIdForFAB.value,
                onChanged: (id) {
                  controller.selectedJobSheetIdForFAB.value = id;
                },
              ),
              const SizedBox(height: 16),
              MechanicSearchDropdown(
                label: "New Mechanics",
                hint: "Select Mechanic",
                value: null,
                workSubGroupId: controller.selectedWorkItem.value?.workSubGroupId,
                onMechanicSelected: (mechanic) {
                  if (!controller.selectedMechanicsForFAB.any((m) => m.id == mechanic.id)) {
                    controller.selectedMechanicsForFAB.add(mechanic);
                  }
                },
              ),
              const SizedBox(height: 12),
              if (controller.selectedMechanicsForFAB.isNotEmpty)
                Column(
                  children: controller.selectedMechanicsForFAB
                      .map((m) => MechanicCard(
                            mechanic: m,
                            onDelete: () => controller.selectedMechanicsForFAB.removeWhere((x) => x.id == m.id),
                          ))
                      .toList(),
                ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: remarkCtrl,
                label: "Remarks",
                hintText: "Enter remarks...",
                isRequired: true,
                maxLines: 1,
              ),
            ],
          ),
        ));
  }
}
