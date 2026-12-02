import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../controllers/support_controller.dart';
import 'package:transportation/core/widgets/widgets.dart';

class CreateTicketScreen extends GetView<SupportController> {
  const CreateTicketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isEditing = controller.currentTicketDetails != null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchApplicationMasterAndSetUrl();
    });
    return Scaffold(
      backgroundColor: Get.isDarkMode
          ? AppColors.black
          : AppColors.white,
      appBar: GradientAppBar(
        title: isEditing ? 'edit_ticket'.tr : 'create_ticket'.tr,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Support Type
            Obx(
                  () => SearchableDropdown<String>(
                label: '${'support_type'.tr} *',
                hint: 'select_support_type'.tr,
                value: controller.selectedSupportType.value.isEmpty
                    ? null
                    : controller.selectedSupportType.value,
                items: controller.supportTypes
                    .map(
                      (e) => SearchableDropdownItem(
                    value: e['id']!,
                    label: e['name']!,
                  ),
                )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    controller.selectedSupportType.value = val;
                  }
                },
              ),
            ),
            const SizedBox(height: 16),

            // Concern Department
            Obx(
                  () => LazyMockupSearchableDropdown<String>(
                label: '${'concern_department'.tr} *',
                hint: 'select_department'.tr,
                value: controller.selectedDepartment.value.isEmpty
                    ? null
                    : controller.selectedDepartment.value,
                endpoint: Endpoints.searchDepartment(),
                optionLabel: 'nameCode',
                optionValue: 'id',
                labelField: 'nameCode',
                selectedOptionData: controller.currentTicketDetails?['department'],
                payload: const {
                  "select": {"id": true, "nameCode": true}
                },
                onChanged: (val) {
                  controller.selectedDepartment.value = val ?? '';
                  // Clear dependent sub-dropdowns
                  controller.selectedProcess.value = '';
                  controller.selectedSubProcess.value = '';
                  controller.selectedProblemType.value = '';
                },
              ),
            ),
            const SizedBox(height: 16),

            // Process (Conditional)
            Obx(() {
              if (controller.selectedDepartment.value.isEmpty) {
                return const SizedBox.shrink();
              }
              return Column(
                children: [
                  LazyMockupSearchableDropdown<String>(
                    label: '${'process'.tr} *',
                    hint: 'select_process'.tr,
                    value: controller.selectedProcess.value.isEmpty
                        ? null
                        : controller.selectedProcess.value,
                    endpoint: Endpoints.searchProcess(),
                    optionLabel: 'nameCode',
                    optionValue: 'id',
                    labelField: 'nameCode',
                    selectedOptionData: controller.currentTicketDetails?['process'],
                    payload: {
                      "select": {"id": true, "nameCode": true},
                      "filters": {
                        "departmentId": {"equals": controller.selectedDepartment.value}
                      }
                    },
                    onChanged: (val) {
                      controller.selectedProcess.value = val ?? '';
                      // Clear dependent sub-dropdowns
                      controller.selectedSubProcess.value = '';
                      controller.selectedProblemType.value = '';
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              );
            }),

            // Sub Process (Conditional)
            Obx(() {
              if (controller.selectedProcess.value.isEmpty) {
                return const SizedBox.shrink();
              }
              return Column(
                children: [
                  LazyMockupSearchableDropdown<String>(
                    label: '${'sub_process'.tr} *',
                    hint: 'select_sub_process'.tr,
                    value: controller.selectedSubProcess.value.isEmpty
                        ? null
                        : controller.selectedSubProcess.value,
                    endpoint: Endpoints.searchSubProcess(),
                    optionLabel: 'nameCode',
                    optionValue: 'id',
                    labelField: 'nameCode',
                    selectedOptionData: controller.currentTicketDetails?['subProcess'],
                    payload: {
                      "select": {"id": true, "nameCode": true},
                      "filters": {
                        "processId": {"equals": controller.selectedProcess.value}
                      }
                    },
                    onChanged: (val) {
                      controller.selectedSubProcess.value = val ?? '';
                      // Clear dependent sub-dropdowns
                      controller.selectedProblemType.value = '';
                      controller.resolveTicketOwner();
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              );
            }),

            // Problem Type (Conditional)
            Obx(() {
              if (controller.selectedSubProcess.value.isEmpty) {
                return const SizedBox.shrink();
              }
              return Column(
                children: [
                  LazyMockupSearchableDropdown<String>(
                    label: 'problem_type'.tr,
                    hint: 'select_problem_type'.tr,
                    value: controller.selectedProblemType.value.isEmpty
                        ? null
                        : controller.selectedProblemType.value,
                    endpoint: Endpoints.searchProblemType(),
                    optionLabel: 'name',
                    optionValue: 'id',
                    labelField: 'name',
                    selectedOptionData: controller.currentTicketDetails?['problemType'],
                    payload: {
                      "select": {"id": true, "name": true},
                      "filters": {
                        "subProcessId": {"equals": controller.selectedSubProcess.value}
                      }
                    },
                    onChanged: (val) {
                      controller.selectedProblemType.value = val ?? '';
                      controller.resolveTicketOwner();
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              );
            }),

            // Application
            Obx(
                  () => LazyMockupSearchableDropdown<String>(
                label: 'application'.tr,
                hint: 'select_application'.tr,
                value: controller.selectedApplication.value.isEmpty
                    ? null
                    : controller.selectedApplication.value,
                endpoint: Endpoints.searchApplication(),
                optionLabel: 'applicationName',
                optionValue: 'id',
                labelField: 'applicationName',
                selectedOptionData: controller.currentTicketDetails?['application'],
                payload: const {
                  "select": {"id": true, "applicationName": true}
                },
                onChanged: (val) {
                  controller.selectedApplication.value = val ?? '';
                },
              ),
            ),
            const SizedBox(height: 16),

            // App Environment
            Obx(
                  () => LazyMockupSearchableDropdown<String>(
                label: 'app_environment'.tr,
                hint: 'select_environment'.tr,
                value: controller.selectedAppEnvironment.value.isEmpty
                    ? null
                    : controller.selectedAppEnvironment.value,
                endpoint: Endpoints.searchGeneralCode(),
                optionLabel: 'codeValue',
                optionValue: 'id',
                labelField: 'codeValue',
                selectedOptionData: controller.currentTicketDetails?['appEnvironment'],
                payload: const {
                  "filters": {"codeType": "AppEnv"},
                  "select": {"id": true, "codeValue": true}
                },
                onChanged: (val) {
                  controller.selectedAppEnvironment.value = val ?? '';
                },
              ),
            ),
            const SizedBox(height: 16),

            // App URL
            Obx(() => CustomReadOnlyField(
              label: 'app_url'.tr,
              value: controller.appUrl.value,
            )),
            const SizedBox(height: 16),

            // Priority and Severity
            Row(
              children: [
                Expanded(
                  child: Obx(
                        () => LazyMockupSearchableDropdown<String>(
                      label: '${'priority'.tr} *',
                      hint: 'select_priority'.tr,
                      value: controller.selectedPriority.value.isEmpty
                          ? null
                          : controller.selectedPriority.value,
                      endpoint: Endpoints.searchGeneralCode(),
                      optionLabel: 'codeValue',
                      optionValue: 'id',
                      labelField: 'codeValue',
                      selectedOptionData: controller.currentTicketDetails?['priority'],
                      payload: const {
                        "filters": {"codeType": "Priority"},
                        "select": {"id": true, "codeValue": true}
                      },
                      onChanged: (val) {
                        controller.selectedPriority.value = val ?? '';
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Obx(
                        () => LazyMockupSearchableDropdown<String>(
                      label: '${'severity'.tr} *',
                      hint: 'select_severity'.tr,
                      value: controller.selectedSeverity.value.isEmpty
                          ? null
                          : controller.selectedSeverity.value,
                      endpoint: Endpoints.searchGeneralCode(),
                      optionLabel: 'codeValue',
                      optionValue: 'id',
                      labelField: 'codeValue',
                      selectedOptionData: controller.currentTicketDetails?['severity'],
                      payload: const {
                        "filters": {"codeType": "SupportTicketSeverity"},
                        "select": {"id": true, "codeValue": true}
                      },
                      onChanged: (val) {
                        controller.selectedSeverity.value = val ?? '';
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Remarks
            CustomTextField(
              label: 'remarks'.tr,
              controller: controller.remarksController,
              hintText: 'enter_remarks'.tr,
            ),
            const SizedBox(height: 16),

            // Summary
            CustomTextField(
              label: 'summary'.tr,
              isRequired: true,
              controller: controller.summaryController,
              hintText: 'enter_type_summary'.tr,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),


            // Reported By Dropdown
            Obx(() => LazyMockupSearchableDropdown<String>(
              label: 'Reported By *',
              hint: 'Select Employee',
              value: controller.reportedBy.value.isEmpty ? null : controller.reportedBy.value,
              endpoint: Endpoints.searchEmployee(),
              optionLabel: 'nameCode',
              optionValue: 'id',
              labelField: 'nameCode',
              selectedOptionData: controller.currentTicketDetails?['reportedBy'],
              payload: const {
                "select": {"id": true, "nameCode": true}
              },
              onChanged: (val) => controller.reportedBy.value = val ?? '',
            )),
            const SizedBox(height: 16),

            // Ticket Owner Dropdown (Conditional & Mandatory)
            Obx(() {
              if (controller.selectedDepartment.value.isEmpty) {
                return const SizedBox.shrink();
              }
              return Column(
                children: [
                  LazyMockupSearchableDropdown<String>(
                    label: 'Ticket Owner *',
                    hint: 'Select Owner',
                    value: controller.selectedTicketOwner.value.isEmpty
                        ? null
                        : controller.selectedTicketOwner.value,
                    endpoint: Endpoints.searchEmployee(),
                    optionLabel: 'nameCode',
                    optionValue: 'id',
                    labelField: 'nameCode',
                    selectedOptionData: controller.ticketOwnerDisplayName.value.isNotEmpty
                        ? {
                      "id": controller.selectedTicketOwner.value,
                      "nameCode": controller.ticketOwnerDisplayName.value
                    }
                        : controller.currentTicketDetails?['ticketOwner'],
                    payload: {
                      "select": {"id": true, "nameCode": true},
                      if (controller.selectedDepartment.value.isNotEmpty)
                        "filters": {
                          "departmentId": {"equals": controller.selectedDepartment.value}
                        }
                    },
                    onChanged: (val) =>
                    controller.selectedTicketOwner.value = val ?? '',
                  ),
                  const SizedBox(height: 16),
                ],
              );
            }),

            // Reference Number
            CustomTextField(
              label: 'Reference Number',
              controller: controller.referenceNumberController,
              hintText: 'Enter reference number',
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // Details
            CustomTextField(
              label: 'details'.tr,
              isRequired: true,
              controller: controller.detailsController,
              hintText: 'enter_type_details'.tr,
              maxLines: 3,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 20),

            // Dotted/Mockup style Upload Selector Box
            Obx(() {
              final files = controller.attachments.toList();
              return CustomUploadField(
                label: 'upload_files'.tr,
                files: files,
                onTap: () => controller.pickImage(context),
                onRemove: (index) => controller.attachments.removeAt(index),
              );
            }),

            const SizedBox(height: 30),

            // Submit Button
            Obx(
                  () => CustomButton(
                text: 'save'.tr,
                onPressed: controller.submitTicket,
                isLoading: controller.isLoading.value,
                gradient: LinearGradient(
                  colors: [
                    Color.alphaBlend(
                      Colors.white.withValues(alpha: 0.35), // Glowing top-left highlight
                      context.theme.primaryColor,
                    ),
                    Color.alphaBlend(
                      Colors.white.withValues(alpha: 0.10), // Smooth transitional middle
                      context.theme.primaryColor,
                    ),
                    Color.alphaBlend(
                      Colors.black.withValues(alpha: 0.18), // Deep rich bottom-right
                      context.theme.primaryColor,
                    ),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}