import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import 'package:transportation/features/fleet_operations/emptyTrip/controllers/empty_trip_controller.dart';
import 'package:transportation/features/fleet_operations/emptyTrip/views/widgets/empty_trip_form_fields.dart';

class EmptyTripDialog extends StatefulWidget {
  const EmptyTripDialog({super.key});

  @override
  State<EmptyTripDialog> createState() => _EmptyTripDialogState();
}

class _EmptyTripDialogState extends State<EmptyTripDialog> {
  late final EmptyTripController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<EmptyTripController>()
        ? Get.find<EmptyTripController>()
        : Get.put(EmptyTripController());

    // Reset and fetch form data once when opening the dialog
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.resetForm(forceClear: true);
      controller.fetchFormData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = controller.isLoading.value;

      return CommonFormDialog(
        title: 'Empty Trip',
        maxWidth: 500,
        showSaveButton: true,
        saveButtonText: 'Reset',
        onSave: () => controller.resetForm(),
        showSaveAndCloseButton: true,
        saveAndCloseButtonText: 'Save',
        isSavingAndClosing: isLoading,
        onSaveAndClose: isLoading ? null : () => controller.saveEmptyTrip(),
        children: [
          EmptyTripFormFields(controller: controller),
        ],
      );
    });
  }
}
