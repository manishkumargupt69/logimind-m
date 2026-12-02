import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/support_controller.dart';

class UpdateStatusBottomSheet {
  static void show(
      BuildContext context,
      String ticketId,
      String currentStatusId,
      SupportController controller, {
        String? departmentId,
      }) {
    // Reset status fields
    controller.statusRemarksController.clear();
    controller.selectedNextStatus.value = '';
    controller.selectedAssignUser.value = '';

    // Fetch valid next statuses and users
    controller.fetchNextStatuses(currentStatusId);
    controller.fetchAssignableUsers(departmentId: departmentId);

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Update Status',
                    style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Status Dropdown
              Obx(() {
                if (controller.nextStatuses.isEmpty) {
                  return const Center(child: Text("No next status available"));
                }
                return SearchableDropdown<String>(
                  label: 'Select Status *',
                  hint: 'Select Status',
                  value: controller.selectedNextStatus.value.isEmpty ? null : controller.selectedNextStatus.value,
                  isRequired: true,
                  items: controller.nextStatuses.map((status) {
                    return SearchableDropdownItem<String>(
                      value: status['id'].toString(),
                      label: status['codeValue'] ?? 'Unknown',
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      controller.selectedNextStatus.value = value;
                    }
                  },
                );
              }),

              const SizedBox(height: 16),

              CustomTextField(
                controller: controller.rcaController,
                label: 'RCA'.tr,
                hintText: 'enter_rca'.tr,
                maxLines: 1,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: controller.solutionProvideController,
                label: 'Solution Provide'.tr,
                hintText: 'enter_solution'.tr,
                maxLines: 1,
              ),
              const SizedBox(height: 16),
              Obx(
                    () => CheckboxListTile(
                  value: controller.repeat.value,
                  onChanged: (value) {
                    controller.repeat.value = value ?? false;
                  },
                  title: Text('Is Repeat?'.tr),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ),

              const SizedBox(height: 16),

              // Remarks Field
              CustomTextField(
                controller: controller.statusRemarksController,
                label: 'remarks'.tr,
                hintText: 'enter_remarks'.tr,
                maxLines: 3,
              ),

              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (controller.selectedNextStatus.value.isNotEmpty) {
                      controller.updateTicketStatus(
                        ticketId,
                        assignedToId: controller.selectedAssignUser.value.isNotEmpty
                            ? controller.selectedAssignUser.value
                            : null,
                      );
                    } else {
                      Get.snackbar('Error', 'Please select a status');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.theme.primaryColor,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Update Status'),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    ).whenComplete(() {
      controller.clearAssignFields();
    });
  }
}