import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/formatting_utils.dart';
import 'package:transportation/core/widgets/pages/common_module_page.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import '../controllers/tyre_management_controller.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'truck_view_screen.dart';
import 'widgets/tyre_batch_dialogs.dart';

class TyreManagementScreen extends GetView<TyreManagementController> {
  const TyreManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return CommonModulePage(
      title: 'Tyre Management'.tr,
      showBackButton: true,
      showSearch: false,
      showRefresh: true,
      onRefresh: () {
        if (controller.selectedVehicleId.value.isNotEmpty) {
          controller.fetchVehicleDetails(controller.selectedVehicleId.value);
        }
      },
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // Issue / Receipt Mode Selector
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(21),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Obx(() {
                  final modes = ['Issue', 'Receipt'];
                  return Row(
                    children: modes.map((mode) {
                      final isSelected = controller.managementMode.value == mode;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => controller.setManagementMode(mode),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected ? theme.colorScheme.primary : theme.cardColor,
                              borderRadius: BorderRadius.circular(21),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.white
                                    : (isDark ? Colors.white24 : Colors.black12),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              mode.toUpperCase().tr,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : colorScheme.onSurface,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                fontSize: 11,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }),
              ),
            ),

            // Vehicle Number & Date Dropdowns
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Obx(() => LazyMockupSearchableDropdown<String>(
                    label: 'Vehicle Number'.tr,
                    hint: 'Select Vehicle'.tr,
                    value: controller.selectedVehicleId.value.isEmpty 
                        ? null 
                        : controller.selectedVehicleId.value,
                    endpoint: Endpoints.searchVehicle(),
                    optionLabel: 'vehicleNumber',
                    optionValue: 'id',
                    labelField: 'vehicleNumber',
                    payload: const {
                      "sortBy": "vehicleNumber",
                      "sortOrder": "asc",
                      "select": {
                        "id": true,
                        "vehicleNumber": true,
                        "controllingLocationId": true
                      },
                    },
                    onChanged: controller.onVehicleChanged,
                    onOptionSelected: controller.onVehicleOptionSelected,
                    selectedOptionData: controller.selectedVehicleData.isEmpty 
                        ? null 
                        : controller.selectedVehicleData,
                  )),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() {
                    final isIssue = controller.managementMode.value == 'Issue';
                    return CustomTextField(
                      controller: isIssue ? controller.issueDateTextController : controller.receiptDateTextController,
                      label: isIssue ? 'Issue Date'.tr : 'Receipt Date'.tr,
                      hintText: 'Select Date'.tr,
                      isRequired: true,
                      suffixIcon: const Icon(Icons.calendar_today, size: 18),
                      onTap: () async {
                        final currentVal = isIssue ? controller.issueDate.value : controller.receiptDate.value;
                        final date = await showDatePicker(
                          context: context,
                          initialDate: currentVal,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (date != null) {
                          if (!context.mounted) return;
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(currentVal),
                          );
                          if (time != null) {
                            final fullDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                            if (isIssue) {
                              controller.issueDateTextController.text = FormattingUtils.formatDateTime(fullDateTime);
                              controller.issueDate.value = fullDateTime;
                            } else {
                              controller.receiptDateTextController.text = FormattingUtils.formatDateTime(fullDateTime);
                              controller.receiptDate.value = fullDateTime;
                            }
                          }
                        }
                      },
                    );
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Location & Store Dropdowns
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Obx(() => LazyMockupSearchableDropdown<String>(
                    label: 'Location'.tr,
                    hint: 'Select Location'.tr,
                    value: controller.selectedLocationId.value.isEmpty 
                        ? null 
                        : controller.selectedLocationId.value,
                    endpoint: Endpoints.searchLocation(),
                    optionLabel: 'nameCode',
                    optionValue: 'id',
                    labelField: 'nameCode',
                    payload: const {
                      "sortBy": "nameCode",
                      "sortOrder": "asc",
                      "select": {"id": true, "nameCode": true},
                      "page": 1,
                      "limit": 10
                    },
                    onChanged: controller.onLocationChanged,
                    onOptionSelected: controller.onLocationOptionSelected,
                    selectedOptionData: controller.selectedLocationData.isEmpty 
                        ? null 
                        : controller.selectedLocationData,
                  )),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => LazyMockupSearchableDropdown<String>(
                    key: ValueKey(controller.selectedLocationId.value), // Force refresh when location changes
                    label: 'Store'.tr,
                    hint: 'Select Store'.tr,
                    value: controller.selectedStoreId.value.isEmpty 
                        ? null 
                        : controller.selectedStoreId.value,
                    endpoint: Endpoints.searchStore(),
                    optionLabel: 'storeName',
                    optionValue: 'id',
                    labelField: 'storeName',
                    payload: {
                      "sortBy": "storeName",
                      "sortOrder": "asc",
                      if (controller.selectedLocationId.value.isNotEmpty)
                        "filters": {"locationId": controller.selectedLocationId.value},
                      "select": {"storeName": true, "id": true},
                      "page": 1,
                      "limit": 10
                    },
                    onChanged: controller.onStoreChanged,
                    onOptionSelected: controller.onStoreOptionSelected,
                    selectedOptionData: controller.selectedStoreData.isEmpty 
                        ? null 
                        : controller.selectedStoreData,
                  )),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Visual Canvas with Swipe Gesture
            Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              
              final axles = controller.groupedTyres;
              final stepneys = controller.stepneyTyres;
              if (axles.isEmpty && stepneys.isEmpty) {
                return Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          controller.selectedVehicleId.value.isEmpty 
                              ? Icons.search_rounded 
                              : Icons.info_outline_rounded,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          controller.selectedVehicleId.value.isEmpty 
                              ? "Please select a vehicle to view its tyre layout".tr 
                              : "No tyre layout found for this vehicle".tr,
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Expanded(
                child: Stack(
                  children: [
                    GestureDetector(
                      onHorizontalDragEnd: (details) {
                        if (details.primaryVelocity == null) return;
                        if (details.primaryVelocity! < -250) {
                          // Swipe Left -> Switch to RECEIPT
                          if (controller.managementMode.value != 'Receipt') {
                            controller.setManagementMode('Receipt');
                          }
                        } else if (details.primaryVelocity! > 250) {
                          // Swipe Right -> Switch to ISSUE
                          if (controller.managementMode.value != 'Issue') {
                            controller.setManagementMode('Issue');
                          }
                        }
                      },
                      child: SingleChildScrollView(
                        child: TruckVisualization(
                          axles: axles,
                          stepneyTyres: stepneys,
                          controller: controller,
                          onTyreTap: (slot) => handleTyreClick(context, controller, slot),
                        ),
                      ),
                    ),
                    Obx(() => controller.selectedSlots.isNotEmpty
                        ? Positioned(
                            bottom: 12,
                            left: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    theme.colorScheme.primary,
                                    theme.colorScheme.primary.withValues(alpha: 0.85),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  )
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${controller.selectedSlots.length} ${'Tyres Selected'.tr}',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      if (controller.selectedLocationId.value.isEmpty) {
                                        showCommonDialog(
                                          title: 'Validation Error'.tr,
                                          message: 'Please select a Location first.'.tr,
                                          isError: true,
                                        );
                                        return;
                                      }
                                      if (controller.selectedStoreId.value.isEmpty) {
                                        showCommonDialog(
                                          title: 'Validation Error'.tr,
                                          message: 'Please select a Store before proceeding.'.tr,
                                          isError: true,
                                        );
                                        return;
                                      }
                                      if (controller.managementMode.value == 'Issue') {
                                        showMultiIssueDialog(context, controller);
                                      } else {
                                        showMultiReceiptDialog(context, controller);
                                      }
                                    },
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                                      minimumSize: const Size(60, 28),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                    ),
                                    child: Text(
                                      'Proceed'.tr, 
                                      style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 14)
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox.shrink()),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

void handleTyreClick(BuildContext context, TyreManagementController controller, TyreSlot slot) {
  controller.toggleSelection(slot);
}
