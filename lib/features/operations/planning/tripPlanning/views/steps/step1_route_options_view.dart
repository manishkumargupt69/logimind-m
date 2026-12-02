import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../controllers/tripPlanningFormController.dart';

class Step1RouteOptionsView extends GetView<TripPlanningFormController> {
  const Step1RouteOptionsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1) Transport Mode (LazyMockupSearchableDropdown from search-generalCode)
        Obx(
          () => LazyMockupSearchableDropdown<String>(
            label: 'Transport Mode *',
            hint: 'Select Transport Mode',
            value: controller.selectedTransportMode.value.isEmpty
                ? null
                : controller.selectedTransportMode.value,
            endpoint: Endpoints.searchGeneralCode(),
            optionLabel: 'codeValue',
            optionValue: 'codeValue',
            labelField: 'codeValue',
            payload: const {
              "sortOrder": "asc",
              "sortBy": "codeValue",
              "filters": {"codeType": "TransportMode"},
              "select": {"codeValue": true}
            },
            onChanged: (val) {
              controller.selectedTransportMode.value = val ?? '';
            },
          ),
        ),
        const SizedBox(height: 16),

        Obx(() {
          // Explicitly access the RxList here to register it under GetX Obx listeners
          final displayValue = controller.selectedLegBehaviours.join(', ');

          return MockupMultiSelectDropdown(
            label: 'Leg Behaviour *',
            hint: 'Select Leg Behaviour',
            valueText: displayValue,
            selectedValues: controller.selectedLegBehaviours,
            items: controller.legBehavioursList,
            onChanged: (selections) {
              controller.selectedLegBehaviours.assignAll(selections);
            },
          );
        }),
        const SizedBox(height: 16),

        // 3) Source & Destination (Timeline layout with Swap Button)
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left Timeline Indicator
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Top Hollow Circle (centered with the first input box)
                const SizedBox(height: 15),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: theme.primaryColor, width: 2),
                  ),
                ),
                // Dashed vertical connector line
                SizedBox(
                  width: 1.5,
                  height: 28,
                  child: Column(
                    children: List.generate(
                      4,
                      (index) => Expanded(
                        child: Container(
                          width: 1.5,
                          margin: const EdgeInsets.symmetric(vertical: 2.0),
                          color: theme.primaryColor.withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                  ),
                ),
                // Bottom Solid Square (centered with the second input box)
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: theme.primaryColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 15),
              ],
            ),
            const SizedBox(width: 12),

            // Right Inputs with Floating Swap Button
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    children: [
                      Obx(
                        () => LazyMockupSearchableDropdown<String>(
                          label: '',
                          hint: 'Source *',
                          value: controller.selectedSource.value,
                          selectedOptionData: controller.selectedSourceData.value,
                          endpoint: Endpoints.searchLocation(),
                          optionLabel: 'branchName',
                          optionValue: 'branchName',
                          labelField: 'branchName',
                          responseTransform: (res) {
                            final List<dynamic> list = res['data']?['data'] as List? ?? [];
                            final seen = <String>{};
                            final uniqueList = <dynamic>[];
                            for (var item in list) {
                              final bName = item['branchName']?.toString();
                              if (bName != null) {
                                if (!seen.contains(bName)) {
                                  seen.add(bName);
                                  uniqueList.add(item);
                                }
                              } else {
                                uniqueList.add(item);
                              }
                            }
                            return uniqueList;
                          },
                          onChanged: (val) {
                            controller.selectedSource.value = val;
                            if (val == null) {
                              controller.selectedSourceData.value = null;
                            }
                          },
                          onOptionSelected: (data) {
                            if (data is Map<String, dynamic>) {
                              controller.selectedSourceData.value = data;
                            } else if (data is Map) {
                              controller.selectedSourceData.value =
                                  Map<String, dynamic>.from(data);
                            } else {
                              controller.selectedSourceData.value = null;
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      Obx(
                        () => LazyMockupSearchableDropdown<String>(
                          label: '',
                          hint: 'Destination *',
                          value: controller.selectedDestination.value,
                          selectedOptionData: controller.selectedDestinationData.value,
                          endpoint: Endpoints.searchLocation(),
                          optionLabel: 'branchName',
                          optionValue: 'branchName',
                          labelField: 'branchName',
                          responseTransform: (res) {
                            final List<dynamic> list = res['data']?['data'] as List? ?? [];
                            final seen = <String>{};
                            final uniqueList = <dynamic>[];
                            for (var item in list) {
                              final bName = item['branchName']?.toString();
                              if (bName != null) {
                                if (!seen.contains(bName)) {
                                  seen.add(bName);
                                  uniqueList.add(item);
                                }
                              } else {
                                uniqueList.add(item);
                              }
                            }
                            return uniqueList;
                          },
                          onChanged: (val) {
                            controller.selectedDestination.value = val;
                            if (val == null) {
                              controller.selectedDestinationData.value = null;
                            }
                          },
                          onOptionSelected: (data) {
                            if (data is Map<String, dynamic>) {
                              controller.selectedDestinationData.value = data;
                            } else if (data is Map) {
                              controller.selectedDestinationData.value =
                                  Map<String, dynamic>.from(data);
                            } else {
                              controller.selectedDestinationData.value = null;
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  // Floating Swap Button
                  Positioned(
                    right: 8,
                    top: 36, // Vertically centered in the gap between the two boxes
                    child: InkWell(
                      onTap: () {
                        final temp = controller.selectedSource.value;
                        controller.selectedSource.value =
                            controller.selectedDestination.value;
                        controller.selectedDestination.value = temp;

                        final tempData = controller.selectedSourceData.value;
                        controller.selectedSourceData.value =
                            controller.selectedDestinationData.value;
                        controller.selectedDestinationData.value = tempData;
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.primaryColor.withValues(
                            alpha: 0.1,
                          ),
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.swap_vert_rounded,
                          color: theme.primaryColor,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 4) Via Route (Optional)
        Obx(
          () => LazyMockupMultiSearchableDropdown<String>(
            label: 'Via Route',
            hint: 'Select Via (Optional)',
            values: controller.selectedVias.toList(),
            selectedOptionsData: controller.selectedViaOptionsData.toList(),
            endpoint: Endpoints.searchLocation(),
            optionLabel: 'branchName',
            optionValue: 'branchName',
            labelField: 'branchName',
            responseTransform: (res) {
              final List<dynamic> list = res['data']?['data'] as List? ?? [];
              final seen = <String>{};
              final uniqueList = <dynamic>[];
              for (var item in list) {
                final bName = item['branchName']?.toString();
                if (bName != null) {
                  if (!seen.contains(bName)) {
                    seen.add(bName);
                    uniqueList.add(item);
                  }
                } else {
                  uniqueList.add(item);
                }
              }
              return uniqueList;
            },
            onChanged: (values) {
              controller.selectedVias.assignAll(values);
            },
            onOptionSelected: (options) {
              controller.selectedViaOptionsData.assignAll(
                options.cast<Map<String, dynamic>>(),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // 5) Ownership Type
        Obx(
          () => LazyMockupSearchableDropdown<String>(
            label: 'Ownership Type',
            hint: 'Select Ownership Type',
            value: controller.selectedOwnershipType.value,
            endpoint: Endpoints.searchGeneralCode(),
            optionLabel: 'codeValue',
            optionValue: 'codeValue',
            labelField: 'codeValue',
            payload: const {
              "filters": {"codeType": "OwnershipType"},
              "select": {"codeValue": true, "id": true}
            },
            onChanged: (val) => controller.selectedOwnershipType.value = val,
          ),
        ),
        const SizedBox(height: 16),

        // Vehicle dropdown (only visible when ownershipType is Dedicated or Own)
        Obx(() {
          final type = controller.selectedOwnershipType.value;
          if (type == 'Dedicated') {
            return Column(
              key: const Key('vehicle_dedicated_container'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LazyMockupSearchableDropdown<String>(
                  key: const Key('vehicle_dedicated_dropdown'),
                  label: 'Vehicle',
                  hint: 'Select a vehicle',
                  value: controller.selectedVehicleId.value,
                  endpoint: Endpoints.searchVehicle(),
                  optionLabel: 'vehicleNumber',
                  optionValue: 'id',
                  labelField: 'vehicleNumber',
                  selectedOptionData: controller.selectedVehicleData.value,
                  payload: const {
                    "sortOrder": "asc",
                    "sortBy": "vehicleNumber",
                    "include": {
                      "drivers": {
                        "select": {"id": true, "nameCode": true}
                      }
                    },
                    "filters": {
                      "ownershipType": "Dedicated",
                    }
                  },
                  onChanged: (val) => controller.selectedVehicleId.value = val,
                  onOptionSelected: (data) {
                    if (data is Map<String, dynamic>) {
                      controller.selectedVehicleData.value = data;
                      controller.selectedDriverId.value = data['currentDriverId']?.toString();
                      controller.selectedTripSheetId.value = null;
                    } else if (data is Map) {
                      controller.selectedVehicleData.value =
                          Map<String, dynamic>.from(data);
                      controller.selectedDriverId.value = data['currentDriverId']?.toString();
                      controller.selectedTripSheetId.value = null;
                    } else {
                      controller.selectedVehicleData.value = null;
                      controller.selectedDriverId.value = null;
                      controller.selectedTripSheetId.value = null;
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],
            );
          } else if (type == 'Own') {
            return Column(
              key: const Key('vehicle_own_container'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LazyMockupSearchableDropdown<String>(
                  key: const Key('vehicle_own_dropdown'),
                  label: 'Vehicle',
                  hint: 'Select a vehicle',
                  value: controller.selectedVehicleId.value,
                  endpoint: Endpoints.searchTripSheet(),
                  optionLabel: 'vehicle.vehicleNumber',
                  optionValue: 'vehicle.id',
                  labelField: 'vehicle.vehicleNumber',
                  selectedOptionData: controller.selectedVehicleData.value != null
                      ? {"vehicle": controller.selectedVehicleData.value}
                      : null,
                  payload: const {
                    "sortOrder": "asc",
                    "sortBy": "vehicle.vehicleNumber",
                    "filters": {
                      "vehicle": {"ownershipType": "Own"},
                      "status": {"codeValue": "Created"},
                    },
                    "include": {
                      "vehicle": {
                        "select": {
                          "vehicleNumber": true,
                          "id": true,
                          "vehicleTypeId": true,
                          "vehicleType": {
                            "select": {"id": true, "vehicleType": true}
                          }
                        }
                      },
                      "driver": {
                        "select": {"nameCode": true, "name": true, "id": true}
                      },
                      "status": {
                        "select": {"codeValue": true, "id": true}
                      },
                      "branch": {
                        "select": {"nameCode": true, "id": true}
                      }
                    }
                  },
                  onChanged: (val) => controller.selectedVehicleId.value = val,
                  onOptionSelected: (data) {
                    if (data != null && data['vehicle'] != null) {
                      final veh = Map<String, dynamic>.from(data['vehicle']);
                      controller.selectedVehicleData.value = veh;
                      controller.selectedTripSheetId.value = data['id']?.toString();
                      controller.selectedDriverId.value = data['driverId']?.toString() ?? data['driver']?['id']?.toString();
                      final dName = data['driver']?['nameCode']?.toString() ??
                          data['driver']?['name']?.toString() ??
                          '';
                      controller.driverName.value = dName;
                      controller.driverController.text = dName;

                      // Auto-fill Vehicle Type
                      final vtMap = veh['vehicleType'];
                      if (vtMap is Map) {
                        controller.selectedVehicleTypeId.value = vtMap['id']?.toString() ?? veh['vehicleTypeId']?.toString();
                        controller.selectedVehicleTypeData.value = Map<String, dynamic>.from(vtMap);
                      } else if (veh['vehicleTypeId'] != null) {
                        final vTypeId = veh['vehicleTypeId'].toString();
                        controller.selectedVehicleTypeId.value = vTypeId;
                        final match = controller.vehicleTypesList.firstWhereOrNull((v) => v['id']?.toString() == vTypeId);
                        if (match != null) {
                          controller.selectedVehicleTypeData.value = Map<String, dynamic>.from(match);
                        }
                      }
                    } else {
                      controller.selectedVehicleData.value = null;
                      controller.selectedTripSheetId.value = null;
                      controller.selectedDriverId.value = null;
                      controller.driverName.value = '';
                      controller.driverController.text = '';
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Driver field (read-only auto-filled from selected vehicle)
                CustomTextField(
                  label: 'Driver',
                  hintText: 'Select a vehicle to auto-fill driver',
                  controller: controller.driverController,
                  readOnly: true,
                ),
                const SizedBox(height: 16),
              ],
            );
          }
          return const SizedBox.shrink();
        }),

        // 6) Vehicle Type
        Obx(
          () => LazyMockupSearchableDropdown<String>(
            label: 'Vehicle Type *',
            hint: 'Select Vehicle Type',
            value: controller.selectedVehicleTypeId.value,
            endpoint: Endpoints.searchVehicleType(),
            optionLabel: 'vehicleType',
            optionValue: 'id',
            labelField: 'vehicleType',
            selectedOptionData: controller.selectedVehicleTypeData.value,
            onChanged: (val) => controller.selectedVehicleTypeId.value = val,
            onOptionSelected: (data) {
              if (data is Map<String, dynamic>) {
                controller.selectedVehicleTypeData.value = data;
              } else if (data is Map) {
                controller.selectedVehicleTypeData.value =
                    Map<String, dynamic>.from(data);
              }
            },
          ),
        ),
        const SizedBox(height: 16),

        // 7) Trip Planned Start Date
        Obx(() {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;
          final dateVal = controller.selectedTripPlanStartDate.value;
          final hasValue = dateVal != null;
          final displayText = hasValue
              ? DateFormat('yyyy-MM-dd HH:mm:ss').format(dateVal)
              : 'Select Trip Planned Start Date';

          return InkWell(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: dateVal ?? DateTime.now(),
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (date != null) {
                if (!context.mounted) return;
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(dateVal ?? DateTime.now()),
                );
                if (time != null) {
                  controller.selectedTripPlanStartDate.value = DateTime(
                    date.year,
                    date.month,
                    date.day,
                    time.hour,
                    time.minute,
                  );
                }
              }
            },
            borderRadius: BorderRadius.circular(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TRIP PLANNED START DATE',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.grey.shade300,
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          displayText,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: hasValue ? colorScheme.onSurface : theme.hintColor,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.calendar_today_outlined,
                        color: theme.hintColor,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 24),
      ],
    );
  }
}
