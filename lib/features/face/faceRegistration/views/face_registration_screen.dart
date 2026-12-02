import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:transportation/core/widgets/buttons/common_form_action_bar.dart';
import 'package:transportation/core/widgets/pages/common_module_page.dart';
import 'package:transportation/features/face/shared/views/widgets/face_camera_preview_with_overlay.dart';
import 'package:transportation/features/face/shared/views/widgets/face_entity_selection_section.dart';
import 'package:transportation/features/face/shared/views/widgets/face_entity_summary_card.dart';
import '../controllers/face_registration_controller.dart';

class FaceRegistrationScreen extends GetView<FaceRegistrationController> {
  const FaceRegistrationScreen({super.key});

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
        titleWidget: Obx(() {
          final isReRegister = controller.selectedAction.value == RegistrationType.reRegister;
          return Text(
            isReRegister ? 'face_re_registration'.tr : 'face_registration'.tr,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          );
        }),
        subtitle: 'capture_register_face_profile'.tr,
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
            final isReReg = controller.selectedAction.value == RegistrationType.reRegister;
            return CommonFormActionBar(
              onCancel: controller.retakeAllPhotos,
              cancelLabel: 'retake_photos'.tr,
              onSubmit: controller.submitRegistration,
              submitLabel: isReReg ? 'submit_re_registration'.tr : 'submit_registration'.tr,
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
    final theme = context.theme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'registration_mode'.tr,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.primaryColor,
            ),
          ),
          const SizedBox(height: 10),
          Obx(() => Row(
                children: [
                  Expanded(
                    child: _buildActionTile(
                      context,
                      title: 'register_new_face'.tr,
                      isSelected: controller.selectedAction.value == RegistrationType.register,
                      icon: Icons.person_add_rounded,
                      onTap: () => controller.onActionSelected(RegistrationType.register),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionTile(
                      context,
                      title: 're_register_face'.tr,
                      isSelected: controller.selectedAction.value == RegistrationType.reRegister,
                      icon: Icons.manage_accounts_rounded,
                      onTap: () => controller.onActionSelected(RegistrationType.reRegister),
                    ),
                  ),
                ],
              )),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),

          Obx(() => FaceEntitySelectionSection(
                selectedEntityType: controller.selectedEntityType.value,
                selectedEntity: controller.selectedEntity.value,
                onEntityTypeChanged: controller.onEntityTypeChanged,
                onEntitySelected: controller.onEntitySelected,
              )),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required String title,
    required bool isSelected,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final theme = context.theme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? theme.primaryColor.withValues(alpha: 0.1) : theme.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? theme.primaryColor : theme.dividerColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? theme.primaryColor : theme.disabledColor, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? theme.primaryColor : theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraCaptureStep(BuildContext context) {
    final theme = context.theme;

    return Column(
      children: [
        // Top instruction bar
        Container(
          width: double.infinity,
          color: theme.colorScheme.surfaceContainerHighest,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Obx(() {
            final slot = controller.activeSlot.value;
            String slotText = 'front_photo'.tr;
            if (slot == 'left') slotText = 'left_profile_photo'.tr;
            if (slot == 'right') slotText = 'right_profile_photo'.tr;

            return Text(
              '${'capture_slot'.tr}: $slotText',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            );
          }),
        ),

        // Camera Preview
        Expanded(
          child: Obx(() => FaceCameraPreviewWithOverlay(
                permissionDenied: controller.permissionDenied.value,
                initializingCamera: controller.initializingCamera.value,
                cameraController: controller.cameraController.value,
                onRequestPermission: controller.retryPermissionAndInitCamera,
              )),
        ),

        // Bottom Controls & Slot Indicators
        Container(
          color: theme.colorScheme.surfaceContainerHighest,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Slot progress indicators
              Obx(() {
                final photos = controller.capturedPhotos;
                final active = controller.activeSlot.value;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSlotChip(
                      context,
                      label: 'front'.tr,
                      isCaptured: photos.containsKey('front'),
                      isActive: active == 'front',
                      onTap: () => controller.selectSlotForCapture('front'),
                    ),
                    _buildSlotChip(
                      context,
                      label: 'left'.tr,
                      isCaptured: photos.containsKey('left'),
                      isActive: active == 'left',
                      onTap: () => controller.selectSlotForCapture('left'),
                    ),
                    _buildSlotChip(
                      context,
                      label: 'right'.tr,
                      isCaptured: photos.containsKey('right'),
                      isActive: active == 'right',
                      onTap: () => controller.selectSlotForCapture('right'),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 16),

              // Capture Button
              Row(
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
                  Obx(() {
                    final allCaptured = controller.capturedPhotos.length >= 3;
                    return IconButton(
                      icon: Icon(
                        Icons.check_circle,
                        color: allCaptured ? Colors.green : theme.disabledColor,
                        size: 32,
                      ),
                      onPressed: allCaptured ? controller.goToReview : null,
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSlotChip(
    BuildContext context, {
    required String label,
    required bool isCaptured,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    final theme = context.theme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? theme.primaryColor.withValues(alpha: 0.2)
              : (isCaptured ? Colors.green.withValues(alpha: 0.2) : theme.dividerColor.withValues(alpha: 0.1)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? theme.primaryColor : (isCaptured ? Colors.green : theme.dividerColor),
            width: isActive ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isCaptured ? Icons.check_circle : Icons.camera_alt_outlined,
              size: 16,
              color: isCaptured ? Colors.green : (isActive ? theme.primaryColor : theme.disabledColor),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive ? theme.primaryColor : theme.colorScheme.onSurface,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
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
            'photos_captured_success'.tr,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          // Photo grid preview (Front, Left, Right)
          Obx(() {
            final photos = controller.capturedPhotos;
            return Row(
              children: [
                _buildPhotoPreviewCard(context, 'front'.tr, photos['front'], () => controller.selectSlotForCapture('front')),
                const SizedBox(width: 8),
                _buildPhotoPreviewCard(context, 'left'.tr, photos['left'], () => controller.selectSlotForCapture('left')),
                const SizedBox(width: 8),
                _buildPhotoPreviewCard(context, 'right'.tr, photos['right'], () => controller.selectSlotForCapture('right')),
              ],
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

  Widget _buildPhotoPreviewCard(BuildContext context, String label, String? path, VoidCallback onRetake) {
    final theme = context.theme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 0.85,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: path != null
                    ? Image.file(File(path), fit: BoxFit.cover)
                    : Container(
                        color: theme.disabledColor.withValues(alpha: 0.15),
                        child: Icon(Icons.camera_alt, color: theme.disabledColor),
                      ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: onRetake,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 24),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text('retake'.tr, style: const TextStyle(fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }
}
