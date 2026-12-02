import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../controllers/job_sheet_form_controller.dart';
import '../widgets/confirm_vehicle_change_dialog.dart';

class Step1VehicleAndJobDetails extends GetView<JobSheetFormController> {
  const Step1VehicleAndJobDetails({super.key});

  Future<void> _pickVehicleInDate(BuildContext context) async {
    if (controller.isStep1Disabled) return;
    final now = DateTime.now();

    final DateTime firstDate = DateTime(now.year - 10);
    final DateTime lastDate = DateTime(now.year + 2);

    DateTime initialDate = controller.vehicleInDate.value ?? now;
    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    } else if (initialDate.isAfter(lastDate)) {
      initialDate = lastDate;
    }

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (pickedDate == null || !context.mounted) return;

    controller.vehicleInDate.value = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
    );

    if (controller.expectedCompletionDate.value != null &&
        controller.expectedCompletionDate.value!.isBefore(controller.vehicleInDate.value!)) {
      controller.expectedCompletionDate.value = controller.vehicleInDate.value;
    }
    controller.onVehicleInDateChanged();
  }

  Future<void> _pickExpectedCompletionDate(BuildContext context) async {
    if (controller.isStep1Disabled) return;
    final now = DateTime.now();

    DateTime firstDate = DateTime(now.year - 10);
    DateTime lastDate = DateTime(now.year + 2);

    if (controller.vehicleInDate.value != null) {
      final vDate = controller.vehicleInDate.value!;
      firstDate = DateTime(vDate.year, vDate.month, vDate.day);
      if (lastDate.isBefore(firstDate)) {
        lastDate = DateTime(firstDate.year + 2);
      }
    }

    DateTime initialDate = controller.expectedCompletionDate.value ??
        controller.vehicleInDate.value ??
        now;
    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    } else if (initialDate.isAfter(lastDate)) {
      initialDate = lastDate;
    }

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (pickedDate == null || !context.mounted) return;

    controller.expectedCompletionDate.value = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
    );
  }

  Future<void> _handleVehicleSelection(BuildContext context, String? val) async {
    final bool needsConfirmation = controller.isEditMode &&
        controller.selectedVehicleId.value.isNotEmpty &&
        val != controller.selectedVehicleId.value;

    if (!needsConfirmation) {
      await controller.onVehicleSelected(val);
      return;
    }

    if (controller.isConfirmingVehicleChange) return;
    controller.isConfirmingVehicleChange = true;

    try {
      final previousVehicleId = controller.selectedVehicleId.value;
      final previousVehicleNumber = controller.selectedVehicleNumber.value;
      controller.pendingVehicleId = val;

      // Yield execution so onOptionSelected and dropdown overlay close finish first
      await Future.delayed(Duration.zero);
      if (!context.mounted) return;

      final confirmed = await showVehicleChangeConfirmDialog(context);

      if (confirmed) {
        if (controller.pendingVehicleNumber != null) {
          controller.selectedVehicleNumber.value = controller.pendingVehicleNumber!;
        }
        await controller.onVehicleSelected(val);
      } else {
        // User cancelled: revert selection and increment dropdown version to force rebuild with original value
        controller.selectedVehicleId.value = previousVehicleId;
        controller.selectedVehicleNumber.value = previousVehicleNumber;
        controller.vehicleDropdownVersion.value++;
      }
    } finally {
      controller.isConfirmingVehicleChange = false;
      controller.pendingVehicleId = null;
      controller.pendingVehicleNumber = null;
    }
  }

  void _showVehicleDetailsDialog(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
              maxWidth: MediaQuery.of(context).size.width * 0.95,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Premium Colored Header Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: colorScheme.primary, // Primary theme color
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.info_outline, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          const Text(
                            'Vehicle Details',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2), // Semi-transparent white close button
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),

                // Dialog Body Content (Scrollable)
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    children: [
                      AnimatedBuilder(
                        animation: Listenable.merge([
                          controller.vehicleModelCtrl,
                          controller.totalTyresCtrl,
                          controller.tripSheetNumberCtrl,
                          controller.tripSheetStatusCtrl,
                          controller.lastJobSheetNoCtrl,
                          controller.driverNameCtrl,
                          controller.driverLicCtrl,
                          controller.driverLicExpiryCtrl,
                          controller.prevKmReadingCtrl,
                          controller.kmRunCtrl,
                        ]),
                        builder: (context, _) {
                          Widget buildDetailRow(String label, String value) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    label,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      value.isEmpty ? '-' : value,
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: colorScheme.onSurface,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              buildDetailRow('Vehicle Model', controller.vehicleModelCtrl.text),
                              const Divider(),
                              buildDetailRow('Total Tyres', controller.totalTyresCtrl.text),
                              const Divider(),
                              buildDetailRow('Trip Sheet Number', controller.tripSheetNumberCtrl.text),
                              const Divider(),
                              buildDetailRow('Trip Sheet Status', controller.tripSheetStatusCtrl.text),
                              const Divider(),
                              buildDetailRow('Last Job Sheet No.', controller.lastJobSheetNoCtrl.text),
                              const Divider(),
                              buildDetailRow('Driver Name', controller.driverNameCtrl.text),
                              const Divider(),
                              buildDetailRow('Driver License', controller.driverLicCtrl.text),
                              const Divider(),
                              buildDetailRow('Driver Lic. Expiry', controller.driverLicExpiryCtrl.text),
                              const Divider(),
                              buildDetailRow('Previous KM', controller.prevKmReadingCtrl.text),
                              const Divider(),
                              buildDetailRow('Run KM', controller.kmRunCtrl.text),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // Bottom Close Button (part of the same list content)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                              foregroundColor: Colors.grey.shade700,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            ),
                            child: const Text(
                              'Close',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSupervisorEditDialog(BuildContext context) {
    if (controller.isStep1Disabled) return;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0), // Allows dialog to expand
          title: const Text('Update Supervisor'),
          content: SizedBox(
            width: MediaQuery.of(context).size.width, // Fills expanded width
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(() => LazyMockupSearchableDropdown<String>(
                  label: 'Supervisor *',
                  hint: 'Select Supervisor',
                  value: controller.selectedSupervisorId.value.isEmpty
                      ? null
                      : controller.selectedSupervisorId.value,
                  endpoint: Endpoints.searchUser(),
                  optionLabel: 'nameCode',
                  optionValue: 'id',
                  labelField: 'nameCode',
                  selectedOptionData: controller.selectedSupervisorId.value.isEmpty
                      ? null
                      : {
                    'id': controller.selectedSupervisorId.value,
                    'nameCode': controller.selectedSupervisorName.value,
                  },
                  payload: {
                    "page": 1,
                    "limit": 100,
                    "sortBy": "nameCode",
                    "sortOrder": "asc",
                    "filters": {
                      "userCompany": {
                        "some": {
                          "userRole": {
                            "some": {
                              "role": {
                                "roleName": {
                                  "equals": controller.supervisorRoleName.value,
                                },
                              },
                            },
                          },
                          "userBranch": {
                            "some": {
                              "branchId": {
                                "equals": controller.selectedLocationId.value.isEmpty
                                    ? controller.activeBranchIdFromStorage.value
                                    : controller.selectedLocationId.value,
                              },
                            },
                          },
                        },
                      },
                    },
                    "select": {"id": true, "name": true, "nameCode": true},
                  },
                  onChanged: (val) {},
                  onOptionSelected: (opt) {
                    controller.selectedSupervisorName.value =
                        opt?['nameCode']?.toString() ??
                            opt?['name']?.toString() ??
                            '';
                    controller.selectedSupervisorId.value =
                        opt?['id']?.toString() ?? '';
                    Navigator.of(context).pop(); // Closes the dialog
                  },
                )),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showTyreSupervisorEditDialog(BuildContext context) {
    if (controller.isStep1Disabled) return;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0), // Allows dialog to expand
          title: const Text('Update Tyre Supervisor'),
          content: SizedBox(
            width: MediaQuery.of(context).size.width, // Fills expanded width
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(() => LazyMockupSearchableDropdown<String>(
                  label: 'Tyre Supervisor',
                  hint: 'Select Tyre Supervisor',
                  value: controller.selectedTyreSupervisorId.value.isEmpty
                      ? null
                      : controller.selectedTyreSupervisorId.value,
                  endpoint: Endpoints.searchUser(),
                  optionLabel: 'nameCode',
                  optionValue: 'id',
                  labelField: 'nameCode',
                  selectedOptionData: controller.selectedTyreSupervisorId.value.isEmpty
                      ? null
                      : {
                    'id': controller.selectedTyreSupervisorId.value,
                    'nameCode': controller.selectedTyreSupervisorName.value,
                  },
                  payload: {
                    "page": 1,
                    "limit": 100,
                    "sortBy": "nameCode",
                    "sortOrder": "asc",
                    "filters": {
                      "userCompany": {
                        "some": {
                          "userRole": {
                            "some": {
                              "role": {
                                "roleName": {
                                  "equals": controller.tyreSupervisorRoleName.value,
                                },
                              },
                            },
                          },
                          "userBranch": {
                            "some": {
                              "branchId": {
                                "equals": controller.selectedLocationId.value.isEmpty
                                    ? controller.activeBranchIdFromStorage.value
                                    : controller.selectedLocationId.value,
                              },
                            },
                          },
                        },
                      },
                    },
                    "select": {"id": true, "name": true, "nameCode": true},
                  },
                  onChanged: (val) {},
                  onOptionSelected: (opt) {
                    controller.selectedTyreSupervisorName.value =
                        opt?['nameCode']?.toString() ??
                            opt?['name']?.toString() ??
                            '';
                    controller.selectedTyreSupervisorId.value =
                        opt?['id']?.toString() ?? '';
                    Navigator.of(context).pop(); // Closes the dialog
                  },
                )),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildReadOnlyInlineField({
    required BuildContext context,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);
    final cleanLabel = label.replaceAll('*', '').trim().toUpperCase();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          RichText(
            text: TextSpan(
              text: cleanLabel,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 10,
                letterSpacing: 1.1,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : '—',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditFieldWithPencil({
    required BuildContext context,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isRequired = label.contains('*');
    final cleanLabel = label.replaceAll('*', '').trim().toUpperCase();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          children: [
            RichText(
              text: TextSpan(
                text: cleanLabel,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                  letterSpacing: 1.1,
                  color: theme.primaryColor,
                ),
                children: [
                  if (isRequired)
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value.isNotEmpty ? value : 'Select ${label.replaceAll('*', '').trim()}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: value.isNotEmpty ? const Color(0xFF1E293B) : Colors.grey.shade400,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.edit_outlined,
              size: 16,
              color: Color(0xFF5B30A6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaticInfoItem({
    required BuildContext context,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasValue = value.trim().isNotEmpty && value.trim() != 'null' && value.trim() != '-';
    final displayValue = hasValue ? value.trim() : '—';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white60 : const Color(0xFF64748B),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          displayValue,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: hasValue
                ? (isDark ? Colors.white : const Color(0xFF1E293B))
                : (isDark ? Colors.white38 : const Color(0xFF94A3B8)),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDisabled = controller.isStep1Disabled;

      return SingleChildScrollView(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 2, bottom: 16),
        child: AbsorbPointer(
          absorbing: false,
          child: Opacity(
            opacity: isDisabled ? 0.75 : 1.0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Location Dropdown
                    Obx(
                      () => LazyMockupSearchableDropdown<String>(
                        label: 'Location *',
                        hint: 'Select a location',
                        enabled: !isDisabled,
                        value: controller.selectedLocationId.value.isEmpty
                            ? null
                            : controller.selectedLocationId.value,
              endpoint: Endpoints.searchLocation(),
              optionLabel: 'nameCode',
              optionValue: 'id',
              labelField: 'nameCode',
              selectedOptionData: controller.selectedLocationId.value.isEmpty
                  ? null
                  : {
                'id': controller.selectedLocationId.value,
                'nameCode': controller.selectedLocationName.value,
              },
              payload: const {
                "page": 1,
                "limit": 10,
                "sortBy": "nameCode",
                "sortOrder": "asc",
                "include": {
                  "branchStatus": {
                    "select": {"codeValue": true},
                  },
                  "branchTypes": {
                    "include": {
                      "type": {
                        "select": {"codeValue": true},
                      },
                    },
                  },
                },
              },
              responseTransform: (res) {
                final rawList = res['data']?['data'];
                if (rawList is List) {
                  return rawList.map((item) {
                    final map = Map<String, dynamic>.from(item);
                    final bName = map['branchName']?.toString() ?? '';
                    final bCode = map['branchCode']?.toString() ?? '';
                    if (bName.isNotEmpty && bCode.isNotEmpty) {
                      map['nameCode'] = '$bName ($bCode)';
                    } else if (bName.isNotEmpty) {
                      map['nameCode'] = bName;
                    }
                    return map;
                  }).toList();
                }
                return [];
              },
              onChanged: (val) {},
              onOptionSelected: (opt) {
                final locId = opt?['id']?.toString() ?? '';
                final bName = opt?['branchName']?.toString() ?? '';
                final bCode = opt?['branchCode']?.toString() ?? '';
                final locName = (bName.isNotEmpty && bCode.isNotEmpty)
                    ? '$bName ($bCode)'
                    : (opt?['nameCode']?.toString() ?? (bName.isNotEmpty ? bName : bCode));
                controller.onLocationSelected(locId, locName);
              },
            ),
          ),
          const SizedBox(height: 12),

          // 2 & 3. Job Sheet Type and Vehicle Dropdowns in Same Line
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 2. Job Sheet Type Dropdown
              Expanded(
                child: Obx(
                  () => LazyMockupSearchableDropdown<String>(
                    label: 'Job Sheet Type *',
                    hint: 'Select Job Sheet Type',
                    enabled: !isDisabled,
                    value: controller.selectedJobSheetTypeId.value.isEmpty
                        ? null
                        : controller.selectedJobSheetTypeId.value,
                    endpoint: Endpoints.searchGeneralCode(),
                    optionLabel: 'codeValue',
                    optionValue: 'id',
                    labelField: 'codeValue',
                    selectedOptionData:
                        controller.selectedJobSheetTypeId.value.isEmpty
                            ? null
                            : {
                                'id': controller.selectedJobSheetTypeId.value,
                                'codeValue':
                                    controller.selectedJobSheetTypeLabel.value,
                              },
                    payload: const {
                      "page": 1,
                      "limit": 100,
                      "sortBy": "codeValue",
                      "sortOrder": "asc",
                      "filters": {
                        "codeType": {"equals": "jobSheetType"},
                      },
                    },
                    onChanged: (val) =>
                        controller.selectedJobSheetTypeId.value = val ?? '',
                    onOptionSelected: (opt) {
                      controller.selectedJobSheetTypeLabel.value =
                          opt?['codeValue']?.toString() ?? '';
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // 3. Vehicle Dropdown
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      const TextSpan(
                        children: [
                          TextSpan(text: 'VEHICLE'),
                          TextSpan(
                            text: ' *',
                            style: TextStyle(
                                color: Colors.red, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Obx(() {
                      final isVehicleSelected =
                          controller.selectedVehicleId.value.isNotEmpty;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: LazyMockupSearchableDropdown<String>(
                              key: ValueKey(
                                  'vehicle_dropdown_${controller.selectedVehicleId.value}_${controller.vehicleDropdownVersion.value}'),
                              label: '',
                              hint: 'Select a vehicle',
                              enabled: !controller.isVehicleDisabled,
                              value: controller.selectedVehicleId.value.isEmpty
                                  ? null
                                  : controller.selectedVehicleId.value,
                              endpoint: Endpoints.searchVehicle(),
                              optionLabel: 'vehicleNumber',
                              optionValue: 'id',
                              labelField: 'vehicleNumber',
                              selectedOptionData: controller
                                      .selectedVehicleId.value.isEmpty
                                  ? null
                                  : {
                                      'id': controller.selectedVehicleId.value,
                                      'vehicleNumber': controller
                                          .selectedVehicleNumber.value,
                                    },
                              payload: const {
                                "page": 1,
                                "limit": 100,
                                "sortBy": "vehicleNumber",
                                "sortOrder": "asc",
                                "select": {
                                  "id": true,
                                  "vehicleNumber": true,
                                  "totalTyres": true,
                                  "ownershipType": true,
                                  "initialKm": true,
                                  "modelId": true,
                                  "makeId": true,
                                  "vehicleStatus": {
                                    "select": {"codeValue": true},
                                  },
                                  "vehicleType": {
                                    "select": {"vehicleType": true},
                                  },
                                  "make": {
                                    "select": {"nameCode": true},
                                  },
                                  "model": {
                                    "select": {"modelName": true},
                                  },
                                },
                                "filters": {"ownershipType": "Own"},
                              },
                              onChanged: (val) =>
                                  _handleVehicleSelection(context, val),
                              onOptionSelected: (opt) {
                                final bool needsConfirmation =
                                    controller.isEditMode &&
                                        controller.selectedVehicleId.value
                                            .isNotEmpty &&
                                        (opt?['id']?.toString() !=
                                            controller.selectedVehicleId.value);
                                final vehicleNum =
                                    opt?['vehicleNumber']?.toString() ?? '';
                                if (!needsConfirmation) {
                                  controller.selectedVehicleNumber.value =
                                      vehicleNum;
                                } else {
                                  controller.pendingVehicleNumber = vehicleNum;
                                }
                              },
                            ),
                          ),
                          if (isVehicleSelected) ...[
                            const SizedBox(width: 8),
                            Container(
                              height: 38,
                              width: 38,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border:
                                    Border.all(color: Colors.grey.shade300),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () =>
                                      _showVehicleDetailsDialog(context),
                                  child: Icon(
                                    Icons.visibility_outlined,
                                    color: Theme.of(context).primaryColor,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 4-8. Vehicle Details (Model, Tyres, Trip Info & Last Job Sheet)
          Obx(() {
            if (controller.selectedVehicleId.value.isEmpty) {
              return const SizedBox.shrink();
            }
            return AnimatedBuilder(
              animation: Listenable.merge([
                controller.vehicleModelCtrl,
                controller.totalTyresCtrl,
                controller.tripSheetNumberCtrl,
                controller.tripSheetStatusCtrl,
                controller.lastJobSheetNoCtrl,
              ]),
              builder: (context, _) {
                final theme = Theme.of(context);
                final isDark = theme.brightness == Brightness.dark;
                final cardBg = isDark ? theme.cardColor : const Color(0xFFF8FAFC);
                final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
                final dividerColor = isDark ? Colors.white10 : const Color(0xFFE2E8F0);

                return Container(
                  margin: const EdgeInsets.only(top: 8, bottom: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Row 1: Last Job Sheet No, Total Tyres, Trip Sheet Status
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: _buildStaticInfoItem(
                              context: context,
                              label: 'Last Job Sheet No',
                              value: controller.lastJobSheetNoCtrl.text,
                            ),
                          ),
                          Container(
                            height: 30,
                            width: 1,
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            color: dividerColor,
                          ),
                          Expanded(
                            flex: 2,
                            child: _buildStaticInfoItem(
                              context: context,
                              label: 'Total Tyres',
                              value: controller.totalTyresCtrl.text,
                            ),
                          ),
                          Container(
                            height: 30,
                            width: 1,
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            color: dividerColor,
                          ),
                          Expanded(
                            flex: 3,
                            child: _buildStaticInfoItem(
                              context: context,
                              label: 'Trip Sheet Status',
                              value: controller.tripSheetStatusCtrl.text,
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Divider(height: 1, thickness: 0.8, color: dividerColor),
                      ),
                      // Row 2: Vehicle Model & Trip Sheet No.
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: _buildStaticInfoItem(
                              context: context,
                              label: 'Vehicle Model',
                              value: controller.vehicleModelCtrl.text,
                            ),
                          ),
                          Container(
                            height: 30,
                            width: 1,
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            color: dividerColor,
                          ),
                          Expanded(
                            flex: 1,
                            child: _buildStaticInfoItem(
                              context: context,
                              label: 'Trip Sheet No.',
                              value: controller.tripSheetNumberCtrl.text,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          }),
          const SizedBox(height: 12),

          // 9. Workshop Type & Workshop Dropdowns
          Obx(
                () => AbsorbPointer(
                  absorbing: isDisabled,
                  child: SearchableDropdown<String>(
              label: 'Workshop Type',
              isRequired: true,
              hint: 'Select Workshop Type',
              value: controller.selectedWorkshopType.value,
              items: const [
                SearchableDropdownItem(value: 'OWN', label: 'OWN'),
                SearchableDropdownItem(value: 'OUTSIDE', label: 'OUTSIDE'),
              ],
              onChanged: (val) =>
              controller.selectedWorkshopType.value = val ?? 'OWN',
            ),
            ),
          ),
          Obx(() {
            if (controller.selectedWorkshopType.value != 'OUTSIDE') {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: LazyMockupSearchableDropdown<String>(
                label: 'Workshop *',
                hint: 'Select Workshop',
                enabled: !isDisabled,
                value: controller.selectedWorkshopVendorId.value.isEmpty
                    ? null
                    : controller.selectedWorkshopVendorId.value,
                endpoint: Endpoints.searchVendor(),
                optionLabel: 'nameCode',
                optionValue: 'id',
                labelField: 'nameCode',
                selectedOptionData:
                controller.selectedWorkshopVendorId.value.isEmpty
                    ? null
                    : {
                  'id': controller.selectedWorkshopVendorId.value,
                  'nameCode': controller.selectedWorkshopVendorName.value,
                },
                onChanged: (val) =>
                controller.selectedWorkshopVendorId.value = val ?? '',
                onOptionSelected: (opt) {
                  controller.selectedWorkshopVendorName.value =
                      opt?['nameCode']?.toString() ??
                          opt?['vendorName']?.toString() ??
                          '';
                },
              ),
            );
          }),
          const SizedBox(height: 12),

          // 10. Select Store Dropdown
          Obx(
                () => LazyMockupSearchableDropdown<String>(
              label: 'Select Store *',
              hint: 'Select Store',
              enabled: !isDisabled,
              value: controller.selectedMainStoreId.value.isEmpty
                  ? null
                  : controller.selectedMainStoreId.value,
              endpoint: Endpoints.searchStore(),
              optionLabel: 'storeName',
              optionValue: 'id',
              labelField: 'storeName',
              selectedOptionData: controller.selectedMainStoreId.value.isEmpty
                  ? null
                  : {
                'id': controller.selectedMainStoreId.value,
                'storeName': controller.selectedStoreName.value,
              },
              payload: {
                "page": 1,
                "limit": 25,
                "sortBy": "createdAt",
                "sortOrder": "desc",
                "filters": {"locationId": controller.selectedLocationId.value},
                "include": {
                  "contactPerson": {
                    "select": {"nameCode": true},
                  },
                  "location": {
                    "select": {"nameCode": true},
                  },
                },
              },
              onChanged: (val) =>
              controller.selectedMainStoreId.value = val ?? '',
              onOptionSelected: (opt) {
                controller.selectedStoreName.value =
                    opt?['storeName']?.toString() ?? '';
              },
            ),
          ),
          const SizedBox(height: 12),

          // Row: Vehicle In Date (50%) & Current KM (50%)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 11. Vehicle In Date Picker
              Expanded(
                child: Obx(() {
                  final theme = Theme.of(context);
                  final colorScheme = theme.colorScheme;
                  final hasValue = controller.vehicleInDate.value != null;
                  final displayText = hasValue
                      ? DateFormat('dd-MMM-yyyy').format(controller.vehicleInDate.value!)
                      : 'Select Date';
                  return InkWell(
                    onTap: () => _pickVehicleInDate(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          const TextSpan(
                            children: [
                              TextSpan(text: 'VEHICLE IN DATE'),
                              TextSpan(
                                  text: ' *',
                                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                            ],
                          ),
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
              ),
              const SizedBox(width: 12),

              // 12. Current KM Input
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        text: 'CURRENT KM',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                          letterSpacing: 1.1,
                          color: Theme.of(context).primaryColor,
                        ),
                        children: [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Obx(() => CustomTextField(
                      hintText: 'Enter Current KM',
                      controller: controller.currentKmCtrl,
                      focusNode: controller.currentKmFocusNode,
                      keyboardType: TextInputType.number,
                      errorText: controller.currentKmError.value,
                      readOnly: isDisabled,
                    )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row: Add KM Run (50%) & Expected Completion Date (50%)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 13. Add KM Run Input
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ADD KM RUN',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                        letterSpacing: 1.1,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    CustomTextField(
                      hintText: 'Enter Add KM Run',
                      controller: controller.addKmRunCtrl,
                      keyboardType: TextInputType.number,
                      readOnly: isDisabled,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // 16. Expected Completion Date Picker
              Expanded(
                child: Obx(() {
                  final theme = Theme.of(context);
                  final colorScheme = theme.colorScheme;
                  final hasValue = controller.expectedCompletionDate.value != null;
                  final displayText = hasValue
                      ? DateFormat('dd-MMM-yyyy').format(controller.expectedCompletionDate.value!)
                      : 'Select Date';
                  return InkWell(
                    onTap: () => _pickExpectedCompletionDate(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          const TextSpan(
                            children: [
                              TextSpan(text: 'EXPECTED COMPLETION DATE'),
                              TextSpan(
                                  text: ' *',
                                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                            ],
                          ),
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
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 14-15. Previous KM Reading & Km Run Read-Only Card (Placed below the dates)
          AnimatedBuilder(
            animation: Listenable.merge([
              controller.prevKmReadingCtrl,
              controller.kmRunCtrl,
            ]),
            builder: (context, _) {
              final theme = Theme.of(context);
              final isDark = theme.brightness == Brightness.dark;
              final cardBg = isDark ? theme.cardColor : const Color(0xFFF8FAFC);
              final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
              final dividerColor = isDark ? Colors.white10 : const Color(0xFFE2E8F0);
              final labelColor = isDark ? Colors.white60 : const Color(0xFF64748B);
              final valueColor = isDark ? Colors.white : const Color(0xFF1E293B);

              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PREVIOUS KM READING',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: labelColor,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                controller.prevKmReadingCtrl.text.isNotEmpty
                                    ? controller.prevKmReadingCtrl.text
                                    : '0',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: valueColor,
                                ),
                              ),
                              Text(
                                ' km',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: labelColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 32,
                      width: 1,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: dividerColor,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RUN KM',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: labelColor,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                controller.kmRunCtrl.text.isNotEmpty
                                    ? controller.kmRunCtrl.text
                                    : '0',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: valueColor,
                                ),
                              ),
                              Text(
                                ' km',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: labelColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          // 17. Supervisor Dropdown
          Obx(() {
            if (controller.isEditMode) {
              return CustomEditField(
                label: 'Supervisor',
                value: controller.selectedSupervisorName.value,
                isRequired: true,
                onTap: () => _showSupervisorEditDialog(context),
              );
            }
            return LazyMockupSearchableDropdown<String>(
              label: 'Supervisor *',
              hint: 'Select Supervisor',
              enabled: !isDisabled,
              value: controller.selectedSupervisorId.value.isEmpty
                  ? null
                  : controller.selectedSupervisorId.value,
              endpoint: Endpoints.searchUser(),
              optionLabel: 'nameCode',
              optionValue: 'id',
              labelField: 'nameCode',
              selectedOptionData: controller.selectedSupervisorId.value.isEmpty
                  ? null
                  : {
                'id': controller.selectedSupervisorId.value,
                'nameCode': controller.selectedSupervisorName.value,
              },
              payload: {
                "page": 1,
                "limit": 100,
                "sortBy": "nameCode",
                "sortOrder": "asc",
                "filters": {
                  "userCompany": {
                    "some": {
                      "userRole": {
                        "some": {
                          "role": {
                            "roleName": {
                              "equals": controller.supervisorRoleName.value,
                            },
                          },
                        },
                      },
                      "userBranch": {
                        "some": {
                          "branchId": {
                            "equals":
                            controller.selectedLocationId.value.isEmpty
                                ? controller.activeBranchIdFromStorage.value
                                : controller.selectedLocationId.value,
                          },
                        },
                      },
                    },
                  },
                },
                "select": {"id": true, "name": true, "nameCode": true},
              },
              onChanged: (val) {
                // Handled in onOptionSelected
              },
              onOptionSelected: (opt) {
                controller.selectedSupervisorName.value =
                    opt?['nameCode']?.toString() ??
                        opt?['name']?.toString() ??
                        '';
                controller.selectedSupervisorId.value =
                    opt?['id']?.toString() ?? '';
              },
            );
          }),
          if (!controller.isEditMode) const SizedBox(height: 12),

          // 18. Tyre Supervisor Dropdown
          Obx(() {
            if (controller.isEditMode) {
              return CustomEditField(
                label: 'Tyre Supervisor',
                value: controller.selectedTyreSupervisorName.value,
                onTap: () => _showTyreSupervisorEditDialog(context),
              );
            }
            return LazyMockupSearchableDropdown<String>(
              label: 'Tyre Supervisor',
              hint: 'Select Tyre Supervisor',
              enabled: !isDisabled,
              value: controller.selectedTyreSupervisorId.value.isEmpty
                  ? null
                  : controller.selectedTyreSupervisorId.value,
              endpoint: Endpoints.searchUser(),
              optionLabel: 'nameCode',
              optionValue: 'id',
              labelField: 'nameCode',
              selectedOptionData:
              controller.selectedTyreSupervisorId.value.isEmpty
                  ? null
                  : {
                'id': controller.selectedTyreSupervisorId.value,
                'nameCode': controller.selectedTyreSupervisorName.value,
              },
              payload: {
                "page": 1,
                "limit": 100,
                "sortBy": "nameCode",
                "sortOrder": "asc",
                "filters": {
                  "userCompany": {
                    "some": {
                      "userRole": {
                        "some": {
                          "role": {
                            "roleName": {
                              "equals": controller.tyreSupervisorRoleName.value,
                            },
                          },
                        },
                      },
                      "userBranch": {
                        "some": {
                          "branchId": {
                            "equals":
                            controller.selectedLocationId.value.isEmpty
                                ? controller.activeBranchIdFromStorage.value
                                : controller.selectedLocationId.value,
                          },
                        },
                      },
                    },
                  },
                },
                "select": {"id": true, "name": true, "nameCode": true},
              },
              onChanged: (val) {
                // Handled in onOptionSelected
              },
              onOptionSelected: (opt) {
                controller.selectedTyreSupervisorName.value =
                    opt?['nameCode']?.toString() ??
                        opt?['name']?.toString() ??
                        '';
                controller.selectedTyreSupervisorId.value =
                    opt?['id']?.toString() ?? '';
              },
            );
          }),
          const SizedBox(height: 12),

          // 22. Remarks Field
          CustomTextField(
            label: 'Remarks',
            hintText: 'Enter Remarks',
            controller: controller.remarksCtrl,
            maxLines: 3,
            readOnly: isDisabled,
          ),
        ],
      ),
    ),
  ),
);
});
}
}
