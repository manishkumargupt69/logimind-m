import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/empty_trip_controller.dart';
import 'widgets/empty_trip_form_fields.dart';

class EmptyTripFormScreen extends GetView<EmptyTripController> {
  const EmptyTripFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Obx(() {
      final isEdit = controller.isEditMode.value;
      final title = isEdit ? 'update_empty_trip'.tr : 'empty_trip'.tr;

      return Scaffold(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        appBar: GradientAppBar(
          title: title,
          leading: Center(
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 1.0,
                  ),
                  color: Colors.white.withValues(alpha: 0.15),
                ),
                child: const Center(
                  child: Icon(
                    Icons.arrow_back,
                    size: 20,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Center(
                child: GestureDetector(
                  onTap: () => controller.resetForm(),
                  child: Container(
                    height: 42,
                    width: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1.0,
                      ),
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.refresh,
                        size: 20,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: EmptyTripFormFields(
                  controller: controller,
                ),
              ),
        bottomNavigationBar: Obx(() {
          final isLoading = controller.isLoading.value;
          final isEdit = controller.isEditMode.value;

          return CommonFormActionBar(
            onSubmit: isLoading ? null : () => controller.saveEmptyTrip(),
            submitLabel: (isEdit ? 'update_trip'.tr : 'save_trip'.tr).toUpperCase(),
            submitIcon: Icons.check_circle_outline,
            isSubmitting: isLoading,
            submitColor: theme.primaryColor,
            onCancel: () => Get.back(),
            cancelLabel: 'Cancel',
          );
        }),
      );
    });
  }
}
