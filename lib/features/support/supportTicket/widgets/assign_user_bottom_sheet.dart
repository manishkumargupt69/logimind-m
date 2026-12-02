import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/support_controller.dart';

class AssignUserBottomSheet {
  static void show(
      BuildContext context,
      String ticketId,
      SupportController controller, {
        String? departmentId,
        bool isReassign = false,
      }) {
    // Reset fields and fetch assignable users filtered by department
    controller.clearAssignFields();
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
                    isReassign ? 'Re-assign Ticket' : 'assign_ticket'.tr,
                    style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // User Dropdown
              Obx(
                () => SearchableDropdown<String>(
                  label: isReassign ? 'Re-assign to *' : '${'select_user'.tr} *',
                  hint: 'select_user'.tr,
                  value: controller.selectedAssignUser.value.isEmpty
                      ? null
                      : controller.selectedAssignUser.value,
                  isRequired: true,
                  items: controller.assignableUsers.map((user) {
                    return SearchableDropdownItem<String>(
                      value: user['id'].toString(),
                      label: user['nameCode']?.toString() ??
                          user['name']?.toString() ??
                          'unknown_user'.tr,
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      controller.selectedAssignUser.value = value;
                    }
                  },
                ),
              ),

              const SizedBox(height: 16),

              if (!isReassign) ...[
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
              ],

              // Remarks/Remarks field
              CustomTextField(
                controller: isReassign ? controller.statusRemarksController : controller.assignRemarksController,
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
                    controller.assignTicket(ticketId);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.theme.primaryColor,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(isReassign ? 'Reassign' : 'assign_ticket'.tr),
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