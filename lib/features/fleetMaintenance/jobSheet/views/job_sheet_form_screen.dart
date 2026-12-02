import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../controllers/job_sheet_form_controller.dart';
import '../controllers/job_sheet_controller.dart';
import 'package:transportation/core/widgets/widgets.dart';

// Modular steps
import 'steps/step1_vehicle_job_details.dart';
import 'steps/step2_driver_complaints.dart';
import 'steps/step3_on_road_maintenance.dart';
import 'steps/step4_work_list.dart';
import 'steps/step5_material_requirements.dart';
import 'steps/step6_tools_verification.dart';
import 'steps/step6_documents.dart';
import 'steps/step7_deleted_pm_tasks.dart';
import 'steps/step8_review_submit.dart';

class JobSheetFormScreen extends GetView<JobSheetFormController> {
  const JobSheetFormScreen({super.key});

  static final RxBool showSubGroupWarning = false.obs;

  Future<void> _handleStepTap(BuildContext context, int targetStep) async {
    final currentStep = controller.currentStep.value;
    if (targetStep == currentStep) return;

    if (targetStep > currentStep) {
      // 1. Moving forward: Always validate and save current step data first (same as Next button)
      controller.isLoading.value = true;
      final success = await controller.saveIntermediateStepData();
      controller.isLoading.value = false;
      if (!success) {
        return; // Block navigation and keep user on the current tab if validation/saving fails
      }
    } else {
      // 2. Moving backward: Check for unsaved changes and show confirmation dialog
      final currentPayload = controller.buildPayload();
      final bool hasChanges = controller.lastSavedPayload == null ||
          jsonEncode(controller.lastSavedPayload) != jsonEncode(currentPayload) ||
          controller.hasRevertedPmItem.value;

      if (hasChanges) {
        final result = await showDialog<String>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Unsaved Changes',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              content: const Text(
                'You have unsaved changes in this tab. Would you like to save them before switching tabs?',
                style: TextStyle(fontSize: 14),
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, 'cancel'),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 4),
                    TextButton(
                      onPressed: () => Navigator.pop(context, 'discard'),
                      child: const Text(
                        'Discard',
                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, 'save'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text(
                        'Save',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );

        if (result == 'cancel' || result == null) {
          return; // Stay on the current step
        }

        if (result == 'save') {
          controller.isLoading.value = true;
          final success = await controller.saveIntermediateStepData();
          controller.isLoading.value = false;
          if (!success) {
            return; // Block navigation if validation or saving fails
          }
        }
      }
    }

    // 3. Lazy load target step data
    controller.isLoading.value = true;
    try {
      if ((targetStep == 1 || targetStep == 3) && !controller.isEditMode) {
        await controller.fetchPmChecklistAndHistory();
      }
      if (targetStep == 4) {
        await controller.fetchMaterialsAgainstJobSheet();
      }
      if (targetStep == 5) {
        await controller.fetchActiveToolsByVehicle();
      }
      if (targetStep == 6) {
        await controller.fetchDocumentTypes();
      }
      if (targetStep == 7) {
        try {
          await controller.uploadDocumentsToServer();
        } catch (_) {
          return; // Block navigation if document uploads fail
        }
      }
    } finally {
      controller.isLoading.value = false;
    }

    // 4. Perform transition to selected step
    controller.goToStep(targetStep);
  }

  Widget _buildStepHeader(BuildContext context, int currentStep) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primaryColor = colorScheme.primary;

    final steps = [
      'Basic Details',
      'Driver Complaints',
      'On-Road Maintenance',
      'Work List',
      'Material Requirements',
      'Tools Verification',
      'Documents',
      'Missed Preventives',
      'Review & Submit',
    ];

    String title = steps[currentStep];
    if (currentStep == 1 && controller.editingComplaintIndex.value != -1) {
      title = 'Edit Complaint';
    }

