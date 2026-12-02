import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../../core/services/api/endpoints.dart';
import '../../../../../../core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import '../../../../../../core/widgets/inputs/custom_text_field.dart';
import '../widgets/resource_allocation_ownership_dropdown.dart';
import '../widgets/resource_allocation_vendors_section.dart';
import '../widgets/resource_allocation_helpers.dart';

class ResourceAllocationVehicleDriverTab extends StatelessWidget {
  final String? selectedOwnership;
  final ValueChanged<String?> onOwnershipChanged;
  final bool showOwnershipError;

  // Market & Contracted
  final TextEditingController askingPriceController;
  final bool showAskingPriceError;
  final DateTime? selectedLastResponseDate;
  final ValueChanged<DateTime?> onLastResponseDateChanged;
  final bool showLastResponseDateError;
  final TextEditingController remarksController;
  final List<dynamic> vendors;
  final bool isLoadingVendors;
  final VoidCallback onFetchVendors;
  final ValueChanged<int> onDeleteVendor;

  // Dedicated
  final String? selectedVehicleId;
  final Map<String, dynamic>? selectedVehicleData;
  final Function(Map<String, dynamic>? vehicle) onVehicleSelected;
  final bool showVehicleError;
  final String? selectedVehicleVendorId;
  final Map<String, dynamic>? selectedVehicleVendorData;
  final ValueChanged<String?> onVehicleVendorIdChanged;
  final ValueChanged<Map<String, dynamic>?> onVehicleVendorSelected;
  final bool showVehicleVendorError;
  final String? selectedVehicleDriverId;
  final Map<String, dynamic>? selectedVehicleDriverData;
  final ValueChanged<String?> onVehicleDriverIdChanged;
  final ValueChanged<Map<String, dynamic>?> onVehicleDriverSelected;

  // Own
  final String? selectedOwnVehicleId;
  final Map<String, dynamic>? selectedOwnVehicleData;
  final Function(Map<String, dynamic>? tripSheet) onOwnVehicleSelected;
  final bool showOwnVehicleError;
  final String? selectedOwnDriverId;
  final Map<String, dynamic>? selectedOwnDriverData;
  final ValueChanged<String?> onOwnDriverIdChanged;
  final ValueChanged<Map<String, dynamic>?> onOwnDriverSelected;
  final bool showOwnDriverError;

