import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../controllers/trip_sheet_controller.dart';

class TripSheetFormScreen extends GetView<TripSheetController> {
  const TripSheetFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Obx(() {
      final isEdit = controller.isEditMode.value;
      final title = isEdit ? 'update_trip_sheet'.tr : 'trip_sheet'.tr;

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
        ),
        body: controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Vehicle
                    Obx(() => LazyMockupSearchableDropdown<String>(
                          label: 'vehicle'.tr,
                          isRequired: true,
                          hint: 'select_vehicle'.tr,
                          value: controller.selectedVehicleId.value.isEmpty ? null : controller.selectedVehicleId.value,
                          endpoint: Endpoints.searchVehicle(),
                          optionLabel: 'vehicleNumber',
                          optionValue: 'id',
                          labelField: 'vehicleNumber',
                          payload: const {
                            "sortBy": "vehicleNumber",
                            "sortOrder": "asc",
                            "filters": {"ownershipType": "Own"},
                            "select": {"vehicleNumber": true, "id": true}
                          },
                          onChanged: (v) => controller.selectedVehicleId.value = v ?? '',
                          onOptionSelected: (data) {
                            if (data is Map<String, dynamic>) {
                              controller.selectedVehicleData.value = data;
                            } else if (data is Map) {
                              controller.selectedVehicleData.value = Map<String, dynamic>.from(data);
                            } else {
                              controller.selectedVehicleData.value = null;
                            }
                          },
                          selectedOptionData: controller.selectedVehicleData.value ?? controller.selectedTripSheet.value?.vehicle?.toJson(),
                        )),
                    const SizedBox(height: 16),

                    // Driver
                    Obx(() => LazyMockupSearchableDropdown<String>(
                          label: 'driver'.tr,
                          isRequired: true,
                          hint: 'select_driver'.tr,
                          value: controller.selectedDriverId.value.isEmpty ? null : controller.selectedDriverId.value,
                          endpoint: Endpoints.searchDriver(),
                          optionLabel: 'nameCode',
                          optionValue: 'id',
                          labelField: 'nameCode',
                          payload: const {
                            "sortBy": "nameCode",
                            "sortOrder": "asc",
                            "select": {"nameCode": true, "id": true}
                          },
                          onChanged: (v) => controller.selectedDriverId.value = v ?? '',
                          onOptionSelected: (data) {
                            if (data is Map<String, dynamic>) {
                              controller.selectedDriverData.value = data;
                            } else if (data is Map) {
                              controller.selectedDriverData.value = Map<String, dynamic>.from(data);
                            } else {
                              controller.selectedDriverData.value = null;
                            }
                          },
                          selectedOptionData: controller.selectedDriverData.value ?? controller.selectedTripSheet.value?.driver?.toJson(),
                        )),
                    const SizedBox(height: 16),

                    // From Date
                    CustomTextField(
                      label: 'from_date'.tr,
                      isRequired: true,
                      hintText: 'select_from_date_time'.tr,
                      controller: controller.fromDateController,
                      readOnly: true,
                      onTap: () => _pickDate(context, (date) => controller.setFromDate(date), initial: controller.fromDate.value),
                      suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                    ),
                    const SizedBox(height: 16),

                    // To Date
                    Obx(() => CustomTextField(
                          label: 'to_date'.tr,
                          isRequired: false,
                          hintText: 'select_to_date_time'.tr,
                          controller: controller.toDateController,
                          readOnly: true,
                          onTap: () => _pickDate(context, (date) => controller.setToDate(date), initial: controller.toDate.value),
                          suffixIcon: controller.toDate.value != null
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () => controller.clearToDate(),
                                )
                              : const Icon(Icons.calendar_today_outlined, size: 18),
                        )),
                    const SizedBox(height: 16),

                    // Location
                    Obx(() => LazyMockupSearchableDropdown<String>(
                          label: 'location'.tr,
                          isRequired: true,
                          hint: 'select_location'.tr,
                          value: controller.selectedBranchId.value.isEmpty ? null : controller.selectedBranchId.value,
                          endpoint: Endpoints.searchLocation(),
                          optionLabel: 'nameCode',
                          optionValue: 'id',
                          labelField: 'nameCode',
                          payload: const {
                            "sortBy": "nameCode",
                            "sortOrder": "asc",
                            "select": {"nameCode": true, "id": true}
                          },
                          onChanged: (v) => controller.selectedBranchId.value = v ?? '',
                          onOptionSelected: (data) {
                            if (data is Map<String, dynamic>) {
                              controller.selectedBranchData.value = data;
                            } else if (data is Map) {
                              controller.selectedBranchData.value = Map<String, dynamic>.from(data);
                            } else {
                              controller.selectedBranchData.value = null;
                            }
                          },
                          selectedOptionData: controller.selectedBranchData.value ?? controller.selectedTripSheet.value?.branch?.toJson(),
                        )),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
        bottomNavigationBar: Obx(() {
          final isSubmitting = controller.isSubmitting.value;
          final isEditMode = controller.isEditMode.value;

          return CommonFormActionBar(
            onSubmit: isSubmitting ? null : () => controller.saveTripSheet(),
            submitLabel: (isEditMode ? 'update_trip_sheet'.tr : 'save_trip_sheet'.tr).toUpperCase(),
            isSubmitting: isSubmitting,
            submitColor: theme.primaryColor,
            onCancel: () => Get.back(),
            cancelLabel: 'Cancel',
          );
        }),
      );
    });
  }

  Future<void> _pickDate(BuildContext context, Function(DateTime) onPick, {DateTime? initial}) async {
    final date = await showDatePicker(
      context: context, 
      initialDate: initial ?? DateTime.now(), 
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)), 
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (date != null) {
      if (!context.mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(initial ?? DateTime.now()),
      );
      if (time != null) {
        onPick(DateTime(date.year, date.month, date.day, time.hour, time.minute));
      }
    }
  }
}
