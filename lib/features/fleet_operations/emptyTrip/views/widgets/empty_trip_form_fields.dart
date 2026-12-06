import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:intl/intl.dart';
import '../../controllers/empty_trip_controller.dart';

class EmptyTripFormFields extends StatelessWidget {
  final EmptyTripController controller;
  final bool isView;

  const EmptyTripFormFields({
    super.key,
    required this.controller,
    this.isView = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Source
        Obx(() => AbsorbPointer(
              absorbing: isView,
              child: LazyMockupSearchableDropdown<String>(
                label: '${'source'.tr} *',
                isRequired: true,
                hint: 'select_source'.tr,
                value: controller.selectedSource.value.isEmpty ? null : controller.selectedSource.value,
                endpoint: Endpoints.searchCity(),
                optionLabel: 'name',
                optionValue: 'name',
                labelField: 'name',
                payload: const {
                  "sortBy": "name",
                  "sortOrder": "asc",
                  "select": {"id": true, "name": true}
                },
                onChanged: (v) => controller.onSourceSelected(v),
              ),
            )),
        const SizedBox(height: 16),

        // Destination
        Obx(() => AbsorbPointer(
              absorbing: isView,
              child: LazyMockupSearchableDropdown<String>(
                label: '${'destination'.tr} *',
                isRequired: true,
                hint: 'select_destination'.tr,
                value: controller.selectedDestination.value.isEmpty ? null : controller.selectedDestination.value,
                endpoint: Endpoints.searchCity(),
                optionLabel: 'name',
                optionValue: 'name',
                labelField: 'name',
                payload: const {
                  "sortBy": "name",
                  "sortOrder": "asc",
                  "select": {"id": true, "name": true}
                },
                onChanged: (v) => controller.onDestinationSelected(v),
              ),
            )),
        const SizedBox(height: 16),

        // Route
        Obx(() => AbsorbPointer(
              absorbing: isView,
              child: LazyMockupSearchableDropdown<String>(
                label: '${'route'.tr} *',
                isRequired: true,
                hint: 'select_route'.tr,
                value: controller.selectedRouteId.value.isEmpty ? null : controller.selectedRouteId.value,
                selectedOptionData: controller.selectedRouteData.value ?? controller.selectedTrip.value?.route?.toJson(),
                endpoint: Endpoints.searchTransport(),
                optionLabel: 'name',
                optionValue: 'id',
                labelField: 'name',
                payload: {
                  "filters": {
                    "transportMode": {"codeValue": "Road"},
                    if (controller.selectedSource.value.isNotEmpty) "fromGeoName": controller.selectedSource.value,
                    if (controller.selectedDestination.value.isNotEmpty) "toGeoName": controller.selectedDestination.value,
                  },
                  "include": {"via": true},
                },
                onChanged: (v) => controller.onRouteSelected(v),
                onOptionSelected: (v) => controller.onRouteOptionSelected(v),
              ),
            )),
        const SizedBox(height: 16),

        // Route KM
        CustomTextField(
          label: 'route_km'.tr,
          hintText: '—',
          readOnly: true,
          controller: controller.routeKmController,
        ),
        const SizedBox(height: 16),

        // Vehicle
        Obx(() => AbsorbPointer(
              absorbing: isView,
              child: LazyMockupSearchableDropdown<String>(
                label: '${'vehicle'.tr} *',
                isRequired: true,
                hint: 'select_vehicle'.tr,
                value: controller.selectedTripSheetId.value.isEmpty ? null : controller.selectedTripSheetId.value,
                selectedOptionData: controller.selectedTripSheetData.value ?? (controller.selectedTrip.value?.tripSheet != null
                    ? {
                        ...controller.selectedTrip.value!.tripSheet!.toJson(),
                        if (controller.selectedTrip.value?.vehicle != null)
                          'vehicle': controller.selectedTrip.value!.vehicle!.toJson(),
                      }
                    : null),
                endpoint: Endpoints.searchTripSheet(),
                optionLabel: 'vehicle.vehicleNumber',
                optionValue: 'id',
                labelField: 'vehicle.vehicleNumber',
                payload: const {
                  "filters": {"vehicle": {"ownershipType": "Own"}, "status": {"codeValue": "Created"}},
                  "include": {
                    "vehicle": {"select": {"vehicleNumber": true, "vehicleTypeId": true, "id": true}},
                    "driver": {"select": {"nameCode": true, "id": true}},
                    "status": {"select": {"codeValue": true}}
                  },
                },
                onChanged: (v) => controller.onTripSheetSelected(v),
                onOptionSelected: (v) => controller.onTripSheetOptionSelected(v),
              ),
            )),
        const SizedBox(height: 16),

        // Driver
        CustomTextField(
          label: 'driver'.tr,
          hintText: '—',
          readOnly: true,
          controller: controller.driverController,
        ),
        const SizedBox(height: 16),

        // Start Date
        InkWell(
          onTap: isView ? null : () => _pickDateTime(context, controller.startDate, controller.startDateController),
          child: IgnorePointer(
            child: CustomTextField(
              label: 'start_date'.tr,
              hintText: 'select_date_time'.tr,
              readOnly: true,
              controller: controller.startDateController,
              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // End Date
        InkWell(
          onTap: isView ? null : () => _pickDateTime(context, controller.endDate, controller.endDateController),
          child: IgnorePointer(
            child: CustomTextField(
              label: 'end_date'.tr,
              hintText: 'select_date_time'.tr,
              readOnly: true,
              controller: controller.endDateController,
              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDateTime(BuildContext context, Rxn<DateTime> rxDate, TextEditingController textController) async {
    final date = await showDatePicker(
      context: context,
      initialDate: rxDate.value ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      if (!context.mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(rxDate.value ?? DateTime.now()),
      );
      if (time != null) {
        final dateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
        rxDate.value = dateTime;
        textController.text = DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
      }
    }
  }
}