  const ResourceAllocationVehicleDriverTab({
    super.key,
    required this.selectedOwnership,
    required this.onOwnershipChanged,
    required this.showOwnershipError,
    required this.askingPriceController,
    required this.showAskingPriceError,
    required this.selectedLastResponseDate,
    required this.onLastResponseDateChanged,
    required this.showLastResponseDateError,
    required this.remarksController,
    required this.vendors,
    required this.isLoadingVendors,
    required this.onFetchVendors,
    required this.onDeleteVendor,
    required this.selectedVehicleId,
    required this.selectedVehicleData,
    required this.onVehicleSelected,
    required this.showVehicleError,
    required this.selectedVehicleVendorId,
    required this.selectedVehicleVendorData,
    required this.onVehicleVendorIdChanged,
    required this.onVehicleVendorSelected,
    required this.showVehicleVendorError,
    required this.selectedVehicleDriverId,
    required this.selectedVehicleDriverData,
    required this.onVehicleDriverIdChanged,
    required this.onVehicleDriverSelected,
    required this.selectedOwnVehicleId,
    required this.selectedOwnVehicleData,
    required this.onOwnVehicleSelected,
    required this.showOwnVehicleError,
    required this.selectedOwnDriverId,
    required this.selectedOwnDriverData,
    required this.onOwnDriverIdChanged,
    required this.onOwnDriverSelected,
    required this.showOwnDriverError,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ResourceAllocationOwnershipDropdown(
            label: 'Ownership Type',
            selectedValue: selectedOwnership,
            onChanged: (val) {
              onOwnershipChanged(val);
              if (val == 'Contracted' || val == 'Market') {
                onFetchVendors();
              }
            },
          ),

          if (selectedOwnership == 'Contracted' || selectedOwnership == 'Market') ...[
            // Asking Price (only for Market)
            if (selectedOwnership == 'Market') ...[
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Asking Price *',
                hintText: 'Enter Asking Price',
                controller: askingPriceController,
                keyboardType: TextInputType.number,
              ),
              if (showAskingPriceError)
                const Padding(
                  padding: EdgeInsets.only(top: 6.0, left: 4.0),
                  child: Text(
                    'Asking Price Required',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
            ],
            const SizedBox(height: 16),

            // Last Response Date *
            InkWell(
              onTap: () => pickResourceAllocationDateTime(
                context,
                (dt) => onLastResponseDateChanged(dt),
                initialDate: selectedLastResponseDate,
              ),
              child: IgnorePointer(
                child: CustomTextField(
                  label: 'Last Response Date *',
                  hintText: 'Select Date & Time',
                  readOnly: true,
                  controller: TextEditingController(
                    text: selectedLastResponseDate != null
                        ? DateFormat('dd/MM/yyyy HH:mm').format(selectedLastResponseDate!)
                        : '',
                  ),
                  suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                ),
              ),
            ),
            if (showLastResponseDateError)
              const Padding(
                padding: EdgeInsets.only(top: 6.0, left: 4.0),
                child: Text(
                  'Last Response Date Required',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 16),

            // Remarks
            CustomTextField(
              label: 'Remarks',
              hintText: 'Enter Remarks',
              controller: remarksController,
              maxLines: 2,
            ),
            const SizedBox(height: 20),

            // Available Vendors
            ResourceAllocationVendorsSection(
              theme: theme,
              title: 'Available Vendors',
              vendors: vendors,
              isLoading: isLoadingVendors,
              onDelete: onDeleteVendor,
            ),
          ] else if (selectedOwnership == 'Dedicated') ...[
            const SizedBox(height: 16),

            // Vehicle *
            LazyMockupSearchableDropdown<String>(
              label: 'Vehicle *',
              hint: 'Select a vehicle',
              value: selectedVehicleId,
              selectedOptionData: selectedVehicleData,
              endpoint: Endpoints.searchVehicle(),
              optionLabel: 'vehicleNumber',
              optionValue: 'id',
              labelField: 'vehicleNumber',
              payload: const {
                "sortOrder": "asc",
                "sortBy": "vehicleNumber",
                "page": 1,
                "limit": 10,
                "filters": {
                  "ownershipType": "Dedicated",
                  "vehicleStatus": {
                    "codeValue": "Available"
                  }
                },
                "select": {
                  "vendor": {
                    "select": {
                      "id": true,
                      "nameCode": true,
                      "name": true
                    }
                  },
                  "ownershipType": true,
                  "vehicleNumber": true,
                  "id": true,
                  "drivers": {
                    "select": {
                      "id": true,
                      "nameCode": true
                    }
                  },
                  "vehicleStatus": {
                    "select": {
                      "codeValue": true
                    }
                  }
                }
              },
              onChanged: (_) {},
              onOptionSelected: (vehicle) => onVehicleSelected(vehicle as Map<String, dynamic>?),
            ),
            if (showVehicleError)
              const Padding(
                padding: EdgeInsets.only(top: 6.0, left: 4.0),
                child: Text(
                  'Vehicle is required',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 16),

            // Vendor *
            LazyMockupSearchableDropdown<String>(
              label: 'Vendor *',
              hint: 'Select Vendor',
              value: selectedVehicleVendorId,
              selectedOptionData: selectedVehicleVendorData,
              endpoint: Endpoints.searchVendor(),
              optionLabel: 'nameCode',
              optionValue: 'id',
              labelField: 'nameCode',
              payload: const {
                "page": 1,
                "limit": 25,
                "sortBy": "nameCode",
                "sortOrder": "asc"
              },
              onChanged: onVehicleVendorIdChanged,
              onOptionSelected: (vendor) => onVehicleVendorSelected(vendor as Map<String, dynamic>?),
            ),
            if (showVehicleVendorError)
              const Padding(
                padding: EdgeInsets.only(top: 6.0, left: 4.0),
                child: Text(
                  'Vendor is required',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 16),

            // Driver
            LazyMockupSearchableDropdown<String>(
              label: 'Driver',
              hint: 'Select a driver',
              value: selectedVehicleDriverId,
              selectedOptionData: selectedVehicleDriverData,
              endpoint: Endpoints.searchDriver(),
              optionLabel: 'nameCode',
              optionValue: 'id',
              labelField: 'nameCode',
              payload: const {
                "page": 1,
                "limit": 25,
                "sortBy": "nameCode",
                "sortOrder": "asc"
              },
              onChanged: onVehicleDriverIdChanged,
              onOptionSelected: (driver) => onVehicleDriverSelected(driver as Map<String, dynamic>?),
            ),
          ] else if (selectedOwnership == 'Own') ...[
            const SizedBox(height: 16),

            // Vehicle * (from search-tripSheet)
            LazyMockupSearchableDropdown<String>(
              label: 'Vehicle *',
              hint: 'Select a vehicle',
              value: selectedOwnVehicleId,
              selectedOptionData: selectedOwnVehicleData,
              endpoint: Endpoints.searchTripSheet(),
              optionLabel: 'vehicle.vehicleNumber',
              optionValue: 'vehicleId',
              labelField: 'vehicle.vehicleNumber',
              payload: const {
                "sortOrder": "asc",
                "sortBy": "vehicle.vehicleNumber",
                "page": 1,
                "limit": 10,
                "filters": {
                  "vehicle": {
                    "ownershipType": "Own"
                  },
                  "status": {
                    "codeValue": "Created"
                  }
                },
                "include": {
                  "vehicle": {
                    "select": {
                      "vehicleNumber": true,
                      "vendorId": true,
                      "vendor": {
                        "select": {
                          "nameCode": true,
                          "name": true
                        }
                      }
                    }
                  },
                  "driver": {
                    "select": {
                      "nameCode": true
                    }
                  },
                  "vendor": {
                    "select": {
                      "nameCode": true,
                      "name": true
                    }
                  },
                  "status": {
                    "select": {
                      "codeValue": true
                    }
                  },
                  "branch": {
                    "select": {
                      "nameCode": true
                    }
                  }
                }
              },
              onChanged: (_) {},
              onOptionSelected: (tripSheet) => onOwnVehicleSelected(tripSheet as Map<String, dynamic>?),
            ),
            if (showOwnVehicleError)
              const Padding(
                padding: EdgeInsets.only(top: 6.0, left: 4.0),
                child: Text(
                  'Vehicle is required',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 16),

            // Driver *
            LazyMockupSearchableDropdown<String>(
              label: 'Driver *',
              hint: 'Select a driver',
              value: selectedOwnDriverId,
              selectedOptionData: selectedOwnDriverData,
              endpoint: Endpoints.searchDriver(),
              optionLabel: 'nameCode',
              optionValue: 'id',
              labelField: 'nameCode',
              payload: const {
                "page": 1,
                "limit": 25,
                "sortBy": "nameCode",
                "sortOrder": "asc"
              },
              onChanged: onOwnDriverIdChanged,
              onOptionSelected: (driver) => onOwnDriverSelected(driver as Map<String, dynamic>?),
            ),
            if (showOwnDriverError)
              const Padding(
                padding: EdgeInsets.only(top: 6.0, left: 4.0),
                child: Text(
                  'Driver is required',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