    final totalSteps = steps.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      '${currentStep + 1}. $title',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E3E5C),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (currentStep == 0)
                    Obx(() {
                      if (!controller.isStep1Disabled) return const SizedBox.shrink();
                      return Tooltip(
                        message: controller.step1DisabledReason,
                        child: Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFFDE68A), width: 1),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.lock_rounded,
                                size: 11,
                                color: Color(0xFFD97706),
                              ),
                              SizedBox(width: 3),
                              Text(
                                'Locked',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFB45309),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Step ${currentStep + 1} of $totalSteps',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),

        Row(
          children: List.generate(totalSteps, (index) {
            final isActive = index <= currentStep;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _handleStepTap(context, index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Container(
                    height: 6,
                    margin: EdgeInsets.only(
                      right: index == totalSteps - 1 ? 0 : 6,
                    ),
                    decoration: BoxDecoration(
                      color: isActive ? primaryColor : const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildBottomActionBar(BuildContext context) {
    final step = controller.currentStep.value;
    final isFirst = step == 0;
    final isLast = step == 8;
    final bool busy =
        controller.isSubmitting.value || controller.isLoading.value;
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF26394D).withOpacity(0.15),
            offset: const Offset(0, -20),
            blurRadius: 30,
            spreadRadius: -10,
          ),
        ],
      ),
      child: Row(
        children: [
          // PREV BUTTON: Visible on Steps 2 to 8
          if (!isFirst) ...[
            Expanded(
              child: SizedBox(
                height: 42,
                child: OutlinedButton(
                  onPressed: busy ? null : () => controller.goToStep(step - 1),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade300, width: 1.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    foregroundColor: Colors.grey.shade700,
                    padding: EdgeInsets.zero,
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chevron_left, size: 16),
                        SizedBox(width: 2),
                        Text(
                          'Prev',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],

          // SAVE BUTTON: Always visible in every tab
          Expanded(
            child: SizedBox(
              height: 42,
              child: OutlinedButton(
                onPressed: busy
                    ? null
                    : () async {
                        final success = await controller.saveIntermediateStepData();
                        if (success) {
                          if (Get.isRegistered<JobSheetController>()) {
                            Get.find<JobSheetController>().fetch(reset: true);
                          }
                          final jsNo = controller.jobSheetNumber.value.isNotEmpty
                              ? controller.jobSheetNumber.value
                              : 'record';
                          showCommonDialog(
                            title: 'Success',
                            message: 'Job Sheet ($jsNo) has been successfully saved.',
                            onConfirm: () {
                              Get.back();
                            },
                          );
                        }
                      },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.grey.shade300, width: 1.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  foregroundColor: Colors.grey.shade700,
                  padding: EdgeInsets.zero,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (controller.isSubmitting.value)
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.grey,
                          ),
                        )
                      else
                        const Icon(Icons.save_outlined, size: 16),
                      const SizedBox(width: 3),
                      Text(
                        'save'.tr,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),

          // SUBMIT BUTTON: Always visible in every tab
          Expanded(
            child: SizedBox(
              height: 42,
              child: ElevatedButton(
                onPressed: busy
                    ? null
                    : () async {
                        await controller.submitFinalForm();
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.zero,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (controller.isSubmitting.value)
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      else ...[
                        const Icon(Icons.check_circle_outline, size: 16),
                        const SizedBox(width: 3),
                        const Text(
                          'Submit',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          // NEXT BUTTON: Visible on Steps 1 to 7
          if (!isLast) ...[
            const SizedBox(width: 6),
            Expanded(
              child: SizedBox(
                height: 42,
                child: ElevatedButton(
                  onPressed: busy ? null : () => controller.goToNextStep(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Next',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(Icons.chevron_right, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: Center(
          child: GestureDetector(
            onTap: () => Get.back(),
            child: const Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
        title: Obx(() {
          final jsNo = controller.jobSheetNumber.value;
          final titleText = controller.isEditMode
              ? (jsNo.isNotEmpty ? 'Edit Job Sheet ($jsNo)' : 'Edit Job Sheet')
              : 'Create Job Sheet';
          return Text(
            titleText,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 18,
            ),
          );
        }),
        centerTitle: false,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
                Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
                Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Obx(() {
        return Container(
          color: Get.isDarkMode ? AppColors.black : Colors.white,
          child: Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 8.0),
                      child: _buildStepHeader(
                        context,
                        controller.currentStep.value,
                      ),
                    ),
                    Expanded(
                      child: PageView(
                        physics: const NeverScrollableScrollPhysics(),
                        controller: controller.pageController,
                        onPageChanged: (idx) => controller.currentStep.value = idx,
                        children: const [
                          Step1VehicleAndJobDetails(),
                          Step2DriverComplaints(),
                          Step3OnRoadMaintenance(),
                          Step4WorkList(),
                          Step5MaterialRequirements(),
                          StepToolsVerification(),
                          Step6Documents(),
                          StepDeletedPmTasks(),
                          Step8ReviewSubmit(),
                        ],
                      ),
                    ),
                    _buildBottomActionBar(context),
                  ],
                ),
              ),
              if (controller.isLoading.value)
                Container(
                  color: Colors.black.withOpacity(0.2),
                  child: const Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        );
      }),
    );
  }
}
