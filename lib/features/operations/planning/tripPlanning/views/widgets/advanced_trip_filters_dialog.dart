import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../controllers/tripPlanningFormController.dart';

class AdvancedTripFiltersDialog extends GetView<TripPlanningFormController> {
  const AdvancedTripFiltersDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) => const AdvancedTripFiltersDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 12.0,
        vertical: 24.0,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Advanced Filters',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Scrollable fields
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1) Job Name
                    Obx(
                      () => LazyMockupSearchableDropdown<String>(
                        label: 'Job Name',
                        hint: 'Select Job Name',
                        value: controller.filterJobNameId.value,
                        selectedOptionData:
                            controller.filterJobNameValue.value != null
                            ? {
                                "id": controller.filterJobNameId.value,
                                "jobName":
                                    controller.filterJobNameValue.value,
                              }
                            : null,
                        endpoint: Endpoints.searchBookingJob(),
                        optionLabel: 'jobName',
                        optionValue: 'id',
                        labelField: 'jobName',
                        payload: const {
                          "filters": {
                            "jobType": "TRANSPORT",
                            "status": "Due",
                          },
                          "select": {
                            "jobName": true,
                            "id": true,
                          },
                        },
                        onChanged: (val) {
                          controller.filterJobNameId.value = val;
                        },
                        onOptionSelected: (opt) {
                          controller.filterJobNameValue.value =
                              opt?["jobName"]?.toString();
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2) Booking Number
                    Obx(
                      () => LazyMockupMultiSearchableDropdown<String>(
                        label: 'Booking Number',
                        hint: 'Select BR',
                        values: controller.filterBookingIds.toList(),
                        selectedOptionsData: controller
                            .filterBookingOptionsData
                            .toList(),
                        endpoint: Endpoints.searchBooking(),
                        optionLabel: 'bookingNo',
                        optionValue: 'id',
                        labelField: 'bookingNo',
                        onChanged: (values) {
                          controller.filterBookingIds.assignAll(values);
                        },
                        onOptionSelected: (options) {
                          controller.filterBookingOptionsData.assignAll(
                            options.cast<Map<String, dynamic>>(),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3) CN Number
                    Obx(
                      () => LazyMockupMultiSearchableDropdown<String>(
                        label: 'CN Number',
                        hint: 'Select CN',
                        values: controller.filterCnIds.toList(),
                        selectedOptionsData: controller.filterCnOptionsData
                            .toList(),
                        endpoint: Endpoints.searchGc(),
                        optionLabel: 'gcNumber',
                        optionValue: 'id',
                        labelField: 'gcNumber',
                        onChanged: (values) {
                          controller.filterCnIds.assignAll(values);
                        },
                        onOptionSelected: (options) {
                          controller.filterCnOptionsData.assignAll(
                            options.cast<Map<String, dynamic>>(),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 4) Customer Name
                    Obx(
                      () => LazyMockupSearchableDropdown<String>(
                        label: 'Customer Name',
                        hint: 'Select Customer',
                        value: controller.filterCustomerId.value,
                        selectedOptionData:
                            controller.filterCustomerValue.value != null
                            ? {
                                "id": controller.filterCustomerId.value,
                                "nameCode":
                                    controller.filterCustomerValue.value,
                              }
                            : null,
                        endpoint: Endpoints.searchCustomer(),
                        optionLabel: 'nameCode',
                        optionValue: 'id',
                        labelField: 'nameCode',
                        onChanged: (val) {
                          controller.filterCustomerId.value = val;
                        },
                        onOptionSelected: (opt) {
                          controller.filterCustomerValue.value =
                              opt?["nameCode"]?.toString();
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 5) Consignee
                    Obx(
                      () => LazyMockupSearchableDropdown<String>(
                        label: 'Consignee',
                        hint: 'Select Consignee',
                        value: controller.filterConsigneeId.value,
                        selectedOptionData:
                            controller.filterConsigneeValue.value != null
                            ? {
                                "id": controller.filterConsigneeId.value,
                                "nameCode":
                                    controller.filterConsigneeValue.value,
                              }
                            : null,
                        endpoint: Endpoints.searchShipPoint(),
                        optionLabel: 'nameCode',
                        optionValue: 'id',
                        labelField: 'nameCode',
                        payload: const {
                          "filter": {
                            "type": {
                              "codeValue": "Consignor-Consignee",
                            }
                          },
                          "include": {
                            "state": {
                              "select": {
                                "name": true,
                              }
                            },
                            "city": {
                              "select": {
                                "name": true,
                              }
                            },
                            "postalCode": {
                              "select": {
                                "code": true,
                              }
                            }
                          }
                        },
                        onChanged: (val) {
                          controller.filterConsigneeId.value = val;
                        },
                        onOptionSelected: (opt) {
                          controller.filterConsigneeValue.value =
                              opt?["nameCode"]?.toString();
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      'SEARCH JOB NAME / CN / BR',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),

                    Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: TextField(
                        controller: controller.quickSearchController,
                        decoration: const InputDecoration(
                          hintText: 'Search job name / CN / BR...',
                          prefixIcon: Icon(Icons.search, size: 20),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                        ),
                        onChanged: (val) {
                          controller.quickSearchText.value = val;
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Actions Row
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      side: BorderSide(color: theme.primaryColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      controller.clearFilters();
                      controller.isLoading.value = true;
                      try {
                        await controller.fetchEligibleJobs();
                        controller.selectedJobTab.value = 0; // Focus Eligible tab
                        if (controller.currentStep.value == 0) {
                          controller.currentStep.value = 1; // Move to Step 2
                        }
                      } finally {
                        controller.isLoading.value = false;
                      }
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                    child: Text(
                      'Reset',
                      style: TextStyle(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      controller.isLoading.value = true;
                      try {
                        await controller.fetchEligibleJobs();
                        controller.selectedJobTab.value = 0; // Focus Eligible tab
                        if (controller.currentStep.value == 0) {
                          controller.currentStep.value = 1; // Move to Step 2
                        }
                      } finally {
                        controller.isLoading.value = false;
                      }
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                    child: const Text(
                      'Apply',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
