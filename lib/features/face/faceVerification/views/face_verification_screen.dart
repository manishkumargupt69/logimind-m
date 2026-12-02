import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:transportation/core/widgets/buttons/common_form_action_bar.dart';
import 'package:transportation/core/widgets/pages/common_module_page.dart';
import 'package:transportation/features/face/shared/views/widgets/face_camera_preview_with_overlay.dart';
import 'package:transportation/features/face/shared/views/widgets/face_entity_selection_section.dart';
import 'package:transportation/features/face/shared/views/widgets/face_entity_summary_card.dart';
import '../controllers/face_verification_controller.dart';

class FaceVerificationScreen extends GetView<FaceVerificationController> {
  const FaceVerificationScreen({super.key});

  void _handleBackPress() {
    if (controller.workflowStep.value != WorkflowStep.selectUser) {
      controller.cancelCameraToSelection();
    } else {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBackPress();
      },
      child: CommonModulePage(
        backgroundColor: theme.scaffoldBackgroundColor,
        title: 'face_verification'.tr,
        subtitle: 'entity_verification_face_match'.tr,
        showSearch: false,
        showFilterSort: false,
        showRefresh: false,
        showBackButton: true,
        onBackPressed: _handleBackPress,
        bottomNavigationBar: Obx(() {
          final step = controller.workflowStep.value;
          if (step == WorkflowStep.selectUser) {
            final entity = controller.selectedEntity.value;
            return CommonFormActionBar(
              onCancel: () => Get.back(),
              cancelLabel: 'cancel'.tr,
              onNext: entity == null ? null : controller.proceedToCamera,
              nextLabel: 'proceed'.tr,
            );
          } else if (step == WorkflowStep.review) {
            return CommonFormActionBar(
              onCancel: controller.restartWorkflow,
              cancelLabel: 'retake_photo'.tr,
              onSubmit: controller.verifyFace,
              submitLabel: 'confirm_verify'.tr,
            );
          }
          return const SizedBox.shrink();
        }),
        body: Obx(() => _buildBody(context)),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (controller.workflowStep.value) {
      case WorkflowStep.selectUser:
        return _buildSelectionStep(context);
      case WorkflowStep.cameraCapture:
        return _buildCameraCaptureStep(context);
      case WorkflowStep.review:
        return _buildReviewStep(context);
    }
  }

  Widget _buildSelectionStep(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Obx(() => FaceEntitySelectionSection(
            selectedEntityType: controller.selectedEntityType.value,
            selectedEntity: controller.selectedEntity.value,
            onEntityTypeChanged: controller.onEntityTypeChanged,
            onEntitySelected: controller.onEntitySelected,
          )),
    );
  }

  Widget _buildCameraCaptureStep(BuildContext context) {
    final theme = context.theme;

    return Column(
      children: [
        // Camera Preview
        Expanded(
          child: Obx(() => FaceCameraPreviewWithOverlay(
                permissionDenied: controller.permissionDenied.value,
                initializingCamera: controller.initializingCamera.value,
                cameraController: controller.cameraController.value,
                onRequestPermission: controller.retryPermissionAndInitCamera,
              )),
        ),

        // Bottom Controls
        Container(
          color: theme.colorScheme.surfaceContainerHighest,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface, size: 28),
                onPressed: controller.cancelCameraToSelection,
              ),
              Obx(() => GestureDetector(
                    onTap: controller.processingCapture.value ? null : controller.takePicture,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: theme.colorScheme.onSurface, width: 4),
                        color: theme.primaryColor,
                      ),
                      child: controller.processingCapture.value
                          ? CircularProgressIndicator(color: theme.colorScheme.onPrimary)
                          : Icon(Icons.camera_alt, color: theme.colorScheme.onPrimary, size: 32),
                    ),
                  )),
              const SizedBox(width: 48), // Spacer balance
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewStep(BuildContext context) {
    final theme = context.theme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/lottie/sucessTick.json',
            height: 100,
            repeat: false,
          ),
          const SizedBox(height: 8),
          Text(
            'photo_captured_success'.tr,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          // Single Captured Photo Card
          Obx(() {
            final path = controller.capturedPath.value;
            if (path == null) return const SizedBox.shrink();

            return Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.primaryColor, width: 3),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(File(path), fit: BoxFit.cover),
              ),
            );
          }),

          const SizedBox(height: 24),

          // Selected Entity Info Badge
          Obx(() => FaceEntitySummaryCard(
                entity: controller.selectedEntity.value,
              )),
        ],
      ),
    );
  }
}
